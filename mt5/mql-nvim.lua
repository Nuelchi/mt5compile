-- MQL5 Neovim Plugin Configuration
-- Place this in your Neovim config or create as a plugin

local M = {}

-- Configuration
M.config = {
    compiler_path = vim.fn.expand("~") .. "/trainNew/mt5/compile.py",
    auto_compile = false,
    show_quickfix = true,
    auto_close_quickfix = false,
    compile_on_save = false,
}

-- Setup function
function M.setup(opts)
    M.config = vim.tbl_deep_extend("force", M.config, opts or {})
    
    -- Create user commands
    vim.api.nvim_create_user_command("MQLCompile", M.compile_current_file, {})
    vim.api.nvim_create_user_command("MQLSyntax", M.syntax_check, {})
    vim.api.nvim_create_user_command("MQLSetup", M.run_setup, {})
    vim.api.nvim_create_user_command("MQLValidate", M.validate_environment, {})
    
    -- Auto commands
    if M.config.compile_on_save then
        vim.api.nvim_create_autocmd("BufWritePost", {
            pattern = {"*.mq4", "*.mq5"},
            callback = M.compile_current_file,
        })
    end
    
    -- Key mappings
    vim.keymap.set("n", "<leader>mc", M.compile_current_file, { desc = "MQL Compile" })
    vim.keymap.set("n", "<leader>ms", M.syntax_check, { desc = "MQL Syntax Check" })
    vim.keymap.set("n", "<leader>mv", M.validate_environment, { desc = "MQL Validate" })
    
    print("🚀 MQL5 Compiler plugin loaded")
end

-- Compile current file
function M.compile_current_file()
    local current_file = vim.fn.expand("%:p")
    
    if not vim.fn.filereadable(current_file) then
        print("❌ No file to compile")
        return
    end
    
    if not (string.match(current_file, "%.mq[45]$")) then
        print("❌ Not an MQL file")
        return
    end
    
    print("🔨 Compiling: " .. vim.fn.expand("%:t"))
    
    local cmd = string.format("python3 '%s' '%s'", M.config.compiler_path, current_file)
    
    vim.fn.jobstart(cmd, {
        on_exit = function(_, exit_code)
            if exit_code == 0 then
                print("✅ Compilation successful")
                if M.config.show_quickfix then
                    vim.cmd("cclose")
                end
            else
                print("❌ Compilation failed")
                M.parse_errors(current_file)
            end
        end,
        on_stdout = function(_, data)
            if data then
                for _, line in ipairs(data) do
                    if line ~= "" then
                        print(line)
                    end
                end
            end
        end,
    })
end

-- Syntax check only
function M.syntax_check()
    local current_file = vim.fn.expand("%:p")
    
    if not vim.fn.filereadable(current_file) then
        print("❌ No file to check")
        return
    end
    
    print("🔍 Checking syntax: " .. vim.fn.expand("%:t"))
    
    local cmd = string.format("python3 '%s' '%s' -s", M.config.compiler_path, current_file)
    
    vim.fn.jobstart(cmd, {
        on_exit = function(_, exit_code)
            if exit_code == 0 then
                print("✅ Syntax check passed")
            else
                print("❌ Syntax errors found")
                M.parse_errors(current_file)
            end
        end,
    })
end

-- Parse compilation errors and populate quickfix
function M.parse_errors(file_path)
    local log_dir = vim.fn.expand("~") .. "/trainNew/mt5/logs"
    local log_files = vim.fn.glob(log_dir .. "/*.log", false, true)
    
    if #log_files == 0 then
        print("⚠️ No log files found")
        return
    end
    
    -- Get the most recent log file
    table.sort(log_files, function(a, b)
        return vim.fn.getftime(a) > vim.fn.getftime(b)
    end)
    
    local latest_log = log_files[1]
    local log_content = vim.fn.readfile(latest_log)
    
    local qf_list = {}
    local filename = vim.fn.expand("%:t")
    
    -- Parse error lines
    for _, line in ipairs(log_content) do
        -- Match error patterns
        local error_match = string.match(line, "Error%s+(%d+):%s+(.+)")
        if error_match then
            table.insert(qf_list, {
                filename = filename,
                text = error_match,
                type = "E"
            })
        end
        
        -- Match line number patterns
        local line_col_match = string.match(line, "%((%d+),(%d+)%)")
        if line_col_match and #qf_list > 0 then
            qf_list[#qf_list].lnum = tonumber(line_col_match)
        end
    end
    
    if #qf_list > 0 then
        vim.fn.setqflist(qf_list)
        if M.config.show_quickfix then
            vim.cmd("copen")
        end
        print(string.format("📋 Found %d errors (check :copen)", #qf_list))
    else
        print("⚠️ Could not parse error information")
    end
end

-- Run setup wizard
function M.run_setup()
    local cmd = string.format("python3 '%s' --setup", M.config.compiler_path)
    vim.fn.termopen(cmd)
end

-- Validate environment
function M.validate_environment()
    local cmd = string.format("python3 '%s' --validate", M.config.compiler_path)
    
    vim.fn.jobstart(cmd, {
        on_exit = function(_, exit_code)
            if exit_code == 0 then
                print("✅ Environment validation successful")
            else
                print("❌ Environment validation failed")
            end
        end,
        on_stdout = function(_, data)
            if data then
                for _, line in ipairs(data) do
                    if line ~= "" then
                        print(line)
                    end
                end
            end
        end,
    })
end

-- Telescope integration (optional)
function M.telescope_compile_history()
    local log_dir = vim.fn.expand("~") .. "/trainNew/mt5/logs"
    local log_files = vim.fn.glob(log_dir .. "/*.log", false, true)
    
    if vim.fn.exists(":Telescope") > 0 then
        require("telescope.pickers").new({}, {
            prompt_title = "MQL Compilation Logs",
            finder = require("telescope.finders").new_table({
                results = log_files,
                entry_maker = function(entry)
                    return {
                        value = entry,
                        display = vim.fn.fnamemodify(entry, ":t"),
                        ordinal = entry,
                    }
                end,
            }),
            sorter = require("telescope.config").values.generic_sorter({}),
            attach_mappings = function(_, map)
                map("i", "<CR>", function(prompt_bufnr)
                    local selection = require("telescope.actions.state").get_selected_entry()
                    require("telescope.actions").close(prompt_bufnr)
                    vim.cmd("edit " .. selection.value)
                end)
                return true
            end,
        }):find()
    end
end

-- Export module
return M
