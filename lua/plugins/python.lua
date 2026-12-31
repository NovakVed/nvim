-- Python tooling on top of LazyVim's `lang.python`, `dap.core` and `test.core` extras
-- (enabled in lazyvim.json). basedpyright = types/completion/inlay hints, Ruff = lint + format.

-- Python interpreter for the current project: its .venv if there is one, else python3.
local function python()
  for _, dir in ipairs({ LazyVim.root(), vim.fn.getcwd() }) do
    local venv_python = dir .. "/.venv/bin/python"
    if vim.uv.fs_stat(venv_python) then
      return venv_python
    end
  end
  return "python3"
end

-- IPython REPL with the project's packages (uv fetches IPython on demand, nothing to install).
local function ipython(args)
  if vim.fn.executable("uv") == 0 then
    return vim.list_extend({ python(), "-i" }, args or {})
  end
  -- inside a uv project, `uv run` uses the project's .venv automatically
  local cmd = { "uv", "run", "--with", "ipython", "ipython", "--no-confirm-exit" }
  return vim.list_extend(cmd, args or {})
end

local last_run ---@type snacks.win?

return {
  {
    "mason-org/mason.nvim",
    opts = { ensure_installed = { "debugpy" } },
  },
  {
    -- basedpyright re-analyzes on every keystroke and reports each run as LSP progress,
    -- which noice flashes as "✔ basedpyright" in the corner. Hide just those messages.
    "folke/noice.nvim",
    opts = function(_, opts)
      opts.routes = opts.routes or {}
      table.insert(opts.routes, {
        filter = {
          event = "lsp",
          kind = "progress",
          cond = function(message)
            return vim.tbl_get(message.opts, "progress", "client") == "basedpyright"
          end,
        },
        opts = { skip = true },
      })
    end,
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        basedpyright = {
          settings = {
            basedpyright = {
              analysis = {
                -- same strictness as plain pyright; "recommended"/"strict" are much noisier
                typeCheckingMode = "standard",
              },
            },
          },
        },
        ruff = {
          init_options = {
            settings = {
              -- a project's own ruff.toml / pyproject.toml still wins
              configurationPreference = "filesystemFirst",
              -- LeetCode templates use `List[int]` / `from typing import List`; don't nag about it
              lint = { ignore = { "UP006", "UP035" } },
            },
          },
        },
      },
    },
  },
  {
    "folke/snacks.nvim",
    -- stylua: ignore
    keys = {
      { "<localleader>r", function()
        vim.cmd("write")
        if last_run and last_run:valid() then last_run:close() end
        last_run = Snacks.terminal.open({ python(), vim.fn.expand("%:p") }, {
          cwd = LazyVim.root(),
          interactive = false,
          win = { position = "bottom", height = 0.3 },
        })
      end, desc = "Run file", ft = "python" },
      { "<localleader>i", function()
        Snacks.terminal.toggle(ipython(), { cwd = LazyVim.root(), win = { position = "right", width = 0.4 } })
      end, desc = "IPython REPL (toggle)", ft = "python" },
      { "<localleader>I", function()
        vim.cmd("write")
        Snacks.terminal.open(ipython({ "-i", vim.fn.expand("%:p") }), { cwd = LazyVim.root(), win = { position = "right", width = 0.4 } })
      end, desc = "Run file, then IPython", ft = "python" },
    },
  },
}
