local dui = nil
local visible = false
local currentMenu = "main"

local MENU_URL = "C:\\Users\\johnc\\Desktop\\macho-dui-menu-main"  -- Use forward slashes or raw string if possible

local function send(message)
    if dui then
        MachoSendDuiMessage(dui, json.encode(message))
    end
end

local function openMenu()
    if not dui then
        dui = MachoCreateDui(MENU_URL)
        if not dui then
            print("^1[MachoDUI] Failed to create DUI^0")
            return
        end
        
        Citizen.Wait(250) -- Give more time for DUI to initialize
    end

    MachoShowDui(dui)
    send({
        type = "init",
        menu = currentMenu,
        index = 0,
        items = {
            {label = "Self",          hasSub = true,  hint = "›"},
            {label = "Online",        hasSub = true,  hint = "›"},
            {label = "Combat/Weapons",hasSub = true,  hint = "›"},
            {label = "Visual",        hasSub = true,  hint = "›"},
            {label = "Vehicle",       hasSub = true,  hint = "›"},
            {label = "Miscellaneous", hasSub = true,  hint = "›", selected = true},
            {label = "Destructive",   hasSub = true,  hint = "›"},
            {label = "Triggers",      hasSub = true,  hint = "›"},
            {label = "Settings",      hasSub = true,  hint = "›"},
            {label = "Find Feature",  hasSub = false, hint = "🔍"}
        }
    })

    send({type = "show"})
    send({type = "focus"})
    visible = true
end

local function closeMenu()
    if not dui then return end
    send({type = "hide"})
    MachoHideDui(dui)
    visible = false
end

-- Better key handling with cooldown
local keyCooldown = 0

CreateThread(function()
    while true do
        Wait(0)

        local now = GetGameTimer()

        if IsControlJustPressed(0, 178) then -- DELETE
            if visible then 
                closeMenu()
            else 
                openMenu()
            end
            keyCooldown = now + 200
        end

        if visible and now > keyCooldown then
            if IsControlJustPressed(0, 172) then -- Up
                send({type = "move", delta = -1})
                keyCooldown = now + 80
            end
            if IsControlJustPressed(0, 173) then -- Down
                send({type = "move", delta = 1})
                keyCooldown = now + 80
            end
            if IsControlJustPressed(0, 174) then -- Left
                send({type = "closeSub"})
                keyCooldown = now + 120
            end
            if IsControlJustPressed(0, 175) then -- Right
                send({type = "openSub"})
                keyCooldown = now + 120
            end
            if IsControlJustPressed(0, 176) then -- Enter
                send({type = "confirm"})
                keyCooldown = now + 150
            end
            if IsControlJustPressed(0, 177) then -- Backspace
                send({type = "closeSub"})
                keyCooldown = now + 120
            end
        end
    end
end)