vim.lsp.config("clangd", {
    cmd = { "clangd", "--background-index" },
    filetypes = { "c", "cpp", "objc", "objcpp" },
    root_markers = { "compile_commands.json", "compile_flags.txt", ".clangd", ".git" },
})
vim.lsp.enable("clangd")

vim.api.nvim_create_autocmd("LspAttach", {
    desc = "Enable LSP completion",
    callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        if client and client:supports_method("textDocument/completion") then
            -- Trigger on identifier chars too, not only on server triggers like "." / "->" / "::"
            local provider = client.server_capabilities.completionProvider
            local chars = provider.triggerCharacters or {}
            for c in ("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_"):gmatch(".") do
                if not vim.list_contains(chars, c) then
                    table.insert(chars, c)
                end
            end
            provider.triggerCharacters = chars
            vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
        end
        if client and client:supports_method("textDocument/formatting") then
            vim.keymap.set("n", "<leader>f", vim.lsp.buf.format, { buffer = args.buf, desc = "Format buffer" })
            vim.api.nvim_create_autocmd("BufWritePre", {
                desc = "Format on save",
                buffer = args.buf,
                callback = function()
                    vim.lsp.buf.format({ bufnr = args.buf, id = client.id })
                end,
            })
        end
        if client and client:supports_method("textDocument/definition") then
            vim.keymap.set("n", "<leader>b", vim.lsp.buf.definition, { buffer = args.buf, desc = "Go to definition" })
        end
    end,
})
