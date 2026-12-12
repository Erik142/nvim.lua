return {
  -- Theme inspired by Atom; not the active colorscheme, so it loads on `:colorscheme gruvbox-baby`.
  'luisiacc/gruvbox-baby',
  lazy = true,
  init = function()
    vim.g.gruvbox_baby_use_original_palette = true
  end,
}
