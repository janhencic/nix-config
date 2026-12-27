local jan_telescope = require('telescope')
local telescope_builtin = require('telescope.builtin')

local M = {}

-- TODO: confirm if this is correct
local function vim_runtime_path()
  local path = vim.split(package.path, ';')
  table.insert(path, 'lua/?.lua')
  table.insert(path, 'lua/?/init.lua')
  return path
end

-- TODO: confirm if this is correct
local function vim_library_path()
  vim.api.nvim_get_runtime_file('', true)
end

M.setup_lua = {
  settings = {
    Lua = {
      runtime = {
        version = 'LuaJIT',
        path = vim_runtime_path(),
      },
      diagnostics = { globals = { 'vim' } },
      workspace = {
        library = vim_library_path(),
        maxPreload = 2000,
        preloadFileSize = 50000,
      },
      telemetry = {
        enable = false,
      },
    },
  },
}

M.setup_rust = {
  flags = {
    -- This is the default in Nvim 0.7+
    debounce_text_changes = 150,
  },
  settings = {
    ['rust-analyzer'] = {},
  },
}

-- Make sure to install tsserver from the nix unstable channel.
-- It is currently broken on nixos-22.11.
-- See https://github.com/NixOS/nixpkgs/issues/210051 for more details
M.setup_ts = {}

M.bashls = {}

M.pyright = {}

-- nixd looks up options and packages by evaluating Nix expressions. By default it evaluates plain nixpkgs, which knows
-- neither the Home Manager options nor what the overlay of this configuration adds. These expressions point it at the
-- configuration instead, whichever file is being edited: the system named after this host and the home named after
-- this user, the same ones `nixos-rebuild` and `home-manager` pick when given only the flake.
--
-- They expect the repository at ~/nix-config. An expression that cannot be evaluated is ignored, and nixd goes on with
-- what it knows by default.
local function nixd_settings()
  local flake = string.format('(builtins.getFlake "%s")', vim.fs.joinpath(vim.uv.os_homedir(), 'nix-config'))
  local system = string.format('%s.nixosConfigurations."%s"', flake, vim.uv.os_gethostname())
  local home = string.format('%s.homeConfigurations."%s"', flake, vim.uv.os_get_passwd().username)
  return {
    -- All configurations share one package set. It is taken from the home one, which exists on every machine.
    nixpkgs = { expr = home .. '.pkgs' },
    options = {
      nixos = { expr = system .. '.options' },
      ['home-manager'] = { expr = home .. '.options' },
    },
  }
end

-- Neovim appends whatever a server writes to stderr to its LSP log, and nixd writes a lot: by default a line for every
-- message, and with `--log=error` still one for every lookup that finds nothing. This file takes it instead. It is
-- emptied whenever a server starts, so it holds the current session and no more.
local nixd_log = vim.fs.joinpath(vim.fn.stdpath('log'), 'nixd.log')

M.nixd = {
  cmd = { 'sh', '-c', 'exec nixd --log=error 2>"$1"', 'nixd', nixd_log },
  -- Neovim starts one server per project. What nixd knows comes from the settings, not from the project, and a jump to
  -- a definition lands in another source tree, so one server takes every Nix file.
  reuse_client = function(client, config)
    return client.name == config.name and not client:is_stopped()
  end,
  settings = { nixd = nixd_settings() },
}

M.gopls = {}

M.sqls = {}

M.ruby_lsp = {}

M.omnisharp = {
  cmd = { 'OmniSharp' },
}

M.fish_lsp = {}

-- I'm going to use ccls instead
-- M.clangd = {}

M.intelephense = {}

M.ccls = {
  filetypes = { 'c', 'h', 'objc', 'objcpp', 'cuda', 'cpp' },
  compilationDatabaseDirectory = 'build',
}

M.terraform_lsp = {}

M.terraform_ls = {}

local function is_in_list(value, list)
  for _, v in ipairs(list) do
    if v == value then
      return true
    end
  end

  return false
end

local cursor_hold_exclude_list = { 'sql', 'terraform' }

-- nixd lights up the uses of a variable, but not a name inside an attribute path, such as the parts of an option. This
-- marks such a name by what nixd knows about it: highlighted when it can jump to where the name is defined, underlined
-- when it only has something to show on hover, as for the attribute set that options sit in. A name it knows nothing
-- about is left alone.
local known_name = vim.api.nvim_create_namespace('jan_lsp_known_name')

local function mark_known_name()
  local client = vim.lsp.get_clients({ bufnr = 0, name = 'nixd' })[1]
  if not client then
    return
  end

  -- The name under the cursor, from column `first` to column `last`.
  local buf = vim.api.nvim_get_current_buf()
  local cursor = vim.api.nvim_win_get_cursor(0)
  local line = vim.api.nvim_get_current_line()
  local name_character = "[%w_'-]"
  local first, last = cursor[2] + 1, cursor[2] + 1
  if not line:sub(first, first):match(name_character) then
    return
  end
  while line:sub(first - 1, first - 1):match(name_character) do
    first = first - 1
  end
  while line:sub(last + 1, last + 1):match(name_character) do
    last = last + 1
  end

  local function mark(highlight)
    -- The answer can arrive after the cursor has moved on.
    if vim.api.nvim_get_current_buf() == buf and vim.deep_equal(vim.api.nvim_win_get_cursor(0), cursor) then
      vim.api.nvim_buf_clear_namespace(buf, known_name, 0, -1)
      vim.api.nvim_buf_set_extmark(buf, known_name, cursor[1] - 1, first - 1, {
        end_col = last,
        hl_group = highlight,
        strict = false,
      })
    end
  end

  local position = vim.lsp.util.make_position_params(0, client.offset_encoding)
  client:request('textDocument/definition', position, function(_, locations)
    if type(locations) == 'table' and next(locations) then
      return mark('LspReferenceText')
    end
    client:request('textDocument/hover', position, function(_, hover)
      local text = type(hover) == 'table' and type(hover.contents) == 'table' and hover.contents.value
      if text and text:match('%S') then
        mark('Underlined')
      end
    end, buf)
  end, buf)
end

-- Triggers `vim.lsp.buf.document_highlight` when the cursor is held stationary at a single location.
-- This function is active for all files with an LSP server attached, assuming the feature is supported.
-- Files with LSP servers that do not support document highlighting are explicitly excluded.
local function cursor_hold_callback()
  if not is_in_list(vim.o.filetype, cursor_hold_exclude_list) then
    vim.lsp.buf.document_highlight()
    mark_known_name()
  end
end

-- Activates `vim.lsp.buf.clear_references` whenever the cursor is moved.
local function cursor_moved_callback()
  if not is_in_list(vim.o.filetype, cursor_hold_exclude_list) then
    vim.lsp.buf.clear_references()
    vim.api.nvim_buf_clear_namespace(0, known_name, 0, -1)
  end
end

function M.create_lsp_cursorhold_autocmd()
  local lsp_document_highlight = vim.api.nvim_create_augroup('lsp_document_highlight', { clear = true })
  vim.api.nvim_create_autocmd(
    { 'CursorHold' },
    { pattern = '*', callback = cursor_hold_callback, group = lsp_document_highlight }
  )
  vim.api.nvim_create_autocmd(
    { 'CursorMoved' },
    { pattern = '*', callback = cursor_moved_callback, group = lsp_document_highlight }
  )
end

M.keybinds = {
  { '<leader>l', group = 'lsp' },
  {
    '<leader>lD',
    function()
      vim.lsp.buf.declaration()
    end,
    desc = 'Jump to the declaration of the symbol under the cursor',
  },
  {
    '<leader>lR',
    function()
      vim.lsp.buf.rename()
    end,
    desc = 'Rename all references to the symbol under the cursor',
  },
  {
    '<leader>la',
    function()
      vim.lsp.buf.code_action()
    end,
    desc = 'Run LSP code action',
  },
  {
    '<leader>ld',
    telescope_builtin.lsp_definitions,
    desc = 'Show LSP variable definitions with telescope',
  },
  {
    '<leader>lr',
    telescope_builtin.lsp_references,
    desc = 'Show LSP variable references with telescope',
  },
  {
    '<leader>lv',
    function()
      vim.lsp.buf.hover()
    end,
    desc = 'Display hover information about the symbol under the cursor',
  },
  {
    '<leader>li',
    function()
      telescope_builtin.lsp_implementations()
    end,
    desc = 'Show LSP implementations',
  },
}

return M
