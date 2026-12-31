-- LeetCode inside Neovim: browse, read, write, run and submit problems.
-- Start with `nvim leetcode.nvim` or `:Leet` from inside nvim.
return {
  {
    "kawre/leetcode.nvim",
    build = ":TSUpdate html",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
    },
    cmd = "Leet",
    -- load immediately when nvim is started as `nvim leetcode.nvim`
    lazy = "leetcode.nvim" ~= vim.fn.argv(0, -1),
    opts = {
      arg = "leetcode.nvim",
      lang = "python3",
      injector = {
        python3 = {
          -- LeetCode's common imports (typing, collections, heapq, ...) are injected by default.
          -- These stubs keep pyright from flagging ListNode / TreeNode as undefined.
          -- Only the code between the `@leet start` / `@leet end` markers is submitted.
          before = {
            "class ListNode:",
            "    def __init__(self, val=0, next=None):",
            "        self.val = val",
            "        self.next = next",
            "",
            "",
            "class TreeNode:",
            "    def __init__(self, val=0, left=None, right=None):",
            "        self.val = val",
            "        self.left = left",
            "        self.right = right",
          },
        },
      },
    },
    keys = {
      { "<leader>kk", "<cmd>Leet<cr>", desc = "LeetCode menu" },
      { "<leader>kl", "<cmd>Leet list<cr>", desc = "Problem list" },
      { "<leader>kd", "<cmd>Leet daily<cr>", desc = "Daily problem" },
      { "<leader>kR", "<cmd>Leet random<cr>", desc = "Random problem" },
      { "<leader>kr", "<cmd>Leet run<cr>", desc = "Run against testcases" },
      { "<leader>ks", "<cmd>Leet submit<cr>", desc = "Submit" },
      { "<leader>kc", "<cmd>Leet console<cr>", desc = "Toggle console" },
      { "<leader>ki", "<cmd>Leet info<cr>", desc = "Problem info" },
      { "<leader>kh", "<cmd>Leet hints<cr>", desc = "Hints" },
      { "<leader>kD", "<cmd>Leet desc<cr>", desc = "Toggle description" },
      { "<leader>kt", "<cmd>Leet tabs<cr>", desc = "Open problems (tabs)" },
      { "<leader>ky", "<cmd>Leet yank<cr>", desc = "Yank solution" },
      { "<leader>kz", "<cmd>Leet reset<cr>", desc = "Reset to template" },
      { "<leader>kL", "<cmd>Leet last_submit<cr>", desc = "Load last submission" },
    },
  },
  {
    "folke/which-key.nvim",
    opts = { spec = { { "<leader>k", group = "leetcode/run", icon = "" } } },
  },
}
