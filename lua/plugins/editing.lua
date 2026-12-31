-- Small editing helpers: switching values with <C-a> / <C-x>, and surrounding text with quotes or brackets.
return {
  {
    -- Enabled by the `editor.dial` extra in lazyvim.json, which already knows numbers, true/false,
    -- and/or, &&/||, weekdays, months and [ ]/[x]. These are the extra pairs.
    "monaqa/dial.nvim",
    opts = function(_, opts)
      local augend = require("dial.augend")
      local function pair(a, b, word)
        return augend.constant.new({ elements = { a, b }, word = word ~= false, cyclic = true })
      end
      vim.list_extend(opts.groups.default, {
        augend.date.alias["%Y-%m-%d"], -- 2026-12-31
        pair("yes", "no"),
        pair("Yes", "No"),
        pair("on", "off"),
        pair("On", "Off"),
        pair("==", "!=", false),
      })
    end,
  },
  {
    -- Same keys as IdeaVim's surround: ysiw" adds quotes, cs"' changes them, ds" removes them.
    -- In visual mode, S" surrounds the selection.
    "kylechui/nvim-surround",
    version = "^4.0.0",
    event = "VeryLazy",
    opts = {},
  },
  {
    -- Visual S belongs to surround (as in IdeaVim). Flash keeps S in normal mode.
    "folke/flash.nvim",
    keys = { { "S", mode = "x", false } },
  },
}
