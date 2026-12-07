-- Syntax highlighting
return {
    {
        "nvim-treesitter/nvim-treesitter",

        branch = "main",
        build = ":TSUpdate",
        lazy = false,

        dependencies = {
            "windwp/nvim-ts-autotag",
        },

        config = function()
            local treesitter = require("nvim-treesitter")

            vim.api.nvim_create_autocmd("User", {
                pattern = "TSUpdate",
                callback = function()
                    -- Local checkout of gmr/tree-sitter-postgres @ 83c0cc2f with the real
                    -- Git LFS parser.c (97 MB, sha256 33238872...) in postgres/src. Never set
                    -- `generate = true` here: `tree-sitter generate` on this grammar needs more
                    -- than RAM + swap and gets OOM-killed, taking bhyve VMs down with it.
                    -- To bump: check out the new revision and download postgres/src/parser.c from
                    -- https://media.githubusercontent.com/media/gmr/tree-sitter-postgres/<rev>/postgres/src/parser.c
                    require("nvim-treesitter.parsers").postgres = {
                        install_info = {
                            path = vim.fn.stdpath("data") .. "/tree-sitter-postgres",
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
            treesitter.install({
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
                "postgres",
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
            })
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
