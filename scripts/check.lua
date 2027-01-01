-- Installs any missing, half-installed or outdated syntax parsers and language tools, then checks that the setup
-- really works.
-- install.sh runs it at the end. Run it yourself any time:
--   nvim --headless -c "luafile ~/.config/nvim/scripts/check.lua"

local INSTALL_TIMEOUT = 10 * 60 * 1000
local INSTALL_ATTEMPTS = 3
local ATTACH_TIMEOUT = 30 * 1000
local QUERIES = { "highlights", "injections", "folds", "indents", "locals" }

local failed = false

local function report(ok, text)
  failed = failed or not ok
  io.stdout:write(("    %s %s\n"):format(ok and "✓" or "✗", text))
end

-- Waits for `missing()` to return an empty list. Returns whatever is still missing.
local function wait_for(missing, timeout)
  vim.wait(timeout, function()
    return #missing() == 0
  end, 250)
  return missing()
end

-- Downloads can fail or be cut off, so every install gets a few attempts.
local function install_with_retries(missing, install)
  for _ = 1, INSTALL_ATTEMPTS do
    local names = missing()
    if #names == 0 then
      break
    end
    pcall(install, names)
  end
  return missing()
end

local function report_list(label, total, missing)
  if #missing == 0 then
    report(true, ("%s: %d installed"):format(label, total))
  else
    report(false, ("%s: missing %s"):format(label, table.concat(missing, ", ")))
  end
end

local function check_programs()
  local programs = { "git", "rg", "fd", "fzf", "lazygit", "tree-sitter", "uv", "python3", "cc" }
  local missing = vim.tbl_filter(function(name)
    return vim.fn.executable(name) == 0
  end, programs)
  report_list("Programs", #programs, missing)
end

local function check_plugins()
  local plugins = require("lazy").plugins()
  local lock = vim.json.decode(table.concat(vim.fn.readfile(vim.fn.stdpath("config") .. "/lazy-lock.json"), "\n"))
  local missing, other_version = {}, {}
  for _, plugin in ipairs(plugins) do
    if not plugin._.installed then
      table.insert(missing, plugin.name)
    elseif lock[plugin.name] then
      local head = vim.system({ "git", "-C", plugin.dir, "rev-parse", "HEAD" }, { text = true }):wait()
      if vim.trim(head.stdout) ~= lock[plugin.name].commit then
        table.insert(other_version, plugin.name)
      end
    end
  end
  report_list("Plugins", #plugins, missing)
  if #other_version == 0 then
    report(true, "Plugin versions: match lazy-lock.json")
  else
    report(false, "Plugin versions: different from lazy-lock.json for " .. table.concat(other_version, ", "))
  end
end

local function check_parsers()
  local treesitter = require("nvim-treesitter")
  local wanted = LazyVim.dedup(LazyVim.opts("nvim-treesitter").ensure_installed)
  local function missing()
    local installed = treesitter.get_installed("parsers")
    return vim.tbl_filter(function(lang)
      return not vim.list_contains(installed, lang)
    end, wanted)
  end
  local still_missing = install_with_retries(missing, function(langs)
    treesitter.install(langs):wait(INSTALL_TIMEOUT)
  end)
  report_list("Syntax parsers", #wanted, still_missing)

  -- Every version of nvim-treesitter needs its own parser versions. With older ones, opening a file shows errors.
  for _ = 1, INSTALL_ATTEMPTS do
    local ok, updated = pcall(function()
      return treesitter.update():wait(INSTALL_TIMEOUT)
    end)
    if ok and updated then
      break
    end
  end
  local installed = treesitter.get_installed("parsers")
  local broken = vim.tbl_filter(function(lang)
    return not vim.iter(QUERIES):all(function(query)
      return (pcall(vim.treesitter.query.get, lang, query))
    end)
  end, installed)
  if #broken == 0 then
    report(true, ("Syntax highlighting: works for %d languages"):format(#installed))
  else
    report(false, "Syntax highlighting: broken for " .. table.concat(broken, ", "))
  end
end

local function wanted_mason_tools()
  local tools = vim.list_extend({}, LazyVim.opts("mason.nvim").ensure_installed)
  local packages = require("mason-lspconfig").get_mappings().lspconfig_to_package
  for _, server in ipairs(require("mason-lspconfig.settings").current.ensure_installed) do
    table.insert(tools, packages[server] or server)
  end
  return LazyVim.dedup(tools)
end

local function check_mason_tools()
  local registry = require("mason-registry")
  registry.refresh()
  local wanted = wanted_mason_tools()

  -- Mason writes the receipt last, so a tool without one was cut off halfway.
  local function missing()
    return vim.tbl_filter(function(name)
      return not registry.get_package(name):get_receipt():is_present()
    end, wanted)
  end
  local still_missing = install_with_retries(missing, function(names)
    for _, name in ipairs(names) do
      local package = registry.get_package(name)
      if not package:is_installing() then
        package:install({ force = true })
      end
    end
    vim.wait(INSTALL_TIMEOUT, function()
      return vim.iter(names):all(function(name)
        return not registry.get_package(name):is_installing()
      end)
    end, 250)
  end)
  report_list("Language tools", #wanted, still_missing)
end

local function check_python()
  local dir = vim.fn.tempname()
  vim.fn.mkdir(dir, "p")
  local file = dir .. "/check.py"
  vim.fn.writefile({ "import os", "count: int = 'text'" }, file)
  vim.cmd.edit(file)
  local function missing()
    local found = {}
    for _, diagnostic in ipairs(vim.diagnostic.get(0)) do
      found[(diagnostic.source or ""):lower()] = true
    end
    return vim.tbl_filter(function(source)
      return not found[source]
    end, { "basedpyright", "ruff" })
  end
  report_list("Python error checking", 2, wait_for(missing, ATTACH_TIMEOUT))
  vim.cmd("bwipeout!")
  vim.fn.delete(dir, "rf")
end

local function check_switching()
  vim.cmd.enew()
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "ready = True" })
  vim.api.nvim_feedkeys(vim.keycode("<C-a>"), "mx", false)
  local line = vim.api.nvim_get_current_line()
  report(line == "ready = False", "Ctrl-a switches True to False")
  vim.cmd("bwipeout!")
end

local ok, err = pcall(function()
  check_programs()
  check_plugins()
  require("lazy").load({ plugins = { "mason.nvim", "nvim-lspconfig", "nvim-treesitter" } })
  check_parsers()
  check_mason_tools()
  check_python()
  check_switching()
end)
if not ok then
  report(false, "The check itself stopped: " .. tostring(err))
end

vim.cmd(failed and "cquit 1" or "qall!")
