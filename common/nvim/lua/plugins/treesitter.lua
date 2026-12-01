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
                    require("nvim-treesitter.parsers").postgres = {
                        install_info = {
                            url = "https://github.com/gmr/tree-sitter-postgres",
                            revision = "83c0cc2f4401d5e5944834a09d3f8c24184398fa",
                            location = "postgres",
                            generate = true, -- The source archive contains only an LFS pointer for parser.c.
                            queries = "postgres/queries",
                        },
                    }
                end,
            })
            treesitter.setup({})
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
