return {
    'nvim-telescope/telescope.nvim',
    cmd = "Telescope",
    version = '*',
    dependencies = {
        'nvim-lua/plenary.nvim',
        { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
    },
    keys = {
        { '<leader>f', '<cmd>Telescope find_files<cr>', desc = 'Chercher des fichiers' },
        { '<leader>g', '<cmd>Telescope live_grep<cr>', desc = 'Chercher du texte (grep)' },
    },
    config = function()
        require('telescope').setup({})
        require('telescope').load_extension('fzf')
    end,
}
