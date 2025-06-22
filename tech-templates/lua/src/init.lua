--[[
    Main module entry point
    Provides the primary interface for the library/application
]]

local M = {}

-- Module metadata
M._VERSION = "1.0.0"
M._DESCRIPTION = "A modern Lua project template"
M._LICENSE = "MIT"

-- Import submodules
local config = require("config")
local utils = require("utils.helpers")

--[[
    Initialize the module with optional configuration
    @param opts table: Optional configuration parameters
    @return table: Initialized module instance
]]
function M.init(opts)
    opts = opts or {}
    
    -- Merge with default configuration
    local cfg = config.merge_with_defaults(opts)
    
    return {
        config = cfg,
        version = M._VERSION,
        -- Add your main functionality here
        greet = function(name)
            return string.format("Hello, %s! Welcome to %s v%s", 
                name or "World", 
                M._DESCRIPTION, 
                M._VERSION)
        end
    }
end

-- Export the module
return M