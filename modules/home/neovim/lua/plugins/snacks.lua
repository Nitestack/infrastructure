local is_wsl = os.getenv("WSL_DISTRO_NAME") ~= nil

-- stylua: ignore
local logo = [[
███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗
████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║
██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║
██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║
██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║
╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝
- Nitestack -
]]

---@type LazyPluginSpec
return {
  "folke/snacks.nvim",
  keys = {
    { "<leader>e", false },
    { "<leader>E", false },
  },
  ---@module "snacks"
  ---@type snacks.Config
  opts = {
    dashboard = {
      preset = {
        header = logo,
      },
    },
    image = {
      enabled = not is_wsl,
      math = {
        typst = {
          tpl = [[
            #set page(width: auto, height: auto, margin: (x: 2pt, y: 2pt))
            #show math.equation.where(block: false): set text(top-edge: "bounds", bottom-edge: "bounds")
            #set text(lang: "de", region: "DE", fill: rgb("${color}"))
            ${header}
            ${content}]],
        },
      },
    },
    indent = {
      indent = {
        char = "▏",
      },
      scope = {
        char = "▏",
      },
    },
    picker = {
      win = {
        input = {
          keys = {
            ["<Esc>"] = { "close", mode = { "n", "i" } },
          },
        },
      },
    },
    scroll = {
      animate = {
        duration = { step = 5, total = 200 },
        fps = not is_wsl and 200 or nil,
      },
    },
    terminal = {
      shell = "nu",
      win = {
        style = "float",
      },
    },
  },
}
