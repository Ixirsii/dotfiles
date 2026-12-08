-- gmr/tree-sitter-postgres stores parser.c (~97 MB) in Git LFS, so nvim-treesitter's source
-- archive only contains the LFS pointer. Never set `generate = true` for this grammar:
-- `tree-sitter generate` needs more than RAM + swap and gets OOM-killed, taking bhyve VMs
-- down with it. Instead, keep a local checkout with the real parser.c. To bump, change
-- `POSTGRES_REVISION`; the next start or :Lazy build re-fetches it.
local POSTGRES_URL = "https://github.com/gmr/tree-sitter-postgres"
local POSTGRES_REVISION = "83c0cc2f4401d5e5944834a09d3f8c24184398fa"
local POSTGRES_DIR = vim.fn.stdpath("data") .. "/tree-sitter-postgres"
local POSTGRES_PARSER = "postgres/src/parser.c"
local POSTGRES_MARKER = ".nvim-revision"

local function read_file(path)
    local file = io.open(path, "rb")
    if not file then
        return nil
    end
    local content = file:read("*a")
    file:close()
    return content
end

local function is_lfs_pointer(path)
    local file = io.open(path, "rb")
    if not file then
        return true
    end
    local first = file:read("*l")
    file:close()
    return first == nil or first:find("^version https://git%-lfs") ~= nil
end

local function run(cmd, opts)
    local result = vim.system(cmd, vim.tbl_extend("force", { text = true }, opts or {})):wait()
    if result.code ~= 0 then
        error(table.concat(cmd, " ") .. ": " .. vim.trim(result.stderr or ""), 0)
    end
    return result.stdout
end

local function postgres_source_current()
    if is_lfs_pointer(POSTGRES_DIR .. "/" .. POSTGRES_PARSER) then
        return false
    end
    local marker = read_file(POSTGRES_DIR .. "/" .. POSTGRES_MARKER)
    if marker then
        return vim.trim(marker) == POSTGRES_REVISION
    end
    -- Checkouts made by hand before the marker existed.
    local ok, head = pcall(run, { "git", "-C", POSTGRES_DIR, "rev-parse", "HEAD" })
    return ok and vim.trim(head) == POSTGRES_REVISION
end

local function fetch_postgres_source()
    local tmp = POSTGRES_DIR .. ".tmp"
    vim.fn.delete(tmp, "rf")
    local git_env = { env = { GIT_LFS_SKIP_SMUDGE = "1" } }
    run(
        { "git", "clone", "--quiet", "--no-checkout", "--filter=blob:none", POSTGRES_URL, tmp },
        git_env
    )
    run({ "git", "-C", tmp, "checkout", "--quiet", POSTGRES_REVISION }, git_env)

    local parser = tmp .. "/" .. POSTGRES_PARSER
    local oid = (read_file(parser) or ""):match("oid sha256:(%x+)")
    if not oid then
        error(POSTGRES_PARSER .. " at " .. POSTGRES_REVISION .. " is not a Git LFS pointer", 0)
    end

    local download = parser .. ".download"
    local media =
        POSTGRES_URL:gsub("^https://github%.com/", "https://media.githubusercontent.com/media/")
    run({
        "curl",
        "-fsSL",
        "--retry",
        "3",
        "-o",
        download,
        media .. "/" .. POSTGRES_REVISION .. "/" .. POSTGRES_PARSER,
    })
    local actual = vim.fn.sha256(read_file(download) or "")
    if actual ~= oid then
        error("parser.c sha256 mismatch: expected " .. oid .. ", got " .. actual, 0)
    end
    assert(os.rename(download, parser))

    local marker = assert(io.open(tmp .. "/" .. POSTGRES_MARKER, "w"))
    marker:write(POSTGRES_REVISION, "\n")
    marker:close()

    vim.fn.delete(POSTGRES_DIR, "rf")
    assert(os.rename(tmp, POSTGRES_DIR))
end

-- Returns false when the source could not be fetched, so the caller can skip the parser.
local function ensure_postgres_source()
    -- Installs from `path` symlink the queries, but nvim-treesitter only unlinks the old target,
    -- so a directory copied by an earlier tarball install makes the install fail with EEXIST.
    local queries = vim.fn.stdpath("data") .. "/site/queries/postgres"
    local stat = vim.uv.fs_lstat(queries)
    if stat and stat.type == "directory" then
        vim.fn.delete(queries, "rf")
    end

    if postgres_source_current() then
        return true
    end
    vim.notify("Fetching tree-sitter-postgres " .. POSTGRES_REVISION:sub(1, 8) .. " (~97 MB)…")
    local ok, err = pcall(fetch_postgres_source)
    if not ok then
        vim.fn.delete(POSTGRES_DIR .. ".tmp", "rf")
        vim.notify("tree-sitter-postgres: " .. err, vim.log.levels.ERROR)
    end
    return ok
end

-- Syntax highlighting
return {
    {
        "nvim-treesitter/nvim-treesitter",

        branch = "main",
        build = function()
            ensure_postgres_source()
            vim.cmd("TSUpdate")
        end,
        lazy = false,

        dependencies = {
            "windwp/nvim-ts-autotag",
        },

        config = function()
            local treesitter = require("nvim-treesitter")

            vim.api.nvim_create_autocmd("User", {
                pattern = "TSUpdate",
                callback = function()
                    -- See POSTGRES_REVISION at the top of this file.
                    require("nvim-treesitter.parsers").postgres = {
                        install_info = {
                            path = POSTGRES_DIR,
                            location = "postgres",
                            queries = "postgres/queries",
                        },
                    }
                end,
            })
            treesitter.setup({})
            -- Note: snacks.quickfile is disabled (plugins/snacks.lua) because it restarts
            -- treesitter with the default lang after FileType, turning postgres back into sql.
            vim.api.nvim_create_autocmd("FileType", {
                group = vim.api.nvim_create_augroup("UserTreesitter", { clear = true }),
                callback = function(ev)
                    -- Keep normal syntax and indentation for filetypes without a parser.
                    local lang = vim.treesitter.language.get_lang(vim.bo[ev.buf].filetype)
                    if vim.bo[ev.buf].filetype == "sql" then
                        lang = vim.fs.root(ev.buf, ".nvim-sqlite") and "sql" or "postgres"
                    end
                    if not lang or not pcall(vim.treesitter.start, ev.buf, lang) then
                        return
                    end
                    if vim.treesitter.query.get(lang, "indents") then
                        vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                    end
                end,
            })
            local parsers = {
                "bash",
                "c",
                "c_sharp",
                "cpp",
                "css",
                "desktop",
                "dockerfile",
                "git_config",
                "git_rebase",
                "gitattributes",
                "gitcommit",
                "gitignore",
                "go",
                "html",
                "hyprlang",
                "java",
                "javascript",
                "json",
                "jsx",
                "kotlin",
                "latex",
                "lua",
                "markdown",
                "markdown_inline",
                "odin",
                "regex",
                "rust",
                "sql",
                "toml",
                "typescript",
                "typst",
                "vim",
                "vimdoc",
                "yaml",
                "zsh",
            }
            if ensure_postgres_source() then
                table.insert(parsers, "postgres")
            end
            treesitter.install(parsers)
        end,
    },
    {
        "windwp/nvim-ts-autotag",
        opts = {},
    },
    {
        "nvim-treesitter/nvim-treesitter-context",
    },
}
