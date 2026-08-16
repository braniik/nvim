--   :CompileCommands          auto-detect (cmake > meson > bear > compile_flags.txt)
--   :CompileCommands cmake    cmake -B build -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
--   :CompileCommands meson    meson setup build
--   :CompileCommands bear     bear -- make -B
--   :CompileCommands flags    write a plain compile_flags.txt
--   :CompileFlags             same as `flags`

local M = {}

local ROOT_MARKERS = {
	"compile_commands.json",
	"compile_flags.txt",
	".clangd",
	"CMakeLists.txt",
	"meson.build",
	"Makefile",
	"makefile",
	"GNUmakefile",
	".git",
}

function M.root()
	return vim.fs.root(0, ROOT_MARKERS) or vim.uv.cwd()
end

local function exists(path)
	return vim.uv.fs_stat(path) ~= nil
end

function M.restart_lsp(...)
	local names = { ... }
	local stopped = false
	for _, name in ipairs(names) do
		for _, client in ipairs(vim.lsp.get_clients({ name = name })) do
			client:stop()
			stopped = true
		end
	end
	if stopped then
		vim.defer_fn(function()
			vim.cmd("silent! edit")
		end, 500)
	end
end

local function link_db(root, builddir)
	local src = vim.fs.joinpath(root, builddir, "compile_commands.json")
	local dst = vim.fs.joinpath(root, "compile_commands.json")
	if not exists(src) or exists(dst) then
		return
	end
	vim.uv.fs_symlink(src, dst)
end

local function run(cmd, root, after)
	if vim.fn.executable(cmd[1]) ~= 1 then
		vim.notify(cmd[1] .. " is not on $PATH", vim.log.levels.ERROR)
		return
	end
	vim.notify(table.concat(cmd, " "))
	vim.system(
		cmd,
		{ cwd = root, text = true },
		vim.schedule_wrap(function(out)
			if out.code ~= 0 then
				vim.notify((out.stderr ~= "" and out.stderr or out.stdout) or "failed", vim.log.levels.ERROR)
				return
			end
			if after then
				after()
			end
			if exists(vim.fs.joinpath(root, "compile_commands.json")) then
				vim.notify("compile_commands.json ready, restarting clangd")
				M.restart_lsp("clangd", "asm_lsp")
			else
				vim.notify("command succeeded but no compile_commands.json appeared", vim.log.levels.WARN)
			end
		end)
	)
end

local function is_cpp(root)
	local found = vim.fs.find(function(name)
		return name:match("%.[ch]pp$") or name:match("%.cc$") or name:match("%.cxx$")
	end, { path = root, type = "file", limit = 1 })
	return #found > 0
end

--- Fallback for projects with no build system
function M.flags()
	local root = M.root()
	local path = vim.fs.joinpath(root, "compile_flags.txt")
	if exists(path) then
		vim.notify(path .. " already exists", vim.log.levels.WARN)
		return
	end

	local flags = {
		is_cpp(root) and "-std=c++23" or "-std=c17",
		"-Wall",
		"-Wextra",
		"-I.",
	}
	for _, dir in ipairs({ "include", "inc", "src", "lib" }) do
		if exists(vim.fs.joinpath(root, dir)) then
			table.insert(flags, "-I" .. dir)
		end
	end

	local fd = assert(io.open(path, "w"))
	fd:write(table.concat(flags, "\n") .. "\n")
	fd:close()

	vim.notify("wrote " .. path)
	M.restart_lsp("clangd", "asm_lsp")
end

local strategies = {
	cmake = function(root)
		run({ "cmake", "-S", ".", "-B", "build", "-DCMAKE_EXPORT_COMPILE_COMMANDS=ON" }, root, function()
			link_db(root, "build")
		end)
	end,
	meson = function(root)
		local sub = exists(vim.fs.joinpath(root, "build")) and "--reconfigure" or nil
		local cmd = { "meson", "setup", "build" }
		if sub then
			table.insert(cmd, sub)
		end
		run(cmd, root, function()
			link_db(root, "build")
		end)
	end,
	bear = function(root)
		run({ "bear", "--", "make", "-B" }, root)
	end,
	flags = function()
		M.flags()
	end,
}

function M.generate(kind)
	local root = M.root()

	if kind == nil or kind == "" then
		if exists(vim.fs.joinpath(root, "CMakeLists.txt")) then
			kind = "cmake"
		elseif exists(vim.fs.joinpath(root, "meson.build")) then
			kind = "meson"
		elseif
			exists(vim.fs.joinpath(root, "Makefile"))
			or exists(vim.fs.joinpath(root, "makefile"))
			or exists(vim.fs.joinpath(root, "GNUmakefile"))
		then
			kind = "bear"
		else
			kind = "flags"
		end
	end

	local fn = strategies[kind]
	if not fn then
		vim.notify("unknown strategy: " .. kind, vim.log.levels.ERROR)
		return
	end
	fn(root)
end

vim.api.nvim_create_user_command("CompileCommands", function(opts)
	M.generate(opts.args)
end, {
	nargs = "?",
	complete = function()
		return { "cmake", "meson", "bear", "flags" }
	end,
	desc = "Generate compile_commands.json for clangd/asm-lsp",
})

vim.api.nvim_create_user_command("CompileFlags", function()
	M.flags()
end, { desc = "Write a fallback compile_flags.txt" })

return M
