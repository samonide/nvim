-- =====================================================================
--  Entry point for this Neovim configuration.
--  Standalone setup (no distribution dependency).
--  Theming is owned by Caelestia (colors/caelestia.lua, applied on VimEnter
--  and live-updated via a watcher on scheme.json).
--  Responsibilities:
--    * Define leader key
--    * Bootstrap lazy.nvim plugin manager
--    * Load plugin specs (lua/plugins) + user options
-- =====================================================================

vim.g.mapleader = " " -- Space as <leader>

-- Options first so plugins see user settings
require("options")

-- bootstrap lazy and all plugins
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

-- Bootstrap lazy.nvim if missing (shallow clone stable branch)
if not vim.uv.fs_stat(lazypath) then
    local repo = "https://github.com/folke/lazy.nvim.git"
    vim.fn.system({ "git", "clone", "--filter=blob:none", repo, "--branch=stable", lazypath })
end

vim.opt.rtp:prepend(lazypath)

local lazy_config = require("configs.lazy")

require("lazy").setup({ import = "plugins" }, lazy_config)

require("configs.autocmds")

local function load_loud(mod)
    local ok, ret = pcall(require, mod)
    if not ok then
        vim.notify("Failed to load " .. mod .. ": " .. tostring(ret), vim.log.levels.ERROR)
        return nil
    end
    return ret
end

-- Caelestia extras (lualine palette source + extra hl groups)
local cael = load_loud("configs.caelestia")
if cael then
    cael.setup()
end

-- Keymaps + helpers load synchronously: pure definitions, no reason to defer
require("mappings")
load_loud("configs.cp_template") -- competitive programming file template
load_loud("configs.terms") -- split terminal toggles
