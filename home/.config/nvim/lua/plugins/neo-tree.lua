return {
  "nvim-neo-tree/neo-tree.nvim",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-tree/nvim-web-devicons",
    "MunifTanjim/nui.nvim",
  },
  opts = {
    filesystem = {
      use_libuv_file_watcher = true,
      filtered_items = {
        visible = true,
        hide_gitignored = false,
        hide_hidden = false,
        hide_ignored = false,
      },
    },
  },
}
