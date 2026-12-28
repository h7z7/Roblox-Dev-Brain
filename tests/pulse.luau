return function(Pulse)
    local seen = {}
    for index=0,15 do
        local at = (index+.5)/12
        local x,y,glow = Pulse.sample(at)
        local key = x..","..y
        assert(x >= 0 and y >= 0 and x + 256 <= 1024 and y + 256 <= 1024)
        assert(x%256 == 0 and y%256 == 0 and glow >= .69 and glow <= .95)
        assert(not seen[key])
        seen[key] = true
        for _, t in ipairs({at+16/12, at+1600/12}) do
            local xx, yy, gg = Pulse.sample(t)
            assert(xx == x and yy == y and gg == glow)
        end
        local xx,yy,gg = Pulse.sample(60,index)
        assert(xx==x and yy==y and gg==glow)
    end
    local x,y=Pulse.sample(-1)
    assert(x==0 and y==0)
    x,y=Pulse.sample(0,100)
    assert(x==768 and y==768)
    return "Portal OK | 16 quadros, repetição e pausa"
end
