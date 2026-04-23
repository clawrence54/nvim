-- plugins with lazy.nvim
local lazypath = vim.fn.stdpath "data" .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    local lazyrepo = "https://github.com/folke/lazy.nvim.git"
    local out = vim.fn.system { "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath }
    if vim.v.shell_error ~= 0 then error("Error cloning lazy.nvim:\n" .. out) end
end

---@type vim.option
local rtp = vim.opt.rtp
rtp:prepend(lazypath)

require("lazy").setup({
	-- indentation help
	{
		"NMAC427/guess-indent.nvim", opts = {}
	},

	-- Gitsigns in the sidebar
	{
		"lewis6991/gitsigns.nvim",
		opts = {
			-- change how different statuses are shown
			signs = {
				add          = { text = "+" },
				change       = { text = "~" },
				delete       = { text = "_" },
				topdelete    = { text = "‾" },
				changedelete = { text = "~" },
			},
		},
	},

	-- Show motions if you're stuck
	{
		"folke/which-key.nvim",
		event = "VimEnter",
		opts = {
			delay = 250,
			icons = { mappings = vim.g.have_nerd_font },
			spec = {
				{ "<leader>f", group = "[F]ind", mode = { "n", "v" } },
				{ "<leader>gt", group = "[G]o [T]d", mode = { "n", "v" } },
			},
		},
	},

	-- Telescoe fuzzy-finder (actually goated)
	{
		"nvim-telescope/telescope.nvim",
		enabled = true,
		event = "VimEnter",
		dependencies = {
			"nvim-lua/plenary.nvim",
			{
				"nvim-telescope/telescope-fzf-native.nvim",
				build = "make",
				cond = function() return vim.fn.executable "make" == 1 end,
			},
			{
				"nvim-telescope/telescope-ui-select.nvim"
			},
			{
				"nvim-tree/nvim-web-devicons",
				enabled = vim.g.have_nerd_font },
			},
			config = function()
				require("telescope").setup{
					extensions = {
						["ui-select"] = { require("telescope.themes").get_dropdown() },
					},
				}
				-- enable extensions if installed
				pcall(require("telescope").load_extension, "fzf")
				pcall(require("telescope").load_extension, "ui-select")

		-- telescope keybinds
		local builtin = require("telescope.builtin")
		vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "[F]ind [F]iles" })
		vim.keymap.set("n", "<leader>fw", builtin.grep_string, { desc = "[F]ind [W]ord" })
		vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "[F]ind by [G]rep" })
		vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "[F]ind [B]uffers" })


		-- this runs when LSP attaches for each buffer
		vim.api.nvim_create_autocmd("LspAttach", {
		    group = vim.api.nvim_create_augroup("telescope-lsp-attach", { clear = true }),
		    callback = function(event)
			local buf = event.buf

			-- keybinds for lsp with telescope
			vim.keymap.set("n", "<leader>gtr", builtin.lsp_references, { buffer = buf, desc = "[G]o [T]o [R]eferences" })
			vim.keymap.set("n", "<leader>gti", builtin.lsp_implementations, {buffer = buf, desc = "[G]o [T]o [I]mplementation" })
			-- To return from definition: <C-t>
			vim.keymap.set("n", "<leader>gtd", builtin.lsp_definitions, { buffer = buf, desc = "[G]o [T]o [D]efinition" })
			vim.keymap.set("n", "<leader>gds", builtin.lsp_document_symbols, { buffer = buf, desc = "[G]et [D]ocument [S]ymbols" })
			vim.keymap.set("n", "<leader>gws", builtin.lsp_dynamic_workspace_symbols, { buffer = buf, desc = "[G]et [W]orkspace [S]ymbols" })
			-- for seeing the declaration for the actual type of a variable
			vim.keymap.set("n", "<leader>gttd", builtin.lsp_type_definitions, { buffer = buf, desc = "[G]o [T]o [T]ype [D]efinition" })
		    end,
		})
		vim.keymap.set("n", "<leader><leader>", function()
		    builtin.current_buffer_fuzzy_find(require("telescope.themes").get_dropdown {
			winblend = 10,
			previewer = false,
		    })
		end, { desc = "Search in open file" })

		vim.keymap.set("n", "<leader>/", 
		function()
			builtin.live_grep {
				grep_open_files = true,
				prompt_title = "Search in Open Files",
			}
		end,
		{ desc = "Search in Open Files" }
	)
	vim.keymap.set("n", "<leader>fn", function() builtin.find_files { cwd = vim.fn.stdpath "config" } end, { desc = "[F]ind in [N]eovim files" })
end,
	},

	-- LSP
	{
		"neovim/nvim-lspconfig",
		dependencies = {
			{
				"mason-org/mason.nvim", opts = {}
			},
			{
				"WhoIsSethDaniel/mason-tool-installer.nvim"
			},
			{
				"j-hui/fidget.nvim", opts = {}
			},
			{
				"saghen/blink.cmp",
			},
		},
		config = function()
			vim.api.nvim_create_autocmd("LspAttach", {
				group = vim.api.nvim_create_augroup("kickstart-lsp-attach", { clear = true }),
				callback = function(event)
					local map = function(keys, func, desc, mode)
						mode = mode or "n"
						vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
					end
					map("<leader>lr", vim.lsp.buf.rename, "[L]SP [R]ename")
					map("<leader>lca", vim.lsp.buf.code_action, "[L]SP [C]ode [A]ction", { "n", "x" })
					map("<leader>gtD", vim.lsp.buf.declaration, "[G]o [T]o [D]eclaration")
					local client = vim.lsp.get_client_by_id(event.data.client_id)
					if client and client:supports_method("textDocument/documentHighlight", event.buf) then
						local highlight_augroup = vim.api.nvim_create_augroup("kickstart-lsp", {clear = false })
						vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
							buffer = event.buf,
							group = highlight_augroup,
							callback = vim.lsp.buf.clear_references,
						})
						vim.api.nvim_create_autocmd("LspDetach", {
							group = vim.api.nvim_create_augroup("kickstart-lsp-detach", { clear = true }),
							callback = function(event2)
								vim.lsp.buf.clear_references()
								vim.api.nvim_clear_autocmds { group = "kickstart-lsp-highlight", buffer = event2.buf }
							end,
						})
					end
				end,
			})

			local capabilities = require("blink.cmp").get_lsp_capabilities()
			local servers = {
				clangd = {},
			}
			local ensure_installed = vim.tbl_keys(servers or {})
			vim.list_extend(ensure_installed, {
			})

	    require("mason-tool-installer").setup { ensure_installed = ensure_installed }

	    for name, server in pairs(servers) do
		    server.capabilities = vim.tbl_deep_extend("force", {}, capabilities, server.capabilities or {})
		    vim.lsp.config(name, server)
		    vim.lsp.enable(name)
	    end
    end,
    },

    -- Formatter
    {
	    "stevearc/conform.nvim",
	    event = { "BufWritePre" },
	    cmd = { "ConformInfo" },
	    keys = {
		    {
			    "<leader>bf",
			    function() require("conform").format { async = true, lsp_format = "fallback" } end,
			    mode = "",
			    desc = "[B]uffer [F]ormat",
		    },
	    },
	    opts = {
		    notify_on_error = false,
		    format_on_save = function(bufnr)
			    local disable_filetypes = { c = true, cpp = true }
			    if disable_filetypes[vim.bo[bufnr].filetype] then
				    return nil
			    else
				    return {
					    timeout_ms = 500,
					    lsp_format = "fallback",
				    }
			    end
		    end,
		    formatters_by_ft = {
			    lua = { "stylua" },
		    },
	    },
    },

    -- Autocompletion
    {
	    'saghen/blink.cmp',
	    event = 'VimEnter',
	    version = '1.*',
	    dependencies = {
		    -- Snippet Engine
		    {
			    'L3MON4D3/LuaSnip',
			    version = '2.*',
			    build = (function()
				    -- Build Step is needed for regex support in snippets.
				    -- This step is not supported in many windows environments.
				    -- Remove the below condition to re-enable on windows.
				    if vim.fn.has 'win32' == 1 or vim.fn.executable 'make' == 0 then return end
				    return 'make install_jsregexp'
			    end)(),
			    dependencies = {
				    -- `friendly-snippets` contains a variety of premade snippets.
				    --    See the README about individual language/framework/plugin snippets:
				    --    https://github.com/rafamadriz/friendly-snippets
				    -- {
					    --   'rafamadriz/friendly-snippets',
					    --   config = function()
						    --     require('luasnip.loaders.from_vscode').lazy_load()
						    --   end,
						    -- },
					    },
					    opts = {},
				    },
			    },
			    --- @module 'blink.cmp'
			    --- @type blink.cmp.Config
			    opts = {
				    keymap = {
					    -- 'default' (recommended) for mappings similar to built-in completions
					    --   <c-y> to accept ([y]es) the completion.
					    --    This will auto-import if your LSP supports it.
					    --    This will expand snippets if the LSP sent a snippet.
					    -- 'super-tab' for tab to accept
					    -- 'enter' for enter to accept
					    -- 'none' for no mappings
					    --
					    -- For an understanding of why the 'default' preset is recommended,
					    -- you will need to read `:help ins-completion`
					    --
					    -- No, but seriously. Please read `:help ins-completion`, it is really good!
					    --
					    -- All presets have the following mappings:
					    -- <tab>/<s-tab>: move to right/left of your snippet expansion
					    -- <c-space>: Open menu or open docs if already open
					    -- <c-n>/<c-p> or <up>/<down>: Select next/previous item
					    -- <c-e>: Hide menu
					    -- <c-k>: Toggle signature help
					    --
					    -- See :h blink-cmp-config-keymap for defining your own keymap
					    preset = 'super-tab',

			-- For more advanced Luasnip keymaps (e.g. selecting choice nodes, expansion) see:
			--    https://github.com/L3MON4D3/LuaSnip?tab=readme-ov-file#keymaps
		    },

		    appearance = {
			-- 'mono' (default) for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
			-- Adjusts spacing to ensure icons are aligned
			nerd_font_variant = 'mono',
		    },

		    completion = {
			-- By default, you may press `<c-space>` to show the documentation.
			-- Optionally, set `auto_show = true` to show the documentation after a delay.
			documentation = { auto_show = false, auto_show_delay_ms = 500 },
		    },

		    sources = {
			default = { 'lsp', 'path', 'snippets' },
		    },

		    snippets = { preset = 'luasnip' },

		    -- Blink.cmp includes an optional, recommended rust fuzzy matcher,
		    -- which automatically downloads a prebuilt binary when enabled.
		    --
		    -- By default, we use the Lua implementation instead, but you may enable
		    -- the rust implementation via `'prefer_rust_with_warning'`
		    --
		    -- See :h blink-cmp-config-fuzzy for more information
		    fuzzy = { implementation = 'lua' },

		    -- Shows a signature help window while you type arguments for a function
		    signature = { enabled = true },
		},
	    },

	    -- colorschemes
	    {
		    "folke/tokyonight.nvim",
		    --priority = 1000,
		    config = function()
			    ---@diognostic disable-next-line: missing-fields
			    require("tokyonight").setup {
				    transparent = true,
				    styles = {
					    comments = { italic = true },
				    },
			    }
			    --vim.cmd.colorscheme "tokyonight-storm"
		    end,
	    },

	    {
		    "vague-theme/vague.nvim",
		    lazy = false, -- make sure we load this during startup if it is your main colorscheme
		    priority = 1000, -- make sure to load this before all the other plugins
		    config = function()
			    require("vague").setup({
				    -- optional configuration here
				    transparent = true,
			    })
			    vim.cmd("colorscheme vague")
		    end
	    },

	    -- TODO comments
	    { 
		    'folke/todo-comments.nvim', event = 'VimEnter', dependencies = { 'nvim-lua/plenary.nvim' }, opts = { signs = false }
	    },

	    -- Treesitter
	    {
		    'nvim-treesitter/nvim-treesitter',
		    lazy = false,
		    build = ":TSUpdate",
		    config = function()
			    local filetypes = { 'bash', 'c', 'cpp', 'diff', 'html', 'lua', 'luadoc', 'markdown', 'markdown_inline', 'query', 'vim', 'vimdoc' }
			    require('nvim-treesitter').install(filetypes)
			    vim.api.nvim_create_autocmd('FileType', {
				    pattern = filetypes,
				    callback = function() vim.treesitter.start() end,
			    })
		    end,
	    },

	    -- Cmake tools
	    {
		    "Civitasv/cmake-tools.nvim", opts = {}
	    },
    },

	{
		ui = {
			icons = vim.g.have_nerd_font and {} or {
				cmd = '⌘',
				config = '🛠',
				event = '📅',
				ft = '📂',
				init = '⚙',
				keys = '🗝',
				plugin = '🔌',
				runtime = '💻',
				require = '🌙',
				source = '📄',
				start = '🚀',
				task = '📌',
				lazy = '💤 ',
			},
		},
	})
