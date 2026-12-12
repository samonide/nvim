-- =====================================================================
--  configs/lspconfig.lua
--  Custom LSP server configurations using vim.lsp.config (Nvim 0.11+)
--  Migrated from legacy lspconfig to new vim.lsp.config API.
--  Adjust server list & per-server settings here.
-- =====================================================================

local on_init = require("configs.lsp_helpers").on_init
local capabilities = require("configs.lsp_helpers").capabilities

vim.lsp.config("clangd", {
    cmd = {
        "clangd",
        "--header-insertion=never", -- single-file CP: never auto-insert #includes
    },
    on_attach = function(client, _)
        client.server_capabilities.documentFormattingProvider = false
        client.server_capabilities.documentRangeFormattingProvider = false
    end,
    on_init = on_init,
    capabilities = capabilities,
})
vim.lsp.enable("clangd")

vim.lsp.config("lua_ls", {
    on_init = on_init,
    capabilities = capabilities,
    settings = {
        Lua = {
            diagnostics = {
                globals = { "vim", "love" },
            },
            workspace = {
                library = {
                    vim.fn.expand("$VIMRUNTIME/lua"),
                    vim.fn.expand("$VIMRUNTIME/lua/vim/lsp"),
                    vim.fn.stdpath("data") .. "/lazy/lazy.nvim/lua/lazy",
                    "${3rd}/love2d/library",
                },
                maxPreload = 100000,
                preloadFileSize = 10000,
            },
        },
    },
})
vim.lsp.enable("lua_ls")
