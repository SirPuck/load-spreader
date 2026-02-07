local utilities = require("utilities")
local load_spreader = {}




--- Iterates up to "limit" on a table, passing the retrieved object to a specific function.
--- This was designed in order to be easily parametrize how many times something should run per tick.
--- Typically, if you want to process a list of object and don't mind doing it over multiple ticks,
--- this allows you to limit how many items in the list can be processed.
--- It is used in IPL - Inter Platform Logistics to iterate over the list of antennas,
--- and process / evaluate a limited amount of different platform and their requests over a single tick.
--- @param limit integer How many times the func should run
--- @param cursors_storage table The storage space where the cursors are stored. Should be a "storage.something"
--- @param storage_name string The string name of your storage, in order to link it to a cursor storage.
--- @param object_storage table A space where you store references to something, be it a LuaEntity or something else
--- @param func function The function that should be run
--- @param kwargs? table The keyword arguments that your func should use, if any. Do not use keys "object" nor "key" in this table, as they are reserved by this function and will be inserted in the kwargs.
--- @param prevent_reprocessing? boolean Defaults to true, prevents processing the same key twice. Useful if the limit is higher than the number of keys.
function load_spreader.process_up_to_limit(limit, object_storage, cursors_storage, storage_name, func, kwargs, prevent_reprocessing)
    kwargs = kwargs or {}
    
    if prevent_reprocessing == nil then
        prevent_reprocessing = true
    end

    if kwargs["object"] ~= nil then
        error(
        "RTFM ERROR in function 'process_up_to_limit' : 'object' is a reserved key in kwargs and cannot be provided.", 2)
    end
    if kwargs["key"] ~= nil then
        error("RTFM ERROR in function 'process_up_to_limit' : 'key' is a reserved key in kwargs and cannot be provided.",
            2)
    end

    local last_key = cursors_storage[storage_name] or nil

    local key, object = utilities.select_next_item(object_storage, last_key)
    local count = 0
    local processed = {}

    -- Performance optimization: Branch elimination via code duplication.
    -- Checking prevent_reprocessing once before the loop instead of on every iteration.
    -- In tight loops processing thousands of items, eliminating conditional checks matters.
    -- This is intentional and preferred over DRY in performance-critical library code.
    if not prevent_reprocessing then
        repeat
            if key == nil then break end

            kwargs["object"] = object
            kwargs["key"] = key

            func(kwargs)
            count = count + 1

            if count < limit then
                key, object = utilities.select_next_item(object_storage, key)
            end
        until count >= limit or key == nil
    else
        repeat
        if key == nil then break end

        -- Skip if already processed in this call
        if not processed[key] then
            processed[key] = true
            
            kwargs["object"] = object
            kwargs["key"] = key
            func(kwargs)
            count = count + 1
        end

        if count < limit then
            key, object = utilities.select_next_item(object_storage, key)
        end
    until count >= limit or key == nil
    end

    cursors_storage[storage_name] = key
end

return load_spreader
