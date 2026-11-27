vim.api.nvim_create_autocmd({ 'FileType' }, {
  callback = function(event)
    local ok, nvim_treesitter = pcall(require, 'nvim-treesitter')
    if not ok then return end

    local ft = vim.bo[event.buf].ft
    local lang = vim.treesitter.language.get_lang(ft)
    local parsers = require('nvim-treesitter.parsers')
    if not lang or not parsers[lang] or not nvim_treesitter.install then return end

    nvim_treesitter.install({ lang }):await(function(err)
      if err then
        vim.notify('Treesitter install error for ft: ' .. ft .. ' err: ' .. err)
        return
      end

      pcall(vim.treesitter.start, event.buf)
      vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
    end)
  end,
})

return {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    -- Pinned because newer `main` commits require Neovim 0.13 (this config runs 0.12).
    commit = "7caec274fd19c12b55902a5b795100d21531391f",
}
