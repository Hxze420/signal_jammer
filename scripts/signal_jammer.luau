--!strict
-- Signal Jammer: a phone plug-in that keeps the tracker of a stolen car quiet.
-- Author: Detrix/Hxze420
--
-- The game stores a tracker as a vehicle mod item in the slot "tracker". While the plug-in is on
-- and you sit in a car with an advanced tracker, this script takes the item out, with the same
-- native the game's own scripts use, and puts it back when you get out. The alarm itself is not
-- in the game's scripts and no native mutes it, so the item has to be out while you drive.
-- Witnesses and cops who see the theft still react.
--
-- On / off: the row "signal_jammer" under the third-party plug-ins in the phone's settings, or F6.
-- The row is a separate vicerpf mod and sends its taps on its own event channel.
-- Off puts the tracker back at once.
-- vise.log shows every step as "signal_jammer: ...".

local CONFIG = {
    toggle_key = "F6",
    block_standard = false, -- true: also take out the standard (yellow) tracker
    in_missions = false, -- true: also during missions (may break a mission that needs the tracker)
    font = "", -- a .ttf below scripts for the message; empty: the default font
    message_seconds = 4.0,
}

local VERSION = "1.3.0"
local PLUGIN_CHANNEL = 2565972122 -- joaat("signal_jammer"), the row's event channel; only taps arrive on it
local SLOT_TRACKER = 2354512418 -- joaat("tracker")
local ADVANCED = 3168313951 -- joaat("advanced_tracker")
local STANDARD = 977284222 -- joaat("integrated_tracker")
local LANGUAGE_DE = 0x64CB58DA
local STORAGE_KEY = "signal_jammer_on"
local CHECK_SECONDS = 0.1
local MAX_TRIES = 5

local TEXT: { [string]: { [string]: string } } = {
    de = {
        on = "signal_jammer: aktiviert",
        off = "signal_jammer: deaktiviert",
        blocked = "Peilsender blockiert",
        failed = "Peilsender ließ sich nicht blockieren",
    },
    en = {
        on = "signal_jammer: enabled",
        off = "signal_jammer: disabled",
        blocked = "Tracker blocked",
        failed = "The tracker could not be blocked",
    },
}

local clock = 0.0
local next_check = 0.0
local enabled = vise.storage.get(STORAGE_KEY) ~= "0"
local plugin_error = ""

local removed_vehicle: string? = nil -- the car whose tracker is out right now
local removed_item = 0
local asked_vehicle: string? = nil -- removal called; the game carries it out a moment later
local asked_item = 0
local restoring: { { vehicle: string, item: number, tries: number, next: number } } = {}
local tries_vehicle: string? = nil
local tries = 0
local next_try = 0.0
local mission_logged: string? = nil

local message = ""
local message_ends = -1.0
local message_good = true

local function log(text: string)
    vise.log("signal_jammer: " .. text)
end

local function call(name: string, sig: string, ...: any): (boolean, ...any)
    return pcall(vise.native.call, name, sig, ...)
end

local function T(key: string): string
    local ok, id = call("LOCALIZATION::GET_CURRENT_LANGUAGE", "->i32")
    return TEXT[if ok and id == LANGUAGE_DE then "de" else "en"][key]
end

local function show(key: string, good: boolean)
    message = T(key)
    message_good = good
    message_ends = clock + CONFIG.message_seconds
end

local function current_vehicle(): string?
    local ok_p, ped = call("PLAYER::PLAYER_PED_ID", "->h")
    if not ok_p or not vise.native.handle_valid(ped) then
        return nil
    end
    local ok_v, vehicle = call("PED::GET_VEHICLE_PED_IS_USING", "h,b->h", ped, false)
    if not ok_v or not vise.native.handle_valid(vehicle) then
        return nil
    end
    local ok_e, exists = call("ENTITY::DOES_ENTITY_EXIST", "h->b", vehicle)
    return if ok_e and exists == true then vehicle else nil
end

local function tracker_of(vehicle: string): number
    local ok, item = call("VEHICLE::_GET_CURRENT_MOD_ITEM_IN_SLOT_ON_VEHICLE", "h,u32->u32", vehicle, SLOT_TRACKER)
    return if ok and type(item) == "number" then item % 4294967296 else 0
end

local function in_mission(): boolean
    local gameui = (vise :: any).gameui
    if gameui == nil or type(gameui.mission_flag) ~= "function" then
        return false
    end
    local ok, flag = pcall(gameui.mission_flag)
    return ok and flag ~= false
end

local function exists(vehicle: string): boolean
    local ok, there = call("ENTITY::DOES_ENTITY_EXIST", "h->b", vehicle)
    return ok and there == true
end

local function queue_restore(why: string)
    -- A removal that was called but not confirmed counts too.
    local vehicle, item = removed_vehicle, removed_item
    if vehicle == nil then
        vehicle, item = asked_vehicle, asked_item
    end
    removed_vehicle = nil
    asked_vehicle = nil
    if vehicle ~= nil then
        log("put the tracker back: " .. why)
        table.insert(restoring, { vehicle = vehicle, item = item, tries = 0, next = clock + 0.3 })
    end
end

-- Puts trackers back and checks a moment later that they are in.
local function update_restore()
    for i = #restoring, 1, -1 do
        local entry = restoring[i]
        if clock >= entry.next then
            if not exists(entry.vehicle) then
                log("car is gone, tracker not put back")
                table.remove(restoring, i)
            elseif tracker_of(entry.vehicle) ~= 0 then
                log("tracker is in the car")
                table.remove(restoring, i)
            elseif entry.tries >= MAX_TRIES then
                log("tracker could not be put back")
                table.remove(restoring, i)
            else
                entry.tries += 1
                entry.next = clock + 0.5
                local ok, why = call("VEHICLE::_ADD_MOD_ITEM_TO_VEHICLE", "h,u32->", entry.vehicle, entry.item)
                if not ok then
                    log("put back failed: " .. tostring(why))
                end
            end
        end
    end
end

local function cancel_restore(vehicle: string)
    for i = #restoring, 1, -1 do
        if restoring[i].vehicle == vehicle then
            removed_vehicle = vehicle
            removed_item = restoring[i].item
            table.remove(restoring, i)
        end
    end
end

local function block_tracker()
    local vehicle = current_vehicle()
    local held = removed_vehicle or asked_vehicle
    if held ~= nil and held ~= vehicle then
        queue_restore("you left the car")
    end
    if vehicle == nil then
        tries_vehicle = nil
        return
    end
    cancel_restore(vehicle)
    local item = tracker_of(vehicle)
    if asked_vehicle == vehicle and item == 0 then
        removed_vehicle = vehicle
        removed_item = asked_item
        asked_vehicle = nil
        log("tracker is out while you are in the car")
        show("blocked", true)
        return
    end
    if item ~= ADVANCED and not (CONFIG.block_standard and item == STANDARD) then
        return
    end
    if not CONFIG.in_missions and in_mission() then
        if mission_logged ~= vehicle then
            mission_logged = vehicle
            log("tracker found, left alone during a mission")
        end
        return
    end
    if tries_vehicle ~= vehicle then
        tries_vehicle = vehicle
        tries = 0
    end
    if tries > MAX_TRIES or clock < next_try then
        return
    end
    tries += 1
    if tries > MAX_TRIES then
        asked_vehicle = nil
        log("tracker could not be taken out")
        show("failed", false)
        return
    end
    next_try = clock + 0.5
    local ok, why = call("VEHICLE::_REMOVE_MOD_ITEM_FROM_VEHICLE", "h,u32->", vehicle, item)
    log(string.format("take tracker %d out, try %d: %s", item, tries, if ok then "called" else tostring(why)))
    if ok then
        asked_vehicle = vehicle
        asked_item = item
    end
end

-- Row and key only ask for the switch; the tick does it.
local toggle_asked = false

local function toggle()
    enabled = not enabled
    vise.storage.set(STORAGE_KEY, if enabled then "1" else "0")
    log(if enabled then "on" else "off")
    tries_vehicle = nil
    if not enabled then
        queue_restore("switched off")
    end
    show(if enabled then "on" else "off", enabled)
end

-- Taps on the plug-in row. Nothing else reads this channel, so the events are ours to take out.
-- An event is four 32-bit values: type, number, parameter, source.
local function read_plugin_row()
    for _ = 1, 8 do
        local ok, pending = call("UIEVENTS::EVENTS_UI_IS_PENDING", "u32->b", PLUGIN_CHANNEL)
        if not ok then
            if plugin_error ~= tostring(pending) then
                plugin_error = tostring(pending)
                log("plug-in row: " .. plugin_error)
            end
            return
        end
        if pending ~= true then
            return
        end
        local event = buffer.create(16)
        local ok_peek, got = call("UIEVENTS::EVENTS_UI_PEEK_MESSAGE", "u32,buf->b", PLUGIN_CHANNEL, event)
        call("UIEVENTS::EVENTS_UI_POP_MESSAGE", "u32->", PLUGIN_CHANNEL)
        if ok_peek and got == true then
            local kind, param = buffer.readi32(event, 0), buffer.readu32(event, 8)
            log(string.format("plug-in row event: type %d, parameter %d", kind, param))
            toggle_asked = true
        end
    end
end

local fonts: { [number]: number } = {}
local function font(size: number): number?
    if CONFIG.font == "" then
        return nil
    end
    local px = math.clamp(math.round(size), 6, 128)
    if fonts[px] == nil then
        local ok, id = pcall(vise.ui.load_font, CONFIG.font, px)
        fonts[px] = if ok and type(id) == "number" then id else 0
    end
    return if fonts[px] > 0 then fonts[px] else nil
end

-- Dark pill at the bottom right, like Raul's call notice.
vise.ui.on_hud(function()
    if clock >= message_ends then
        return
    end
    local view_w, view_h = vise.ui.viewport_size()
    local s = math.max(view_h / 1080, 0.5)
    local f = font(18 * s)
    local h, dot = 38 * s, 10 * s
    local text_w = if f ~= nil then vise.ui.measure_text(message, f) else vise.ui.measure_text(message)
    local w = 16 * s + dot + 10 * s + (text_w or 0) + 18 * s
    local x, y = view_w - w - 24 * s, view_h - h - 90 * s
    vise.ui.draw_rect(x, y, w, h, 0.10, 0.10, 0.12, 0.90, h / 2)
    if message_good then
        vise.ui.draw_rect(x + 16 * s, y + (h - dot) / 2, dot, dot, 0.12, 0.62, 0.29, 1, dot / 2)
    else
        vise.ui.draw_rect(x + 16 * s, y + (h - dot) / 2, dot, dot, 0.80, 0.22, 0.20, 1, dot / 2)
    end
    if f ~= nil then
        vise.ui.draw_text(x + 26 * s + dot, y + 7 * s, message, 1, 1, 1, 1, f)
    else
        vise.ui.draw_text(x + 26 * s + dot, y + 10 * s, message, 1, 1, 1, 1)
    end
end)

vise.on_tick(function(dt: number)
    clock += math.clamp(dt, 0.0, 0.25)
    if not vise.native.available() then
        return
    end
    read_plugin_row()
    if toggle_asked or vise.input.just_pressed(CONFIG.toggle_key) then
        toggle_asked = false
        toggle()
    end
    if enabled and clock >= next_check then
        next_check = clock + CHECK_SECONDS
        block_tracker()
    end
    update_restore()
end)

vise.on_unload(function(reason: string)
    if reason ~= "shutdown" then
        queue_restore("script unloaded")
        for _, entry in restoring do
            if exists(entry.vehicle) and tracker_of(entry.vehicle) == 0 then
                call("VEHICLE::_ADD_MOD_ITEM_TO_VEHICLE", "h,u32->", entry.vehicle, entry.item)
            end
        end
    end
end)

log("loaded, version " .. VERSION .. ", " .. (if enabled then "on" else "off"))
