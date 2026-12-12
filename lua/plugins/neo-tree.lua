local ntree_pos = "float"

-- En float, la préview de neo-tree prend la largeur restante
-- (min(colonnes - largeur_arbre - 4, 120)).
-- On choisit donc une largeur d'arbre identique pour avoir deux fenêtres égales.
local function ntree_float_width()
  return math.max(10, math.min(120, math.floor((vim.o.columns - 4) / 2)))
end

return {
  {
    "echasnovski/mini.icons",
    opts = {},
    -- init = function()
    --   package.preload["nvim-web-devicons"] = function()
    --     require("mini.icons").mock_nvim_web_devicons()
    --     return package.loaded["nvim-web-devicons"]
    --   end
    -- end,
  },
  {
  "nvim-neo-tree/neo-tree.nvim",
  branch = "v3.x",
  enabled = true,
  dependencies = {
    "echasnovski/mini.icons",
    "nvim-lua/plenary.nvim",
    "nvim-tree/nvim-web-devicons",
    "MunifTanjim/nui.nvim",
  },
  keys = {
    {
      "<leader>e",
      "<cmd>Neotree toggle<CR>",
      mode = "n",
      desc = "Ouvrir/Fermer l'explorateur"
    },
  },
  config = function()
    -- Pour s'assurer que le fond de la fenêtre flottante de neo-tree 
    -- hérite bien du style de ton thème (et de sa transparence éventuelle)
    vim.api.nvim_set_hl(0, "NormalFloat", { link = "Normal" })
    vim.api.nvim_set_hl(0, "FloatBorder", { link = "Normal" })

    local auto_preview_pending = false

    require("neo-tree").setup({
      close_if_last_window = true,
      default_component_configs = {
      icon = {
      provider = function(icon, node, state)
        local has_mini, mini_icons = pcall(require, "mini.icons")
        if not has_mini then return end
      
        if node.type == "directory" then
          local icon_str, hl, is_default = mini_icons.get("directory", node.name)
          if not is_default then
            icon.text = icon_str
            icon.highlight = hl
          end
        elseif node.type == "file" then
            local has_devicons, devicons = pcall(require, "nvim-web-devicons")
            if has_devicons then
              -- Fait appel à nvim-web-devicons en utilisant le nom ET l'extension du fichier
              local icon_str, hl = devicons.get_icon(node.name, node.ext, { default = true })
              if icon_str then
                icon.text = icon_str
                icon.highlight = hl
              end
            end
        end
      end
      },
    },

	window = {
        position = ntree_pos, -- right, left, 
        width = function()
          return (ntree_pos == "float") and ntree_float_width() or 40
        end,
        popup = {
          border = "rounded",
          -- C'est cette ligne qui centre la fenêtre :
          position = "50%",
          -- Arbre et préview ont la même largeur (plafonnée à 120 colonnes).
          size = function()
            return {
              width = ntree_float_width(),
              height = "90%",
            }
          end,
        },
        mappings = {
          -- Tes raccourcis...
        }
      },
      event_handlers = {
        {
          -- Marque l'ouverture d'une neo-tree flottante : la préview sera
          -- ouverte dès que l'arbre aura fini de s'afficher (after_render).
          event = "neo_tree_window_after_open",
          handler = function(args)
            -- if args.position == "float" then
            --   auto_preview_pending = true
            -- end
          end,
        },
        {
          event = "after_render",
          handler = function(state)
            if not auto_preview_pending or state.current_position ~= "float" then
              return
            end
            auto_preview_pending = false
            -- On ne réactive pas si la préview est déjà ouverte
            -- (sinon un simple focus sur neo-tree la refermerait).
            if require("neo-tree.sources.common.preview").is_active() then
              return
            end
            -- `toggle_preview` lit sa config dans `state.config`
            -- (normalement fourni par le mapping `P`).
            local prev_config = state.config
            state.config = { use_float = true, use_snacks_image = true, use_image_nvim = true }
            require("neo-tree.sources.common.commands").toggle_preview(state)
            state.config = prev_config
          end,
        },
      },
      filesystem = {
        use_libuv_file_watcher = true,
        filtered_items = {
          visible = false,
          hide_dotfiles = false,
          hide_gitignored = false,
        },
      },
    })
  end,
  }
}
