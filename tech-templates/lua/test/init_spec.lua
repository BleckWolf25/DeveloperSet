--[[
    Tests for the main module
]]

-- Simple test framework (you can replace with busted, luaunit, etc.)
local function assert_equal(expected, actual, message)
    if expected ~= actual then
        error(string.format("Assertion failed: %s\nExpected: %s\nActual: %s", 
            message or "values should be equal", 
            tostring(expected), 
            tostring(actual)))
    end
end

local function assert_true(condition, message)
    if not condition then
        error("Assertion failed: " .. (message or "condition should be true"))
    end
end

-- Import the module to test
local main_module = require("src.init")

-- Test cases
local function test_module_initialization()
    local instance = main_module.init()
    assert_true(instance ~= nil, "Module should initialize successfully")
    assert_equal("1.0.0", instance.version, "Version should match")
end

local function test_greet_function()
    local instance = main_module.init()
    local greeting = instance.greet("Lua Developer")
    assert_true(string.find(greeting, "Hello, Lua Developer"), "Greeting should contain name")
    assert_true(string.find(greeting, "1.0.0"), "Greeting should contain version")
end

local function test_greet_without_name()
    local instance = main_module.init()
    local greeting = instance.greet()
    assert_true(string.find(greeting, "Hello, World"), "Default greeting should work")
end

-- Run tests
local function run_tests()
    local tests = {
        test_module_initialization,
        test_greet_function,
        test_greet_without_name
    }
    
    print("Running main module tests...")
    
    for i, test in ipairs(tests) do
        local success, error_msg = pcall(test)
        if success then
            print(string.format("✓ Test %d passed", i))
        else
            print(string.format("✗ Test %d failed: %s", i, error_msg))
        end
    end
    
    print("Main module tests completed!")
end

-- Run if called directly
if arg and arg[0] and string.find(arg[0], "init_spec.lua") then
    run_tests()
end

return {
    run = run_tests
}