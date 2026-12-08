-- Defaults --------------------------------------------------------------- {{{

vim.lsp.config("*", {})

vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(ev)
		local client = vim.lsp.get_client_by_id(ev.data.client_id)
		client.server_capabilities.semanticTokensProvider = nil

		vim.bo[ev.buf].tagfunc = nil
		vim.bo[ev.buf].formatexpr = nil
	end,
})

vim.api.nvim_create_autocmd("DiagnosticChanged", {
	callback = function(args)
		vim.diagnostic.setqflist({ open = false })
	end,
})

vim.diagnostic.config({
	virtual_text = true,
	update_in_insert = true,
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = "●",
			[vim.diagnostic.severity.WARN] = "▲",
			[vim.diagnostic.severity.INFO] = "ℹ",
			[vim.diagnostic.severity.HINT] = "➤",
		},
	},
	float = {
		header = "",
		scope = "cursor",
	},
})

vim.api.nvim_create_autocmd("FileType", {
	pattern = { "ruby", "rust", "c", "cpp", "go" },
	callback = function()
		local opts = { noremap = true, silent = true, buffer = true }
		vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
		vim.keymap.set("n", "<leader>t", vim.lsp.buf.hover, opts)
		vim.keymap.set("n", "gy", vim.lsp.buf.type_definition, opts)
		vim.keymap.set("n", "gi", vim.lsp.buf.implementation, opts)
		vim.keymap.set("n", "<leader>ir", vim.lsp.buf.references, opts)
		vim.keymap.set("n", "<leader>ic", vim.lsp.buf.rename, opts)
		vim.keymap.set("n", "<leader>.", vim.lsp.buf.code_action, opts)
		vim.keymap.set("n", "K", vim.diagnostic.open_float, opts)
	end,
})

-- }}}
-- Rust ------------------------------------------------------------------- {{{

vim.lsp.config("rust-analyzer", {
	cmd = { "rust-analyzer" },
	filetypes = { "rust" },
})

-- }}}
-- C/C++ ------------------------------------------------------------------ {{{

-- Prefer the clangd from the Bazel LLVM toolchain, if there is one.
-- Otherwise use the one on PATH, which finds build/compile_commands.json
-- on its own (e.g., in CMake projects).
--
-- Toolchains live in the output base's external/, not the execroot's.
-- bazel-out points to <output_base>/execroot/<workspace>/bazel-out, so
-- ../../.. is the output base. The _llvm repo has the real binaries (the
-- one without the suffix is a wrapper repo).
local bazel_out = vim.fs.find("bazel-out", { upward = true, path = vim.fn.getcwd() })[1]
local bazel_clangd = bazel_out
		and vim.fn.glob(bazel_out .. "/../../../external/llvm_toolchain_*_llvm/bin/clangd", false, true)
	or {}

vim.lsp.config("clangd", {
	cmd = { bazel_clangd[#bazel_clangd] or "clangd" },
	filetypes = { "c", "cpp" },
})

-- }}}
-- Harper (markdown, pandoc) ---------------------------------------------- {{{
-- vim.lsp.set_log_level("trace")
-- vim.lsp.config("harper", {
--   cmd = { "harper-ls", "--stdio" },
--   filetypes = { "pandoc" },
--   root_markers = { ".harper-dictionary.txt", ".git" },
-- })
-- }}}
-- Ruby ------------------------------------------------------------------- {{{

local sorbet_cmd = { "sorbet", "--lsp", "--debug-log-file=/tmp/sorbet-nvim.log" }
if vim.fn.filereadable("sorbet/config") == 0 then
	local script_dir = vim.fn.fnamemodify(vim.fn.resolve(vim.fn.expand("<sfile>:p")), ":h")
	table.insert(sorbet_cmd, "-e")
	table.insert(sorbet_cmd, "0")
	table.insert(sorbet_cmd, vim.fn.fnamemodify(script_dir, ":p") .. ".empty")
end

if not (vim.fn.fnamemodify(vim.fn.getcwd(), ":p") == vim.env.HOME .. "/stripe/pay-server") then
	vim.lsp.config("sorbet", {
		cmd = sorbet_cmd,
		filetype = "ruby",
		root_dir = vim.fn.getcwd(),
		on_attach = function(client, bufnr)
			vim.api.nvim_buf_create_user_command(bufnr, "SorbetHierarchyReferences", function()
				local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
				params["context"] = {
					includeDeclaration = true,
				}
				client:request("sorbet/hierarchyReferences", params, function(err, res)
					if err or not res or (#res == 0) then
						return
					end

					local items = vim.lsp.util.locations_to_items(res, client.offset_encoding)
					vim.fn.setloclist(0, items)
					vim.cmd.lopen()
				end, bufnr)
			end, {})
		end,
	})
end

-- }}}
-- Go --------------------------------------------------------------------- {{{

local results = vim.fs.find("bin/gopls.sh", {
	upward = true,
	path = vim.fn.getcwd(),
})

if #results > 0 then
	gopls_cmd = { results[1] }
else
	gopls_cmd = { "gopls" }
end

vim.lsp.config("gopls", {
	cmd = gopls_cmd,
	filetypes = { "go" },
	settings = {
		gopls = {
			["build.directoryFilters"] = {
				"-bazel-bin",
				"-bazel-gocode",
				"-bazel-out",
				"-bazel-testlogs",
				"-vendor/github.com/containernetworking/plugins/pkg/ns",
				"-vendor/github.com/bsm/go-sparkey",
				"-puppet-config",
			},
			["formatting.local"] = "git.corp.stripe.com/stripe-internal/gocode",
		},
	},
})

-- }}}

-- Enable everything ------------------------------------------------------
-- vim.lsp.enable({ "rust-analyzer", "clangd", "sorbet", "harper" })
vim.lsp.enable({ "rust-analyzer", "clangd", "sorbet", "gopls" })

-- vim:fdm=marker
