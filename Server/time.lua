-- module for timekeeping in real time
-- accounts for emulator speed to always return the real time elapsed in milliseconds
-- this is not a high precision timer, as it relies on approximate framerates
local time = {}
local time_elapsed = 0
local previous_frame_count = 0

function time.update()
    local frames_elapsed = emu.framecount() - previous_frame_count
    local framerate = client.get_approx_framerate()
    if framerate >= 1 then
        time_elapsed = time_elapsed + ((frames_elapsed / framerate) * 1000)
    end
    previous_frame_count = emu.framecount()
end

function time.get()
    return time_elapsed
end

return time
