--!strict
-- Coordenadas no atlas Pulso.png. O disco não gira, a fase vem do relógio.
local Pulse = {}

function Pulse.sample(seconds: number, frozen: number?): (number, number, number)
    local index = if frozen ~= nil then math.clamp(math.floor(frozen), 0, 15)
        else math.floor(math.max(0, seconds) * 12) % 16
    local glow = 0.82 + 0.12 * math.sin(index * math.pi / 8)
    return (index % 4) * 256, math.floor(index / 4) * 256, glow
end

return Pulse
