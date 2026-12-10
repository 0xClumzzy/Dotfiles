return {
  -- Statusline
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    opts = {
      options = {
        theme = "auto",
        globalstatus = true,
        component_separators = { left = "", right = "" },
        section_separators = { left = "", right = "" },
        disabled_filetypes = { statusline = { "dashboard", "alpha", "snacks_dashboard" } },
        ignore_focus = { "neo-tree", "NvimTree", "toggleterm" },
      },
      sections = {
        lualine_a = { { "mode", right_padding = 2 } },
        lualine_b = {
          "branch",
          "diff",
          { "diagnostics", symbols = { error = " ", warn = " ", info = " ", hint = " " } },
        },
        lualine_c = {
          { "filename", path = 1, symbols = { modified = " ●", readonly = " ", unnamed = "[No Name]" } },
        },
        lualine_x = { "searchcount", "encoding", "fileformat", { "filetype", colored = true, icon_only = true } },
        lualine_y = { "progress" },
        lualine_z = { "location" },
      },
      extensions = { "lazy", "mason", "neo-tree", "quickfix", "toggleterm" },
    },
  },

  -- Bufferline
  {
    "akinsho/bufferline.nvim",
    version = "*",
    event = "VeryLazy",
    keys = {
      { "<leader>bp", "<Cmd>BufferLineTogglePin<CR>", desc = "Toggle pin" },
      { "<leader>bP", "<Cmd>BufferLineGroupClose ungrouped<CR>", desc = "Delete non-pinned buffers" },
      { "<leader>br", "<Cmd>BufferLineCloseRight<CR>", desc = "Delete buffers to the right" },
      { "<leader>bl", "<Cmd>BufferLineCloseLeft<CR>", desc = "Delete buffers to the left" },
      { "[b", "<cmd>BufferLineCyclePrev<cr>", desc = "Prev buffer" },
      { "]b", "<cmd>BufferLineCycleNext<cr>", desc = "Next buffer" },
    },
    opts = {
      options = {
        mode = "buffers",
        separator_style = "slant",
        show_buffer_close_icons = false,
        show_close_icon = false,
        show_buffer_icons = true,
        color_icons = true,
        modified_icon = "●",
        indicator = { style = "underline" },
        diagnostics = "nvim_lsp",
        always_show_bufferline = true,
        offsets = {
          { filetype = "neo-tree", text = "File Explorer", highlight = "Directory", text_align = "left" },
        },
      },
    },
  },

  -- Indent guides
  {
    "lukas-reineke/indent-blankline.nvim",
    event = { "BufReadPost", "BufNewFile" },
    main = "ibl",
    opts = {
      indent = { char = "│" },
      scope = { enabled = true, show_start = true },
    },
  },

  -- Which-key
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "modern",
      delay = 200,
      win = { border = "rounded" },
    },
    keys = {
      { "<leader>?", function() require("which-key").show({ global = false }) end, desc = "Buffer keymaps" },
    },
  },

  -- Noice (command line UI)
  {
    "folke/noice.nvim",
    event = "VeryLazy",
    opts = {
      lsp = {
        override = {
          ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
          ["vim.lsp.util.stylize_markdown"] = true,
          ["cmp.entry.get_documentation"] = true,
        },
      },
      presets = {
        bottom_search = true,
        command_palette = true,
        long_message_to_split = true,
        inc_rename = false,
        lsp_doc_border = true,
      },
    },
    dependencies = {
      "MunifTanjim/nui.nvim",
      "rcarriga/nvim-notify",
    },
  },

  -- Notify
  {
    "rcarriga/nvim-notify",
    opts = {
      timeout = 3000,
      max_height = function() return math.floor(vim.o.lines * 0.75) end,
      max_width = function() return math.floor(vim.o.columns * 0.75) end,
      background_colour = "#000000",
      render = "compact",
      stages = "fade_in_slide_out",
    },
  },

  -- Dashboard / start screen
  {
    "nvimdev/dashboard-nvim",
    event = "VimEnter",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = function()
      local v = vim.version()
      local headers = {
        -- neovim block logo
        {
          "",
          " ███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗",
          " ████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║",
          " ██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║",
          " ██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║",
          " ██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║",
          " ╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝",
          "",
        },
        -- 0x block logo
        {
          "",
          "  ██████╗ ██╗  ██╗",
          " ██╔═████╗╚██╗██╔╝",
          " ██║██╔██║ ╚███╔╝ ",
          " ████╔╝██║ ██╔██╗ ",
          " ╚██████╔╝██╔╝ ██╗",
          "  ╚═════╝ ╚═╝  ╚═╝",
          "",
        },
      }
      math.randomseed(os.time())
      local header = headers[math.random(#headers)]
      header[#header] = "   0x rice · nvim " .. v.major .. "." .. v.minor .. "." .. v.patch
      header[#header + 1] = ""

      -- Gradient header: one highlight group per line, applied as extmarks
      -- once the dashboard has rendered.
      local ns = vim.api.nvim_create_namespace("dashboard_gradient")
      local stops = { { 94, 234, 212 }, { 125, 255, 176 }, { 192, 132, 252 } } -- teal -> mint -> violet
      for i = 1, #header do
        local t = (i - 1) / math.max(#header - 1, 1)
        local seg = t < 0.5 and 1 or 2
        local lt = (t - (seg == 1 and 0 or 0.5)) * 2
        local a, b = stops[seg], stops[seg + 1]
        local r = math.floor(a[1] + (b[1] - a[1]) * lt)
        local g = math.floor(a[2] + (b[2] - a[2]) * lt)
        local bl = math.floor(a[3] + (b[3] - a[3]) * lt)
        vim.api.nvim_set_hl(0, "DashboardHeaderGrad" .. i, {
          fg = string.format("#%02x%02x%02x", r, g, bl),
          bold = true,
        })
      end
      vim.api.nvim_create_autocmd("User", {
        pattern = "DashboardLoaded",
        callback = function()
          local buf = vim.api.nvim_get_current_buf()
          vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
          local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
          local from = 1
          for i = 1, #header do
            local text = header[i]:gsub("^%s+", ""):gsub("%s+$", "")
            if #text > 0 then
              for lnum = from, #lines do
                local s = lines[lnum]:find(text, 1, true)
                if s then
                  vim.api.nvim_buf_set_extmark(buf, ns, lnum - 1, s - 1, {
                    end_col = s - 1 + #text,
                    hl_group = "DashboardHeaderGrad" .. i,
                  })
                  from = lnum
                  break
                end
              end
            end
          end
        end,
      })

      return {
        theme = "hyper",
        shortcut_type = "letter",
        hide = { statusline = true, tabline = true, winbar = true },
        config = {
          header = header,
          week_header = { enable = false },
          packages = { enable = true }, -- startuptime + plugin count
          project = {
            enable = true,
            limit = 6,
            icon = " ",
            label = " Projects",
            action = function(path)
              vim.cmd("Telescope find_files cwd=" .. vim.fn.fnameescape(path))
            end,
          },
          mru = { enable = true, limit = 8, icon = " ", label = " Recent", cwd_only = false },
          shortcut = {
            { desc = " Find", group = "Function", key = "f", action = "Telescope find_files" },
            { desc = " Grep", group = "@property", key = "g", action = "Telescope live_grep" },
            {
              desc = " Dots",
              group = "Comment",
              key = "d",
              action = function()
                vim.cmd("Telescope find_files cwd=" .. vim.fn.expand("~/Dotfiles"))
              end,
            },
            { desc = " Git", group = "DiagnosticWarn", key = "G", action = "LazyGit" },
            { desc = " New", group = "String", key = "n", action = "enew" },
            { desc = " Plug", group = "Number", key = "l", action = "Lazy" },
            { desc = " Sess", group = "Title", key = "s", action = function()
              local dir = vim.fn.stdpath("state") .. "/sessions"
              local files = vim.fn.globpath(dir, "*", false, true)
              vim.ui.select(files, { prompt = "Session:" }, function(choice)
                if choice then
                  vim.cmd("source " .. vim.fn.fnameescape(choice))
                end
              end)
            end },
            { desc = " Mason", group = "DiagnosticInfo", key = "m", action = "Mason" },
            { desc = " Quit", group = "Error", key = "q", action = "qa" },
          },
          footer = function()
            local quotes = {
              "sharp tools make good work",
              "measure twice, cut once",
              "the terminal is the hearth of the home",
              "simplicity is prerequisite for reliability",
              "make it work, make it right, make it fast",
              "rice is a lifestyle, not a setting",
            }
            local q = quotes[math.random(#quotes)]
            local lines = {
              "",
              '  "' .. q .. '"',
              "",
              "  " .. os.date("%A %d %B · %H:%M"),
            }
            local ok, out = pcall(vim.fn.systemlist, {
              "git",
              "-C",
              vim.fn.expand("~/Dotfiles"),
              "status",
              "--porcelain",
              "-b",
            })
            if ok and out and #out > 0 then
              local branch = out[1]:gsub("^## ", ""):gsub("%.%.%..*$", "")
              local dirty = #out > 1 and ("  ·  " .. (#out - 1) .. " changed") or "  ·  clean"
              lines[#lines + 1] = "   " .. branch .. dirty
            end
            lines[#lines + 1] = ""
            return lines
          end,
        },
      }
    end,
  },
}
