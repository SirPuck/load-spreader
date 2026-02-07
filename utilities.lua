local utilities = {}

--- Safely iterates to the next item in a table using stateful iteration.
--- If the provided key exists in the table, returns the next key-value pair.
--- If the key is invalid or nil, wraps around and returns the first key-value pair.
--- @param tbl table The table to iterate over
--- @param key any|nil The current key/cursor position (nil to start from beginning)
--- @return any|nil next_key The next key in the table, or nil if table is empty
--- @return any|nil next_value The value associated with next_key, or nil if table is empty
function utilities.select_next_item(tbl, key)
    local value
    if key ~= nil and tbl[key] then
        key, value = next(tbl, key)
    else
        key, value = next(tbl, nil)
    end

    return key, value
end

return utilities