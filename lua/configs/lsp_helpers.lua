-- =====================================================================
--  configs/lsp_helpers.lua
--  Standalone LSP helpers. Vendored from NvChad (nvchad.configs.lspconfig
--  + nvchad.lsp) so the config no longer depends on NvChad.
-- =====================================================================

local M = {}

-- Buffer-local LSP keymaps, applied on every LspAttach
M.on_attach = function(_, bufnr)
    local function opts(desc)
        return { buffer = bufnr, desc = "LSP " .. desc }
    end

    local map = vim.keymap.set
    map("n", "gD", vim.lsp.buf.declaration, opts("Go to declaration"))
    map("n", "gd", vim.lsp.buf.definition, opts("Go to definition"))
    map("n", "<leader>lwa", vim.lsp.buf.add_workspace_folder, opts("Add workspace folder"))
    map("n", "<leader>lwr", vim.lsp.buf.remove_workspace_folder, opts("Remove workspace folder"))
    map("n", "<leader>lwl", function()
        print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
    end, opts("List workspace folders"))
    map("n", "<leader>D", vim.lsp.buf.type_definition, opts("Go to type definition"))
end

-- Disable semantic tokens (treesitter already handles highlighting)
M.on_init = function(client, _)
    if client:supports_method("textDocument/semanticTokens") then
        client.server_capabilities.semanticTokensProvider = nil
    end
end

M.capabilities = vim.lsp.protocol.make_client_capabilities()

M.capabilities.textDocument.completion.completionItem = {
    documentationFormat = { "markdown", "plaintext" },
    snippetSupport = true,
    preselectSupport = true,
    insertReplaceSupport = true,
    labelDetailsSupport = true,
    deprecatedSupport = true,
    commitCharactersSupport = true,
    tagSupport = { valueSet = { 1 } },
    resolveSupport = {
        properties = {
            "documentation",
            "detail",
            "additionalTextEdits",
        },
    },
}

-- Merge cmp capabilities when cmp is available
local ok, cmp_lsp = pcall(require, "cmp_nvim_lsp")
if ok then
    M.capabilities = vim.tbl_deep_extend("force", M.capabilities, cmp_lsp.default_capabilities())
end

M.diagnostic_config = function()
    local x = vim.diagnostic.severity
    vim.diagnostic.config({
        virtual_text = { prefix = "" },
        signs = { text = { [x.ERROR] = "󰅙", [x.WARN] = "", [x.INFO] = "󰋼", [x.HINT] = "󰌵" } },
        underline = true,
        float = { border = "single" },
    })
end

-- Global LSP defaults
M.defaults = function()
    M.diagnostic_config()
    pcall(require, "configs.disable_signature")

    vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("UserLspAttach", { clear = true }),
        callback = function(args)
            M.on_attach(nil, args.buf)
        end,
    })

    -- New vim.lsp.config API (Neovim 0.11+)
    vim.lsp.config("*", { capabilities = M.capabilities, on_init = M.on_init })
end

return M
