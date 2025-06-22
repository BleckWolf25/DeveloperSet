--[[
    Configuration management module
    Handles default settings and user overrides
]]

local M = {}

-- Default configuration values
local DEFAULT_CONFIG = {
    debug = false,
    log_level = "info",
    timeout = 30,
    max_retries = 3
}

--[[
    Merge user options with defaults
    @param user_opts table: User-provided options
    @return table: Merged configuration
]]
function M.merge_with_defaults(user_opts)
    user_opts = user_opts or {}
    local config = {}
    
    -- Copy defaults first
    for key, value in pairs(DEFAULT_CONFIG) do
        config[key] = value
    end
    
    -- Override with user options
    for key, value in pairs(user_opts) do
        if DEFAULT_CONFIG[key] ~= nil then
            config[key] = value
        end
    end
    
    return config
end

--[[
    Validate configuration values
    @param config table: Configuration to validate
    @return boolean: True if valid, false otherwise
    @return string: Error message if invalid
]]
function M.validate(config)
    if type(config.timeout) ~= "number" or config.timeout <= 0 then
        return false, "timeout must be a positive number"
    end
    
    if type(config.max_retries) ~= "number" or config.max_retries < 0 then
        return false, "max_retries must be a non-negative number"
    end
    
    local valid_log_levels = { "debug", "info", "warn", "error" }
    local log_level_valid = false
    for _, level in ipairs(valid_log_levels) do
        if config.log_level == level then
            log_level_valid = true
            break
        end
    end
    
    if not log_level_valid then
        return false, "log_level must be one of: " .. table.concat(valid_log_levels, ", ")
    end
    
    return true
end

return M