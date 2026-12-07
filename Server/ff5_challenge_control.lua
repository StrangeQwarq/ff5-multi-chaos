local frame_count = 0
local quitting = false
local initial_rom_hash = ""
local current_rom_hash = ""
local mmf_name = "G:/GameDev/ff5-multi-chaos/Server/challenge_control.dat"
local previous_state = false

local in_battle_addr = 0x000EC0 --0x026028 --0x7b74
local battle_change_cooldown = 3
local was_in_battle = false

function initialize_mmf()
    comm.mmfWrite(mmf_name, "1")
    print("Initialized file")
end

-- Read the file for the current state
function get_current_state()
    local file = io.open(mmf_name, "r")
    local state_string = file:read("*all")
    file:close()

    return state_string == "1"
end

-- Periodically check the file containing the state and update the black area if it has changed
function draw_black_areas()
    local current_state = previous_state
    local battle_changed = false
    local current_is_in_battle = is_in_battle()

    local entered_battle = current_is_in_battle and not was_in_battle
    local left_battle = not current_is_in_battle and was_in_battle

    if (entered_battle or left_battle) then
        battle_changed = true
    end

    if battle_change_cooldown > 0 then
        battle_change_cooldown = battle_change_cooldown - 1
    end

    if frame_count % 60 == 0 then
        current_state = get_current_state()
    end

    if previous_state ~= current_state or battle_changed then
        print("State changed")
        gui.clearGraphics()
        if current_is_in_battle then
            if current_state == false then
                -- top half of the screen is black
                print("draw top box")
                gui.drawBox(0, 0, 240, 120, "black", "black")
            else
                -- Bottom half of the screen is black
                print("draw bottom box")
                gui.drawBox(0, 120, 240, 160, "black", "black")
            end
        else
            if current_state == false then
                -- top half of the screen is black
                print("draw top box")
                gui.drawBox(0, 0, 240, 80, "black", "black")
            else
                -- Bottom half of the screen is black
                print("draw bottom box")
                gui.drawBox(0, 80, 240, 160, "black", "black")
            end
        end


        previous_state = current_state
    end

    was_in_battle = current_is_in_battle
end

-- Spin until a rom is loaded
function wait_for_rom_to_load()
    if gameinfo.getromhash() == "" then
        print("Waiting for FF5 ROM to be loaded")
        while gameinfo.getromhash() == "" do
            emu.frameadvance()
        end
    end

    initial_rom_hash = gameinfo.getromhash()
end

-- Periodically check that the same rom is still loaded and bail out if not
function check_rom_still_loaded()
    frame_count = (frame_count + 1) % 100
    if frame_count == 0 then
        if gameinfo.getromhash() ~= initial_rom_hash then
            quitting = true
        end
    end
end

function is_in_battle()
    local battle_status = memory.read_u8(in_battle_addr, "Combined WRAM")
    return battle_status ~= 0
end

function main()
    wait_for_rom_to_load()
    initialize_mmf()

    print("Entering main loop")
    print(memory.getmemorydomainlist())
    print(memory.getcurrentmemorydomain())
    while quitting == false do
        draw_black_areas()

        check_rom_still_loaded()
        emu.frameadvance()
    end

    print("quitting")
end

main()
