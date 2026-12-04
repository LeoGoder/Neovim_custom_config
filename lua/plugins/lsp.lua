enable = false

return {
  "neovim/nvim-lspconfig", -- Le plugin principal pour configurer le LSP
  enabled = enable,
  dependencies = {
    "williamboman/mason.nvim",           -- Le gestionnaire/installateur de serveurs LSP
    "williamboman/mason-lspconfig.nvim", -- Fait le lien entre Mason et lspconfig
    -- "hrsh7th/cmp-nvim-lsp",              -- Permet à nvim-cmp de lire les suggestions du LSP
  },
  config = function()
    -- 1. Initialiser Mason (l'interface visuelle)
    require("mason").setup()

    -- 2. Configurer mason-lspconfig
    -- Dans les nouvelles versions, il se charge de démarrer les serveurs tout seul !
    require("mason-lspconfig").setup({
      ensure_installed = { "lua_ls" , "pyright", "clangd"},
    })

    -- 3. NOUVELLE MÉTHODE : On injecte les capacités d'autocomplétion 
    -- par défaut pour ABSOLUMENT TOUS les serveurs LSP (présents et futurs)
    local lspconfig_defaults = require("lspconfig").util.default_config
    lspconfig_defaults.capabilities = vim.tbl_deep_extend(
      "force",
      lspconfig_defaults.capabilities,
      -- require("cmp_nvim_lsp").default_capabilities()
      require('blink.cmp').get_lsp_capabilities()
    )
    vim.diagnostic.config({
      -- Affiche le texte d'erreur directement à la fin de la ligne (Virtual Text)
      virtual_text = {
        prefix = '●', -- Le petit symbole avant le texte (tu peux mettre '■' ou 'x' si tu préfères)
        source = "if_many", -- Affiche la source (ex: rust_analyzer) s'il y a plusieurs LSP
      },
      
      -- Affiche les icônes dans la marge tout à gauche
      signs = true,
      
      -- Souligne le bout de code qui pose problème
      underline = true,
      
      -- Ne met pas à jour les erreurs pendant que tu tapes (attends que tu sortes du mode insertion)
      -- C'est beaucoup plus agréable pour ne pas voir l'écran clignoter en rouge à chaque lettre !
      update_in_insert = false,
      -- Trie les problèmes pour toujours afficher les erreurs fatales en premier
      severity_sort = true,
    })

    -- Ajout des icônes classiques de LazyVim pour la marge de gauche
    local signs = { Error = " ", Warn = " ", Hint = " ", Info = " " }
	vim.diagnostic.config({
	  signs = {
	    text = {
	      [vim.diagnostic.severity.ERROR] = signs.Error,
	      [vim.diagnostic.severity.WARN]  = signs.Warn,
	      [vim.diagnostic.severity.HINT]  = signs.Hint,
	      [vim.diagnostic.severity.INFO]  = signs.Info,
	    },
	    -- Si tu as besoin de définir les couleurs (highlight) comme le faisait numhl/texthl, 
	    -- Neovim le fait maintenant automatiquement en liant ces sévérités aux groupes 'DiagnosticSignError', etc.
	  },
	})

    -- ==========================================================
    -- Bordures arrondies pour les fenêtres flottantes (hover, signature)
    -- ==========================================================
    local orig_hover = vim.lsp.handlers["textDocument/hover"]
    vim.lsp.handlers["textDocument/hover"] = function(err, result, ctx, config)
      config = vim.tbl_extend("force", config or {}, { border = "rounded" })
      return orig_hover(err, result, ctx, config)
    end

    local orig_sig = vim.lsp.handlers["textDocument/signatureHelp"]
    vim.lsp.handlers["textDocument/signatureHelp"] = function(err, result, ctx, config)
      config = vim.tbl_extend("force", config or {}, { border = "rounded" })
      return orig_sig(err, result, ctx, config)
    end

    -- 4. Quelques raccourcis clavier très utiles pour le LSP
    vim.keymap.set('n', 'gd', vim.lsp.buf.definition, { desc = "Aller à la définition" })
    vim.keymap.set('n', 'K', function() vim.lsp.buf.hover({ border = "rounded" }) end, { desc = "Afficher la documentation" })
    vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action, { desc = "Actions de code" })
    vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, { desc = "Renommer" })
  end,
}
