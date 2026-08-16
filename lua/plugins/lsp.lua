return {
	"neovim/nvim-lspconfig",
	config = function()
		vim.lsp.config("lua_ls", {
			settings = {
				Lua = {
					runtime = { version = "LuaJIT" },
					workspace = {
						library = vim.api.nvim_get_runtime_file("", true),
						checkThirdParty = false,
					},
					diagnostics = { globals = { "vim" } },
					hint = { enable = true },
				},
			},
		})

		vim.lsp.config("clangd", {
			cmd = {
				"clangd",
				"--background-index",
				"--clang-tidy",
				"--completion-style=detailed",
				"--header-insertion=never",
				"--pch-storage=memory",
				"--offset-encoding=utf-16",
			},
			root_markers = {
				"compile_commands.json",
				"compile_flags.txt",
				".clangd",
				"CMakeLists.txt",
				"meson.build",
				"Makefile",
				".git",
			},
		})

		vim.lsp.config("asm_lsp", {
			filetypes = { "asm", "nasm", "vmasm", "s", "S" },
		})

		local ts_inlay = {
			includeInlayParameterNameHints = "literals",
			includeInlayParameterNameHintsWhenArgumentMatchesName = false,
			includeInlayFunctionParameterTypeHints = true,
			includeInlayVariableTypeHints = false,
			includeInlayPropertyDeclarationTypeHints = true,
			includeInlayFunctionLikeReturnTypeHints = true,
			includeInlayEnumMemberValueHints = true,
		}

		vim.lsp.config("ts_ls", {
			settings = {
				typescript = { inlayHints = ts_inlay },
				javascript = { inlayHints = ts_inlay },
			},
		})

		local function java_style()
			local root = vim.fs.root(0, { ".idea", ".git", "pom.xml", "build.gradle", "build.gradle.kts" })
			local candidates = {}
			if root then
				table.insert(candidates, vim.fs.joinpath(root, ".idea", "eclipse-formatter.xml"))
				table.insert(candidates, vim.fs.joinpath(root, "eclipse-formatter.xml"))
			end
			table.insert(candidates, vim.fs.joinpath(vim.fn.stdpath("config"), "styles", "intellij-java.xml"))
			for _, path in ipairs(candidates) do
				if vim.uv.fs_stat(path) then
					return path
				end
			end
			return nil
		end

		vim.lsp.config("jdtls", {
			settings = {
				java = {
					signatureHelp = { enabled = true },
					inlayHints = { parameterNames = { enabled = "literals" } },
					format = {
						enabled = true,
						settings = {
							url = java_style(),
							profile = "IntelliJ",
						},
					},
				},
			},
		})

		vim.lsp.config("kotlin_lsp", {
			single_file_support = false,
		})

		vim.lsp.config("pyright", {
			settings = {
				pyright = { disableOrganizeImports = true },
				python = { analysis = { ignore = { "*" }, typeCheckingMode = "basic" } },
			},
		})

		local servers = {
			clangd = "clangd",
			asm_lsp = "asm-lsp",
			pyright = "pyright-langserver",
			ruff = "ruff",
			lua_ls = "lua-language-server",
			ts_ls = "typescript-language-server",
			jdtls = "jdtls",
			kotlin_lsp = "kotlin-ls",
			marksman = "marksman",
		}

		local missing = {}
		for server, bin in pairs(servers) do
			if vim.fn.executable(bin) == 1 then
				vim.lsp.enable(server)
			else
				table.insert(missing, server .. " (" .. bin .. ")")
			end
		end

		vim.api.nvim_create_user_command("LspMissing", function()
			if #missing == 0 then
				vim.notify("all configured servers are installed")
			else
				table.sort(missing)
				vim.notify("not on $PATH:\n  " .. table.concat(missing, "\n  "))
			end
		end, { desc = "List configured servers that aren't installed" })

		------------------------------------------------------------------

		vim.diagnostic.config({
			virtual_text = { spacing = 2, prefix = "*" },
			severity_sort = true,
			float = { border = "rounded", source = true },
		})

		vim.api.nvim_create_autocmd("LspAttach", {
			callback = function(ev)
				local client = vim.lsp.get_client_by_id(ev.data.client_id)
				if not client then
					return
				end

				if client:supports_method("textDocument/inlayHint") then
					vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })
				end

				if client:supports_method("textDocument/documentHighlight") then
					local group = vim.api.nvim_create_augroup("lsp_highlight", { clear = false })
					vim.api.nvim_create_autocmd({ "CursorHold" }, {
						group = group,
						buffer = ev.buf,
						callback = vim.lsp.buf.document_highlight,
					})
					vim.api.nvim_create_autocmd({ "CursorMoved", "InsertEnter" }, {
						group = group,
						buffer = ev.buf,
						callback = vim.lsp.buf.clear_references,
					})
				end
			end,
		})
	end,
}
