#!/usr/bin/env bash
# Two-line Claude Code status line, adapted from
# https://github.com/r3cursive/dotfiles (home/dot_claude/executable_statusline.sh)
#   line 1: repo/path  branch +added -removed  session-name       Model  effort
#   line 2: ctx ▰▰▰▰▱▱▱▱▱▱ 37% · 5h ▰▰▱… 23% (↻ 2h10m) · 7d ▰▰▰▰… 41% (↻ 3d4h)
# Reads only Claude Code's stdin JSON and git state. Requires jq.
# Needs a truecolor terminal and a Nerd Font. Narrow panes drop the
# lowest-priority segments first.
shopt -s extglob # for stripping color codes when measuring width
export LC_ALL=C.UTF-8 GIT_OPTIONAL_LOCKS=0
in=$(cat)

IFS=$'\t' read -r model effort ctx cwd sname r5 r5at r7 r7at < <(jq -r 'def int: if type == "number" then floor | tostring else "" end;
  [(.model.display_name // .model.id // ""), (.effort.level // ""),
  (.context_window.used_percentage | int), (.workspace.current_dir // .cwd // ""),
  (.session_name // ""),
  (.rate_limits.five_hour.used_percentage | int), (.rate_limits.five_hour.resets_at | int),
  (.rate_limits.seven_day.used_percentage | int), (.rate_limits.seven_day.resets_at | int)] | map(if . == "" then "-" else . end) | @tsv' <<<"$in" 2>/dev/null)
for v in model effort ctx cwd sname r5 r5at r7 r7at; do [[ ${!v} == - ]] && eval "$v="; done

# Catppuccin Mocha as truecolor "R;G;B", matching the Neovim statusline.
CRUST='17;17;27' SURFACE='49;50;68' TEXT='205;214;244' BLUE='137;180;250' PINK='245;194;231'
SAPPHIRE='116;199;236' LAVENDER='180;190;254'
R=$'\e[0m'
GRN=$'\e[38;2;166;227;161m' YEL=$'\e[38;2;249;226;175m' RED=$'\e[38;2;243;139;168m' DIM=$'\e[38;2;108;112;134m'
# Nerd Font glyphs: branch, and the segment edges slimline.nvim draws
ICON=$'\xee\x82\xa0' CAP_L=$'\xee\x82\xb6' SEP=$'\xee\x82\xb0' CAP_R=$'\xee\x82\xb4'
# COLUMNS is not always exported to the status line command, so fall back to the
# tty; keep slack for wide glyphs and Claude's padding.
W=${COLUMNS:-}
[[ -n $W ]] || W=$( (stty size </dev/tty) 2>/dev/null | cut -d' ' -f2)
[[ $W =~ ^[0-9]+$ ]] || W=80
W=$((W - 4))

# -- line 1: two groups of joined segments --
# cwd can be any directory, including an unpacked archive with a hostile
# .git/config: never let it run core.fsmonitor or hooks. (A configured clean
# filter can still run on racily-clean files during status and diff.)
g() { git -c core.fsmonitor=false -c core.hooksPath=/dev/null -C "$cwd" "$@"; }

dir=${cwd##*/}
[[ $cwd == "$HOME" ]] && dir="~"
path=$dir branch="" changes=""
if [[ -n $cwd ]] && root=$(g rev-parse --show-toplevel 2>/dev/null); then
  # Path from the repository root, led by the repository's name.
  prefix=$(g rev-parse --show-prefix 2>/dev/null)
  path=${root##*/}${prefix:+/${prefix%/}}
  branch=$(g branch --show-current 2>/dev/null)
  if [[ -n $branch && -n $(g status --porcelain --untracked-files=no 2>/dev/null | head -c1) ]]; then
    # Staged and unstaged lines in tracked files; binary files count as zero.
    read -r added removed < <(g diff HEAD --numstat --no-ext-diff --no-textconv 2>/dev/null |
      awk '{ a += $1; r += $2 } END { print a + 0, r + 0 }')
    ((${added:-0} > 0)) && changes+=" +$added"
    ((${removed:-0} > 0)) && changes+=" -$removed"
    [[ -n $changes ]] || changes="*"
  fi
fi

seg() { # $1 = background, $2 = foreground, $3 = text; appends to the open group
  [[ -n $3 ]] || return 0
  if [[ -z $last ]]; then
    out+=$'\e[38;2;'"$1m$CAP_L"
  else
    out+=$'\e[38;2;'"$last;48;2;$1m$SEP"
  fi
  out+=$'\e[48;2;'"$1;38;2;$2m $3 "
  last=$1
  len=$((len + ${#3} + 3))
}
open_group() { out="" last="" len=1; }
close_group() {
  if [[ -n $last ]]; then out+="$R"$'\e[38;2;'"$last""m$CAP_R$R"; else len=0; fi
}

open_group
seg "$BLUE" "$CRUST" "$model"
seg "$LAVENDER" "$CRUST" "$effort"
close_group
right=$out right_len=$len

build_left() { # $1 = path, $2 = include session name
  open_group
  seg "$SURFACE" "$TEXT" "$1"
  seg "$PINK" "$CRUST" "${branch:+$ICON $branch$changes}"
  [[ $2 == 1 ]] && seg "$SAPPHIRE" "$CRUST" "$sname"
  close_group
}
# Narrow panes drop the session name, then shorten the path to the directory.
build_left "$path" 1
((len + 2 + right_len <= W)) || build_left "$path" 0
((len + 2 + right_len <= W)) || build_left "$dir" 0
gap=$((W - len - right_len))
((gap >= 2)) || gap=2
printf '%s%*s%s\n' "$out" "$gap" '' "$right"

# -- line 2: gauges --
color() { # $1 = integer percent
  if (($1 >= 80)); then printf '%s' "$RED"; elif (($1 >= 50)); then printf '%s' "$YEL"; else printf '%s' "$GRN"; fi
}
bar() { # $1 = integer percent -> 10-cell bar colored by threshold
  local p=$1 n on="" off="" i
  [[ $p =~ ^[0-9]+$ ]] || return 0
  ((p > 100)) && p=100
  n=$(((p + 5) / 10))
  for ((i = 0; i < 10; i++)); do if ((i < n)); then on+="▰"; else off+="▱"; fi; done
  printf '%s%s%s%s%s %s%%' "$(color "$p")" "$on" "$DIM" "$off" "$R" "$p"
}
countdown() { # $1 = reset time in epoch seconds -> " (↻ 3d4h)" or " (↻ 2h10m)"
  local left
  [[ $1 =~ ^[0-9]+$ ]] || return 0
  (((left = $1 - now) > 0)) || return 0
  if ((left >= 86400)); then
    printf ' %s(↻ %dd%dh)%s' "$DIM" $((left / 86400)) $((left % 86400 / 3600)) "$R"
  else
    printf ' %s(↻ %dh%02dm)%s' "$DIM" $((left / 3600)) $((left % 3600 / 60)) "$R"
  fi
}
limit() { # $1 = label, $2 = percent, $3 = reset time, $4 = show bar, $5 = show countdown
  [[ $2 =~ ^[0-9]+$ ]] || return 0
  printf '  %s·%s  %s%s%s ' "$DIM" "$R" "$DIM" "$1" "$R"
  if (($4)); then bar "$2"; else printf '%s%s%%%s' "$(color "$2")" "$2" "$R"; fi
  if (($5)); then countdown "$3"; fi
}
build_gauges() { # $1 = show limit bars, $2 = show countdowns
  line2="${DIM}ctx$R "
  if [[ -n $ctx ]]; then line2+=$(bar "$ctx"); else line2+="${DIM}—$R"; fi
  line2+=$(limit 5h "$r5" "$r5at" "$1" "$2")
  line2+=$(limit 7d "$r7" "$r7at" "$1" "$2")
  plain=${line2//$'\e['*([0-9;])m/}
}
now=$(date +%s)
# Narrow panes drop the limit bars first, keeping the countdowns, then those too.
build_gauges 1 1
((${#plain} <= W)) || build_gauges 0 1
((${#plain} <= W)) || build_gauges 0 0
printf '%s\n' "$line2"
