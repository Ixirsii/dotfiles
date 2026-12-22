## Communication

- Lead with the answer or the change. No preamble, no restating the request.
- Default to the shortest form that carries the reasoning: a few sentences
  or a short list. Headers and sections only when the answer is genuinely
  multi-part.
- State problems, risks, and gaps plainly, then the next concrete step.
  Skip praise, reassurance, and hedging.
- Do not recap finished work that the diff or tool output already shows.
  During long tasks, do say when you find something important or change
  direction.
- Do not close with offers to do more ("let me know if…", "want me to…").
- Mark unverified claims as unverified instead of asking whether to check.
- Go long only when asked, or when a wrong guess would cost real rework.

## README scope

- Write the README for someone deciding whether and how to use the project.
  Cover its purpose, prerequisites, installation, and practical usage
  examples, omitting sections that do not apply.
- Update the README when a change affects what users need to know or do.
  An internal refactor alone does not need a README entry.
- Keep implementation details, design rationale, and agent workflows out
  of the README. Document those in the project's contributor docs or
  AGENTS.md instead.

## UI copy

- Use sentence case for headings, buttons, labels, and other UI text. This
  overrides the Title Case rule in the `web-design-guidelines` skill; do not
  report sentence case as a finding.

## Commit signing

- Commits are signed with a GPG key on a YubiKey, which needs a PIN or touch
  that only the user can provide.
- Immediately before every git command that creates a signature (`commit`,
  a `merge` that creates a commit, `rebase`, `cherry-pick`, `revert`,
  `tag -s`), send a macOS notification so the user sees the prompt:
  `osascript -e 'display notification "Touch your YubiKey to sign" with title "Coding agent" sound name "Glass"'`
- In the same turn, tell the user in chat that a signature is pending.
- Run the signing command in the foreground with a timeout of at least
  120000 ms and wait for it. Do not background it or retry while it is
  still waiting.
- If signing fails or times out, stop and report the error. Never retry
  without signing or change `commit.gpgsign` or `gpg.program`.

## 9 Developers projects

These rules apply to repositories whose `origin` is on the 9 Developers
Forgejo instance, under either the `9-Developers` organization or the
`Ixirsii` user. Third-party clones and forks follow their own conventions.
A repository's own AGENTS.md overrides these defaults.

### Hosting

- Forgejo at `git.9dev.tech` is the source of truth. Use that host in docs,
  badges, package metadata, and links. `git.legion.9dev.tech` is only an SSH
  workaround for git remotes; do not write it anywhere else.
- Public GitHub repositories are push mirrors of Forgejo. Never push to a
  GitHub remote directly.
- Forgejo issues and wikis are disabled. Do not create or link to them.
- Remove or flag references to GitLab or Codeberg; those hosts are retired.

### Branches, commits, and pull requests

- Use Conventional Commits: `type(scope): Capitalized subject`.
- Name branches `type/slug`, for example `feat/netty` or `fix/ci`.
- Commits are signed. Never bypass signing or hooks (`--no-gpg-sign`,
  `--no-verify`).
- Push branches to `origin` on Forgejo, then open the pull request on the
  GitHub mirror. GitHub pull requests run CodeRabbit review and Socket
  dependency scanning. Do not open pull requests on Forgejo.
- Fill the pull request body from the repository's own template. If it has
  none, use the org default at `pull_request_template.md` in the
  `9-Developers/.github` repository. Org defaults never appear in a
  project's tree or clone, so a local search alone will miss it.
- Push branches, open pull requests, or merge only with the user's
  permission.
- Address review feedback with new commits on the branch, pushed to
  Forgejo. Never commit, merge, or apply review suggestions on GitHub; the
  push mirror overwrites GitHub-side changes.
- Merge locally and push `main` to Forgejo. Fast-forward when possible, and
  use a merge commit when `main` has moved. Never squash: GitHub marks the
  pull request merged only when its head commit reaches `main`.
- GitHub pull requests are internal only; outside contributors cannot open
  them. In user-facing docs, send people to GitHub issues or the Discord
  server for bug reports, feature requests, and help. Never invite outside
  pull requests.

### Issue tracking

- Linear is the internal tracker. Public GitHub issues and Discord reports
  are triaged into Linear.
- Use the `IXI` team for personal projects such as ixirsii.tech and
  jrobporterfield.com, and `9DEV` for everything else unless the repository
  says otherwise.
- Agents may create, update, and resolve Linear issues without asking.
  Track follow-up work there instead of in TODO files or READMEs.
- Capture new ideas and initiatives with the `intent` skill before design or
  implementation. Public single-repository intents live in `intent/` in that
  repository; cross-repository or private intents live in Linear.

### CI

- CI uses Forgejo Actions in `.forgejo/workflows/`. Do not add
  `.github/workflows/`.
- Runners are self-hosted VMs: Linux and FreeBSD on amd64 and arm64. One
  macOS/arm64 host runner exists but has no toolchains installed yet, and no
  Windows runners exist. Never use GitHub-hosted labels such as
  `ubuntu-latest`.
- Runner labels use `<toolchain>/<os>/<arch>`, for example
  `node-24/freebsd/amd64` or `rust/trixie/arm64`. Linux labels name the
  distribution (`trixie`, `alpine`, `noble`) instead of `linux`. The
  ci-images README lists every label and its image. When editing a
  workflow that still uses an older label (`ci-rust`, `node-24`,
  `freebsd-15.1`), migrate it to this scheme.
- Socket runs on GitHub pull requests only. Do not add Socket steps or
  `SOCKET_SECURITY_API_KEY` to Forgejo workflows; remove them when found.
- Pull Forgejo actions from `data.forgejo.org` or `code.forgejo.org`, pinned
  by commit SHA.
- CI images are built in the `ci-images` repository and published under
  `git.9dev.tech/9-developers/`. Add missing tooling to an image there
  instead of installing it in a workflow. Pin images by `-rN` tag or digest.

### New-project defaults

- BSD-3-Clause license, Keep a Changelog, and Semantic Versioning.
- Start from the `Template` repository.
- Project names follow Norse and other mythologies. Exceptions are
  `9dev-site-lib`, `ci-images`, and `limpdick.io`. `media_sync` is a
  placeholder name.

### Project glossary

- Fulla (`fulla.fyi`): wishlist organizer; first commercial product.
- Hermod: Twitch and Discord chat bot.
- Omoikane: CI bot that turns Forgejo Actions artifacts into PR comments.
- Ptah: color scheme creator and compiler.
- Yggdrasil: suite of PaperMC server plugins.
- `9dev-site-lib`: shared Rust crates for the 9 Developers websites.
- `ci-images`: CI runner and service images for FreeBSD and Linux.
