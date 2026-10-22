return {
	{
		"sindrets/diffview.nvim",
		dependencies = { "nvim-lua/plenary.nvim" },
		cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory" },
		config = function()
			require("diffview").setup({
				-- İsteğe bağlı: Diff panellerinin yan yana değil alt alta olmasını istersen
				-- view = { merge_tool = { layout = "diff3_mixed" } }
			})
		end,
	},
}
