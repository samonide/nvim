-- Treesitter configuration for nvim-treesitter's current (main) API.
-- setup() only accepts { install_dir = ... } now: the old
-- `ensure_installed` / `highlight` / `indent` keys were silently ignored.
-- Highlight start lives in configs/autocmds.lua; parsers are installed via
-- install(); indentexpr is set here for languages that ship indent queries.
local ts = require("nvim-treesitter")

ts.setup({})

local parsers = {
    "bash",
    "c",
    "cpp",
    "fish",
    "lua",
    "luadoc",
    "markdown",
    "markdown_inline",
    "printf",
    "toml",
    "vim",
    "vimdoc",
    "yaml",
}

-- No-op for parsers already installed; downloads missing ones in background.
ts.install(parsers)

-- Experimental treesitter indentation (previously `indent.enable = true`).
vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("TreesitterIndent", { clear = true }),
    pattern = { "bash", "sh", "c", "cpp", "fish", "lua", "markdown", "toml", "yaml" },
    callback = function()
        vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end,
})
