-- Active theme is set at the bottom (LazyVim `colorscheme`).
-- Preview any installed theme live with <leader>uC; themes only load when picked, so they don't slow startup.
-- Already bundled with LazyVim: tokyonight (tokyonight-night/-storm/-moon/-day), catppuccin (-mocha/-macchiato/-frappe/-latte).
return {
  -- Ayu: ayu-dark (matches Ghostty's `theme = ayu`), ayu-mirage, ayu-light.
  {
    "Shatur/neovim-ayu",
    lazy = true,
    opts = {
      -- Contrast fixes. The port draws selections/search/menus with a near-black grey (selection_inactive);
      -- use Ayu's real selection blue (same as Ayu in VS Code) and its bright accents instead.
      overrides = function()
        local c = require("ayu.colors")
        return {
          Visual = { bg = c.selection_bg },
          IncSearch = { fg = c.bg, bg = c.keyword }, -- match while typing /search (orange)
          CurSearch = { fg = c.bg, bg = c.accent, bold = true }, -- match under the cursor (gold)
          Pmenu = { fg = c.fg, bg = c.panel_bg },
          PmenuSel = { fg = c.fg, bg = c.selection_bg, bold = true, reverse = false },
          BlinkCmpMenu = { fg = c.fg, bg = c.panel_bg },
          BlinkCmpMenuSelection = { bg = c.selection_bg, bold = true },
          SnacksPickerListCursorLine = { bg = c.selection_bg },
          SnacksPickerMatch = { fg = c.accent, bold = true }, -- matched letters in file/grep pickers
          LspReferenceText = { bg = c.selection_inactive }, -- other uses of the word under the cursor
          LspReferenceRead = { bg = c.selection_inactive },
          LspReferenceWrite = { bg = c.selection_inactive, underline = true },
        }
      end,
    },
    config = function(_, opts)
      require("ayu").setup(opts)
    end,
  },
  -- Kanagawa: calm, Japanese-painting palette. Variants: kanagawa-wave, kanagawa-dragon, kanagawa-lotus.
  { "rebelot/kanagawa.nvim", lazy = true },
  -- Rosé Pine: soft, low-glare. Variants: rose-pine-main, rose-pine-moon, rose-pine-dawn.
  { "rose-pine/neovim", name = "rose-pine", lazy = true },
  -- Gruvbox Material: warm, retro, easy on the eyes for long sessions.
  { "sainnhe/gruvbox-material", lazy = true },

  {
    "LazyVim/LazyVim",
    opts = { colorscheme = "ayu-dark" },
  },
}
