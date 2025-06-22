--[[
    Utility helper functions
    Common functionality used across the project
]]

local M = {}

--[[
    Check if a value is empty (nil, empty string, or empty table)
    @param value any: Value to check
    @return boolean: True if empty, false otherwise
]]
function M.is_empty(value)
    if value == nil then
        return true
    end
    
    if type(value) == "string" then
        return #value == 0
    end
    
    if type(value) == "table" then
        return next(value) == nil
    end
    
    return false
end

--[[
    Deep copy a table
    @param orig table: Original table to copy
    @return table: Deep copy of the original table
]]
function M.deep_copy(orig)
    local copy
    if type(orig) == "table" then
        copy = {}
        for orig_key, orig_value in next, orig, nil do
            copy[M.deep_copy(orig_key)] = M.deep_copy(orig_value)
        end
        setmetatable(copy, M.deep_copy(getmetatable(orig)))
    else
        copy = orig
    end
    return copy
end

--[[
    Split a string by delimiter
    @param str string: String to split
    @param delimiter string: Delimiter to split by
    @return table: Array of split strings
]]
function M.split(str, delimiter)
    if not str or not delimiter then
        return {}
    end
    
    local result = {}
    local pattern = string.format("([^%s]+)", delimiter)
    
    for match in string.gmatch(str, pattern) do
        table.insert(result, match)
    end
    
    return result
end

return M