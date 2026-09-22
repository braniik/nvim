return {
	"3rd/image.nvim",
	ft = { "markdown" },
	keys = {
		{
			"<leader>p",
			function()
				local img = require("image")
				if img.is_enabled() then
					img.disable()
				else
					img.enable()
				end
			end,
			ft = "markdown",
			desc = "Toggle inline images",
		},
	},
	opts = {
		backend = "kitty",
		processor = "magick_cli",
		integrations = {
			markdown = {
				enabled = true,
				clear_in_insert_mode = true,
				download_remote_images = false,
				only_render_image_at_cursor = false,
				filetypes = { "markdown" },
			},
			neorg = { enabled = false },
			typst = { enabled = false },
			html = { enabled = false },
			css = { enabled = false },
		},
		max_height_window_percentage = 50,
	},
}
