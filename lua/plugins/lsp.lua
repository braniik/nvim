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

		local function java_style(root)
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
						onType = { enabled = true },
						settings = {
							profile = "IntelliJ",
						},
					},
				},
			},
			before_init = function(params, config)
				config.settings.java.format.settings.url = java_style(config.root_dir)
				params.initializationOptions = params.initializationOptions or {}
				params.initializationOptions.settings = config.settings
			end,
		})

		vim.lsp.config("kotlin_lsp", {
			workspace_required = true,
		})

		vim.lsp.config("pyright", {
			settings = {
				pyright = { disableOrganizeImports = true },
				python = { analysis = { ignore = { "*" }, typeCheckingMode = "basic" } },
			},
		})

		local servers = {
			"clangd",
			"asm_lsp",
			"pyright",
			"ruff",
			"lua_ls",
			"ts_ls",
			"jdtls",
			"kotlin_lsp",
			"marksman",
			"yamlls",
			"taplo",
			"lemminx",
		}
		local fn_cmd_bins = {
			ts_ls = "typescript-language-server",
			jdtls = "jdtls",
			yamlls = "yaml-language-server",
		}

		local missing = {}
		for _, server in ipairs(servers) do
			local cmd = (vim.lsp.config[server] or {}).cmd
			local bin = type(cmd) == "table" and cmd[1] or fn_cmd_bins[server] or server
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

				local on_type = { clangd = true, jdtls = true }
				if on_type[client.name] and client:supports_method("textDocument/onTypeFormatting") then
					vim.lsp.on_type_formatting.enable(true, { client_id = client.id })
				end

				if client:supports_method("textDocument/documentHighlight") then
					local group = vim.api.nvim_create_augroup("lsp_highlight", { clear = false })
					vim.api.nvim_clear_autocmds({ group = group, buffer = ev.buf })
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
