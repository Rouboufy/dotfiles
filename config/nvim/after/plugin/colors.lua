-- Omarchy publishes Lazy-style theme specs; use them without replacing our
-- lightweight plugin manager or loading LazyVim itself.
local theme_file = (vim.env.XDG_STATE_HOME or (vim.env.HOME .. "/.local/state"))
    .. "/omarchy/current/theme/neovim.lua"
local previous

local function apply_theme()
    if vim.fn.filereadable(theme_file) == 0 then
        if not previous then vim.cmd.colorscheme("tokyonight") end
        return
    end
    local source = table.concat(vim.fn.readfile(theme_file), "\n")
    if source == previous then return end

    local ok, err = pcall(function()
        local specs = dofile(theme_file)
        local colorscheme
        for _, spec in ipairs(specs) do
            if type(spec) == "table" and spec[1] == "LazyVim/LazyVim" then
                colorscheme = spec.opts and spec.opts.colorscheme
            else
                require("manage").ensure(spec)
                if type(spec) == "table" then
                    local name = spec.main or spec.name
                        or spec[1]:match("/([^/]+)$"):gsub("%.nvim$", ""):gsub("^nvim%-", "")
                    if type(spec.config) == "function" then
                        spec.config(spec, spec.opts or {})
                    elseif spec.opts then
                        require(name).setup(spec.opts)
                    end
                end
            end
        end
        assert(colorscheme, "Omarchy theme does not specify a colorscheme")
        vim.cmd.colorscheme(colorscheme)
        if package.loaded.lualine then
            require("lualine").setup({ options = { theme = "auto" } })
        end
        previous = source
    end)
    if not ok then
        vim.notify("Could not load Omarchy theme: " .. tostring(err), vim.log.levels.WARN)
        if not previous then vim.cmd.colorscheme("tokyonight") end
    end
end

apply_theme()
vim.api.nvim_create_autocmd("FocusGained", {
    group = vim.api.nvim_create_augroup("OmarchyTheme", { clear = true }),
    callback = apply_theme,
})
