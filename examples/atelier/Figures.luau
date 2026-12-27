-- Três estudos de volume. Grade de 8 unidades por stud.
-- Dados em vista frontal, Y cresce para baixo, profundidade positiva para a câmera.
local Figures = {}
Figures.names = {"NARA", "TORV", "SURI"}
function Figures.make(index)
    local blocks = {}
    local function box(x,y,w,h,front,depth,c,part)
        table.insert(blocks,{x,y,w,h,front,depth,c,part})
    end
    local dark,steel,cream = "141325","383854","FFF0C2"
    local suit = ({"283356","542D41","264946"})[index]
    local band = ({"45D6DB","FF7144","C3EF79"})[index]
    local trim = ({"9683E2","E7A24F","EA927E"})[index]
    local skin = ({"9C5849","653D40","D18B62"})[index]
    -- Base de manequim com proporções R6. Topo da cabeça em y=8.
    box(-7,8,14,8,4,8,skin,"Head")
    box(-8,16,16,16,4,8,suit,"Torso")
    for _,s in ipairs({-1,1}) do
        local arm = s<0 and "Left Arm" or "Right Arm"
        local leg = s<0 and "Left Leg" or "Right Leg"
        box(12*s-4,16,8,16,4,8,suit,arm)
        box(12*s-4,27,8,5,4.5,9,dark,arm)
        box(12*s-4,26,8,1,5,10,trim,arm)
        box(4*s-3.9,32,7.8,16,4,8,steel,leg)
        box(4*s-3.9,41,7.8,7,5,9,dark,leg)
        box(4*s-3.9,41,7.8,1,5.5,10,trim,leg)
        box(4*s-2,44,4,1,5.5,1,suit,leg)
        box(3*s-1,12,2,2,4.5,1,cream,"Head")
    end
    box(-8,29,16,3,5,10,dark,"Torso")
    box(-2,29,4,2,6,1,trim,"Torso")
    if index==1 then
        -- Navegadora. Aba muito larga, mapa preso na cintura e fita ao vento.
        box(-13,8,26,2,9,18,dark,"Head")
        box(-10,6,20,2,7,14,trim,"Head")
        box(-7,3,14,3,6,12,suit,"Head")
        box(-4,1,8,2,4,8,band,"Head")
        box(-12,10,24,1,8,16,band,"Head")
        box(-1,6,2,3,9.5,1,cream,"Head")
        box(-9,11,3,6,5,9,dark,"Head")
        box(-10,15,20,4,6,12,band,"Torso")
        box(-6,19,5,8,6,2,"298AAC","Torso")
        box(-6,26,5,1,6.5,1,cream,"Torso")
        box(7,14,14,3,-4,2,band,"Torso")
        box(19,12,6,3,-4,2,band,"Torso")
        box(3,25,5,9,7,3,"A36147","Torso")
        box(4,24,3,3,7.5,1,cream,"Torso")
        box(3,28,5,2,8,1,trim,"Torso")
    elseif index==2 then
        -- Ferreiro. Ombreira de fornalha e martelo invertido.
        box(-7,6,14,5,5,10,steel,"Head")
        box(-4,4,8,3,6,12,dark,"Head")
        box(-7,11,14,5,5,10,dark,"Head")
        box(-5,12,10,1,5.5,1,band,"Head")
        box(-2,12,4,1,6,1,cream,"Head")
        box(-18,13,11,9,7,14,steel,"Left Arm")
        box(-20,15,14,5,8,16,trim,"Left Arm")
        box(-19,16,12,3,8.5,1,dark,"Left Arm")
        for i=0,2 do box(-18+4*i,16,2,3,9,1,band,"Left Arm") end
        box(-18,7,4,7,3,6,dark,"Left Arm")
        box(-19,7,6,2,4,8,trim,"Left Arm")
        box(-6,19,12,9,5,1,dark,"Torso")
        box(-4,20,8,7,6,1,band,"Torso")
        box(-2,22,4,4,7,1,cream,"Torso")
        box(11,19,2,22,7,2,"A35943","Right Arm")
        box(5,34,16,8,10,8,dark,"Right Arm")
        box(8,35,10,6,11,1,steel,"Right Arm")
        box(11,34,3,8,12,1,trim,"Right Arm")
    else
        -- Mensageira do bosque. Galhada bifurcada, aljava e saia em folhas.
        box(-8,7,16,4,5,10,dark,"Head")
        for _,s in ipairs({-1,1}) do
            box(7*s-1,1,2,9,1,2,trim,"Head")
            box(9*s-3,4,6,2,1,2,trim,"Head")
            box(11*s-1,1,2,4,1,2,trim,"Head")
            box(11*s-1,-1,2,2,1,2,band,"Head")
            box(7*s-2,10,4,9,5,10,"446643","Head")
            box(7*s-3,32,6,6,6,12,"39816B","Torso")
            box(8*s-2,38,4,2,6,12,band,"Torso")
        end
        box(-2,8,4,3,6,1,band,"Head")
        box(-7,15,14,3,6,12,trim,"Torso")
        for i=0,4 do box(-8+i*3,18+i*2,4,3,5.5,1,band,"Torso") end
        box(13,10,3,17,-4,4,"A65946","Torso")
        box(13,8,1,4,-4,1,cream,"Torso")
        box(16,6,1,6,-4,1,cream,"Torso")
        box(-19,21,9,12,7,3,"42774D","Left Arm")
        box(-17,19,5,16,8,1,"74AD52","Left Arm")
        box(-15,21,1,12,9,1,cream,"Left Arm")
    end
    return blocks
end
return Figures
