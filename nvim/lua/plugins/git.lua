-- Git diffs/history and line blame. Leader is Space in init.lua.
return {
  {
    "sindrets/diffview.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    cmd = {
      "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory",
      "DiffviewToggleFiles", "DiffviewFocusFiles", "DiffviewRefresh",
    },
    opts = {},
    keys = {
      { "<leader>gd", "<cmd>DiffviewOpen<CR>", desc = "Git: working changes" },
      { "<leader>gq", "<cmd>DiffviewClose<CR>", desc = "Git: close diff/history" },
      { "<leader>gh", "<cmd>DiffviewFileHistory %<CR>", desc = "Git: current file history" },
      { "<leader>gH", "<cmd>DiffviewFileHistory<CR>", desc = "Git: repository history" },
    },
  },
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      current_line_blame = true,
      current_line_blame_opts = { delay = 500, virt_text_pos = "eol" },
      current_line_blame_formatter = " <abbrev_sha> <author>, <author_time:%Y-%m-%d> - <summary>",
      current_line_blame_formatter_nc = " Uncommitted changes",
      on_attach = function(bufnr)
        local gs = require("gitsigns")
        local function map(lhs, rhs, description)
          vim.keymap.set("n", lhs, rhs, { buffer = bufnr, desc = description })
        end

        map("]c", function()
          if vim.wo.diff then
            vim.cmd.normal({ "]c", bang = true })
          else
            gs.nav_hunk("next")
          end
        end, "Git: next change")
        map("[c", function()
          if vim.wo.diff then
            vim.cmd.normal({ "[c", bang = true })
          else
            gs.nav_hunk("prev")
          end
        end, "Git: previous change")
        map("<leader>gp", gs.preview_hunk, "Git: preview change")
        map("<leader>gb", function()
          gs.blame_line({ full = true })
        end, "Git: current line blame details")
        -- In the blame panel: S opens the selected commit in a new tab.
        map("<leader>gB", gs.blame, "Git: file blame (S opens commit)")
        map("<leader>gt", gs.toggle_current_line_blame, "Git: toggle inline blame")
      end,
    },
  },
}
