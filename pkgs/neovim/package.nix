# Neovim with my configuration and all the plugins it needs built in.
{
  lib,
  neovim,
  vimPlugins,
  vimUtils,
}:

let
  plugins = [
    vimPlugins.vim-nix
    vimPlugins.which-key-nvim
    vimPlugins.tender-vim
    vimPlugins.nvim-lspconfig
    vimPlugins.neogit
    vimPlugins.plenary-nvim
    vimPlugins.indent-blankline-nvim
    vimPlugins.nvim-tree-lua
    vimPlugins.vim-fugitive
    vimPlugins.vim-suda
    vimPlugins.telescope-nvim
    vimPlugins.nvim-comment
    vimPlugins.nvim-treesitter.withAllGrammars
    vimPlugins.undotree
    vimPlugins.nvim-cmp
    vimPlugins.cmp-buffer
    vimPlugins.luasnip
    vimPlugins.cmp-nvim-lsp
    vimPlugins.lspkind-nvim
    vimPlugins.cmp_luasnip
    vimPlugins.fidget-nvim
    vimPlugins.diffview-nvim
    vimPlugins.lualine-nvim
    vimPlugins.nvim-treesitter-context
    vimPlugins.neoscroll-nvim
    vimPlugins.render-markdown-nvim
    vimPlugins.vim-table-mode
    vimPlugins.nvim-ufo
    vimPlugins.promise-async
    # Postman alternative
    # vimPlugins.rest-nvim
    # Better tabs
    vimPlugins.tabby-nvim
    vimPlugins.nvim-web-devicons
    # Themes
    vimPlugins.kanagawa-nvim
    vimPlugins.tokyonight-nvim
    vimPlugins.catppuccin-nvim
  ];

  # The Lua configuration next to this file (what would otherwise live in
  # ~/.config/nvim), packaged as a plugin.
  config = vimUtils.buildVimPlugin {
    name = "jan_config";
    src = lib.fileset.toSource {
      root = ./.;
      fileset = lib.fileset.unions [
        ./after
        ./lua
      ];
    };
    dependencies = plugins;
  };
in
neovim.override {
  configure = {
    customRC = ''
      lua require("init").run()
    '';
    packages.plugins.start = plugins ++ [ config ];
  };
}
