require("mason").setup()

vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "Go to definition" })
vim.keymap.set("n", "df", vim.diagnostic.open_float, { desc = "Show line diagnostics" })

vim.diagnostic.config({ virtual_text = true })

local capabilities = vim.lsp.protocol.make_client_capabilities()
capabilities = vim.tbl_deep_extend("force", capabilities, require("mini.completion").get_lsp_capabilities())
capabilities.textDocument.foldingRange = { dynamicRegistration = false, lineFoldingOnly = true }

vim.lsp.config("*", { capabilities = capabilities })

vim.lsp.config("lua_ls", {
	settings = { Lua = { diagnostics = { globals = { "vim" } } } },
})

-- Python/Django: basedpyright ≈ Pylance. Type checking off = Pylance default.
-- Picks the project's venv/ or .venv/ like VS Code's interpreter selection.
vim.lsp.config("basedpyright", {
	settings = { basedpyright = { analysis = { typeCheckingMode = "off" } } },
	before_init = function(_, config)
		local root = config.root_dir or vim.fn.getcwd()
		for _, venv in ipairs({ "venv", ".venv" }) do
			local python = root .. "/" .. venv .. "/bin/python"
			if vim.uv.fs_stat(python) then
				config.settings.python = { pythonPath = python }
				return
			end
		end
	end,
})

-- Flutter: same SDK VS Code uses (dart.flutterSdkPath)
vim.lsp.config("dartls", {
	cmd = { vim.fn.expand("~/development/flutter/bin/dart"), "language-server", "--protocol=lsp" },
})

vim.lsp.enable({
	"lua_ls", -- nvim config
	"basedpyright", -- python / django
	"ts_ls", -- typescript / javascript
	"angularls", -- angular portals
	"tailwindcss", -- only starts in projects with a tailwind config
	"html",
	"cssls",
	"jsonls",
	"dartls", -- flutter
})
