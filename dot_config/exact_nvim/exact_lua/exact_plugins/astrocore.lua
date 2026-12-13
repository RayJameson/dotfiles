local mid_mapping = false
---@type LazySpec
return {
  "AstroNvim/astrocore",
  opts_extend = { "options.opt.diffopt" },
  ---@type AstroCoreOpts
  opts = {
    -- Configure core features of AstroNvim
    features = {
      large_buf = { size = 1024 * 500, lines = 10000 }, -- set global limits for large files for disabling features like treesitter
      autopairs = true, -- enable autopairs at start
      cmp = true, -- enable completion at start
      highlighturl = true, -- highlight URLs at start
      diagnostics = true,
      notifications = true, -- enable notifications at start
    },
    -- Diagnostics configuration (for vim.diagnostics.config({...})) when diagnostics are on
    diagnostics = {
      underline = false,
      update_in_insert = false,
    },
    -- vim options can be configured here
    options = {
      opt = {
        -- set to true or false etc.
        relativenumber = true, -- sets vim.opt.relativenumber
        number = true, -- sets vim.opt.number
        spell = false, -- sets vim.opt.spell
        wrap = false, -- sets vim.opt.wrap
        path = "**",
        showtabline = 0,
        -- set to true or false etc.
        signcolumn = "auto:2", -- sets vim.opt.signcolumn to auto
        swapfile = false,
        colorcolumn = "120",
        foldcolumn = "auto:1",
        diffopt = { "vertical" },
        scrollopt = { "ver", "jump", "hor" }, -- sync horizontal scroll in scrollbind windows (codediff)
        tabstop = 4,
        guicursor = "n-v-c-sm:block-Cursor,i-ci-ve:ver25-Cursor,r-cr-o:hor20-Cursor",
        softtabstop = 4,
        shiftwidth = 4,
        foldenable = true,
        viewoptions = "folds",
        smarttab = true,
        clipboard = "",
        autoindent = true,
        smartindent = true,
        autochdir = false,
        list = true,
        showbreak = "↪ ",
        timeoutlen = 300,
        title = true,
        listchars = {
          tab = "→ ",
          nbsp = "␣",
          trail = "•",
          extends = "⟩",
          precedes = "⟨",
        },
        fillchars = {
          eob = " ",
          fold = " ",
          foldopen = "",
          foldclose = "",
        },
      },
      g = { -- vim.g.<key>
        loaded_perl_provider = false,
        loaded_ruby_provider = false,
        loaded_node_provider = false,
        loaded_python3_provider = false,
        -- configure global vim variables (vim.g)
        -- NOTE: `mapleader` and `maplocalleader` must be set in the AstroNvim opts or before `lazy.setup`
        -- This can be found in the `lua/lazy_setup.lua` file
      },
    },
    commands = {},
    mappings = {
      n = {
        ["<Esc>"] = {
          function() vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace("nvim.multicursor"), 0, -1) end,
          desc = "Clear multicursors",
        },
      },
    },
    on_keys = {
      auto_hlsearch = {
        function(char)
          if mid_mapping then return end
          local new_hlsearch
          if vim.fn.mode() == "n" then
            new_hlsearch = vim.tbl_contains({ "<CR>", "n", "N", "*", "#", "?", "/" }, vim.fn.keytrans(char))
          elseif vim.fn.mode() == "c" then
            new_hlsearch = vim.tbl_contains({ "<C-Y>", "<C-E>", "n", "y" }, vim.fn.keytrans(char))
          else
            return
          end
          if vim.o.hlsearch ~= new_hlsearch then vim.opt.hlsearch = new_hlsearch end
          mid_mapping = true
          vim.schedule(function() mid_mapping = false end)
        end,
      },
    },
    autocmds = {
      bufferline = false,
      JsonFormatprg = {
        {
          event = "FileType",
          pattern = "json",
          callback = function() vim.opt_local.formatprg = vim.fn.executable("jq") == 1 and "jq" or "" end,
        },
      },
      ShellFilterCursor = {
        {
          event = "ShellFilterPost",
          desc = "Reset cursor shape: nvim leaves the operator-pending shape after !{motion}",
          callback = function()
            vim.schedule(function()
              if vim.api.nvim_get_mode().mode == "n" then vim.cmd.normal { args = { ":\27" }, bang = true } end
            end)
          end,
        },
      },
      Terminal = {
        {
          event = "TermOpen",
          desc = "Disable numbers in terminal window and map q to close it",
          callback = function(args)
            vim.opt_local.number = false
            vim.opt_local.relativenumber = false
            vim.opt_local.foldcolumn = "0"
            vim.opt_local.signcolumn = "no"
            vim.keymap.set("n", "q", "<Cmd>close<CR>", { buffer = args.buf, silent = true })
          end,
        },
      },
      QuickFix = {
        {
          event = "FileType",
          pattern = "qf",
          callback = function()
            vim.opt_local.colorcolumn = ""
            vim.opt_local.signcolumn = "auto:9"
            vim.opt_local.relativenumber = true
            vim.opt_local.list = false
          end,
        },
      },
      DynamicColorColumn = {
        {
          event = "FileType",
          pattern = { "markdown", "dockerfile", "make", "http" },
          callback = function() vim.opt_local.colorcolumn = "" end,
        },
        {
          event = "FileType",
          pattern = "gitcommit",
          callback = function() vim.opt_local.colorcolumn = "71" end,
        },
      },
      FileSceletons = (function()
        local result = {}
        for file_extension, command in pairs {
          sh = "bash",
          zsh = "zsh",
          fish = "fish",
          ksh = "ksh",
          awk = "awk",
        } do
          table.insert(result, {
            event = "BufNewFile",
            pattern = "*." .. file_extension,
            callback = function()
              vim.api.nvim_buf_set_lines(0, 0, 0, true, {
                "#!/usr/bin/env " .. command,
              })
            end,
          })
        end
        return result
      end)(),
      HelpPages = {
        {
          event = "BufEnter",
          callback = function(args)
            if vim.bo[args.buf].buftype == "help" or vim.bo[args.buf].filetype == "man" then
              vim.defer_fn(function() vim.cmd.wincmd { "T", mods = { silent = true } } end, 10)
            end
          end,
        },
      },
    },
  },
}
