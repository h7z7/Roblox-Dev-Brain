-- ModuleScript Runes. Desenha em coordenadas inteiras da área útil.
-- A mesma lista alimenta o Roblox e a prévia externa.
local Runes = {}
local ink, light, gold = "100F22", "FFF0D3", "FFBD60"
local items = {
    {"Brasa","FF744A","8B354B",{
        "......a....",".....aa....","....aba....","....abba.a.","..a.abba.a.",
        "..aabbbaaa.",".aabblabbaa",".abblllaaba",".aalllllaaa","..aalllaaa.","...aaaaaa.."}},
    {"Maré","40DCED","2665A4",{
        ".....llll..","...llaaaall","..laabbbbal",".laabb..ba.",".laab....l.",
        "laaab......","laaabb...al","baaabbb.aal","bbaaaaaaal.",".bbbaaall..","..bbbbb...."}},
    {"Espinho","99E365","38755D",{
        ".....l.....","....lal....","....lab...l","l..laab..la","al.laab.lab",
        "bal.laalab.",".baalaaaab.","..baaaaab..","...baabb...","....lab....","....bbb...."}},
    {"Raio","D59AFF","7446BB",{
        "......llla.",".....llaa..","....llaa...","...llaa....","..lllaaaab.",
        ".laaaallb..","..bbbllb...","....llb....","...llb.....","..ll.......",".l........."}},
}
local function round(n) return math.floor(n + .5) end
function Runes.draw(w,h,mode)
    local rows = {}
    local pad = mode == "pad"
    local vertical = h > w
    local small = w < 490 and not vertical
    local margin = pad and round(w*.045) or 8
    local side = math.floor(math.min(w*(vertical and .215 or small and .15 or .124),h*.236,154))
    local gap = math.max(4,round(side*.09))
    local width = side*4 + gap*3
    local left = math.floor((w-width)/2)
    -- Controle conectado a um celular em retrato pode deixar a margem negativa.
    local hints = pad and side>=64 and left-margin-gap>=math.max(100,round(side*1.4))
    local bottom = pad and round(h*.06) or (mode=="touch" and (vertical or small)) and math.min(158,round(h*.33)) or 12
    local y = h-bottom-side
    local unit = math.max(1, math.floor(side/27))
    local function rect(x,t,b,d,c,id)
        table.insert(rows,{id or "",round(x),round(t),round(b),round(d),c,"",0})
    end
    local function label(id,x,t,b,d,c,value,size)
        table.insert(rows,{id,round(x),round(t),round(b),round(d),c,value,round(size)})
    end
    local function step(x,t,b,d,c,u)
        rect(x+u,t,b-2*u,d,c)
        rect(x,t+u,u,d-2*u,c)
        rect(x+b-u,t+u,u,d-2*u,c)
    end
    local function border(x,t,b,d,c)
        local u = unit
        step(x,t+u,b,d,ink,u*2)
        step(x,t,b,d,ink,u*2)
        step(x+u,t+u,b-2*u,d-2*u,c,u)
        rect(x+2*u,t+2*u,b-4*u,d-4*u,"211E39")
    end
    local keys = pad and {"L1","R1","□","○"} or {"1","2","3","4"}
    for index,item in ipairs(items) do
        local x = left+(index-1)*(side+gap)
        border(x,y,side,side,item[2])
        local px = math.max(1,math.floor(side*.048))
        local ox,oy = x+round((side-11*px)/2),y+round(side*.18)
        local palette = {a=item[2], b=item[3], l=light}
        -- Agrupa pixels consecutivos da mesma cor em um único retângulo.
        for j,line in ipairs(item[4]) do
            assert(#line==11)
            local k = 1
            while k<=#line do
                local ch = line:sub(k,k)
                local stop = k+1
                while line:sub(stop,stop)==ch do stop+=1 end
                if palette[ch] then
                    rect(ox+(k-1)*px,oy+(j-1)*px,(stop-k)*px,px,palette[ch])
                end
                k = stop
            end
        end
        local bh = round(side*.24)
        rect(x+2*unit,y+side-bh-2*unit,side-4*unit,bh,item[3])
        label("name"..index,x,y+side-bh-2*unit,side,bh,light,item[1],math.max(11,side*.17))
        local keyWidth = round(side*.34)
        rect(x+unit,y-unit,keyWidth,bh,ink)
        label("key"..index,x+unit,y-unit,keyWidth,bh,item[2],keys[index],math.max(11,side*.17))
        rect(x,y,side,side,item[2],"action"..index)
    end
    local bh = math.max(mode=="touch" and 44 or 26,round(side*.38))
    local by = y-gap-bh-2*unit
    border(left,by,width,bh,gold)
    rect(left+2*unit,by+2*unit,width-4*unit,bh-4*unit,"B53C36","fill")
    for j=1,3 do
        rect(left+round(width*j/4),by+2*unit,unit,bh-4*unit,ink)
    end
    label("charge",left,by,width,bh,light,(pad and not hints and "△  " or "").."ECLIPSE  68%",math.min(bh*.60,width*.079))
    rect(left,by,width,bh,gold,"action5")
    if hints then
        local lw = math.min(round(side*1.66),left-margin-gap)
        local lh = round(side*.34)
        for i,value in ipairs({"L1   Brasa","R1   Maré","□   Espinho","○   Raio","△   Eclipse"}) do
            local t = h-bottom-(6-i)*(lh+unit)
            rect(w-margin-lw,t,lw,lh,ink)
            rect(w-margin-lw,t,unit,lh,i==5 and gold or items[i][2])
            label("hint"..i,w-margin-lw,t,lw,lh,light,value,lh*.56)
        end
    end
    return rows
end
return Runes
