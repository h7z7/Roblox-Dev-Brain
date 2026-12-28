--!strict
-- Dados em graus no espaço da peça pai. Mira à frente (-Z), Y para cima.
local Cast = {}

local keys = {
    -- tempo, fase, tronco Y, inclinação X, braço D, abertura Z, cotovelo, apoio E
    {0.00, "Guarda",       0,  0,  12,  8, 30, 22},
    {0.12, "Recuo",      -14,  3,  -8, 26, 62, 36},
    {0.29, "Carga",      -25,  6, -22, 40, 86, 54},
    {0.38, "Transferir",   3, -3,  42, 19, 54, 33},
    {0.46, "Contato",     20, -8,  98,  2,  4,  6},
    {0.53, "Seguir",      23, -9,  93,  6,  7,  2},
    {0.72, "Retorno",      6, -3,  38, 14, 32, 15},
    {0.92, "Guarda",       0,  0,  12,  8, 30, 22},
}

export type Track = {part: string, parent: string, x: number, y: number, z: number}
export type Frame = {time: number, name: string, tracks: {Track}}

function Cast.frames(rig: string): {Frame}
    assert(rig == "R6" or rig == "R15", "Rig sem mapa de poses")
    local frames: {Frame} = {}
    for _, k in ipairs(keys) do
        local yaw, lean, reach, spread, bend, guard = k[3] :: number, k[4] :: number,
            k[5] :: number, k[6] :: number, k[7] :: number, k[8] :: number
        local tracks: {Track} = {}
        local function turn(part: string, parent: string, x: number, y: number, z: number)
            table.insert(tracks, {part=part, parent=parent, x=x, y=y, z=z})
        end
        if rig == "R6" then
            turn("Torso", "HumanoidRootPart", lean, yaw, 0)
            turn("Right Arm", "Torso", reach, -yaw*.6, spread)
            turn("Left Arm", "Torso", guard, 0, -18)
            turn("Head", "Torso", -lean*.65, -yaw*.8, 0)
        else
            turn("LowerTorso", "HumanoidRootPart", lean*.2, yaw*.18, 0)
            turn("UpperTorso", "LowerTorso", lean*.8, yaw*.82, 0)
            turn("RightUpperArm", "UpperTorso", reach - bend*.22, -yaw*.6, spread)
            turn("RightLowerArm", "RightUpperArm", bend, 0, 0)
            turn("RightHand", "RightLowerArm", -bend*.12, 0, 0)
            turn("LeftUpperArm", "UpperTorso", guard, 0, -18)
            turn("LeftLowerArm", "LeftUpperArm", 32, 0, 0)
            turn("Head", "UpperTorso", -lean*.65, -yaw*.8, 0)
        end
        table.insert(frames, {time=k[1] :: number, name=k[2] :: string, tracks=tracks})
    end
    return frames
end
return Cast
