return function(Cast)
    assert(not pcall(Cast.frames,"outro"))
    for _,rig in ipairs({"R6","R15"}) do
        local frames=Cast.frames(rig)
        local last=-1
        local hits=0
        assert(#frames==8 and frames[1].time==0 and frames[8].time==.92)
        for _,frame in ipairs(frames) do
            assert(frame.time>last)
            last=frame.time
            local parts={HumanoidRootPart=true}
            for _,t in ipairs(frame.tracks) do
                assert(parts[t.parent] and not parts[t.part])
                parts[t.part]=true
                for _,d in ipairs({t.x,t.y,t.z}) do assert(math.abs(d)<=120) end
            end
            if rig=="R6" then
                assert(parts["Right Arm"] and not parts.RightHand)
            else
                assert(parts.RightLowerArm and parts.RightHand and not parts["Right Arm"])
            end
            if frame.name=="Contato" then
                assert(frame.time==.46)
                hits+=1
            end
        end
        assert(hits==1)
        for i,t in ipairs(frames[1].tracks) do
            local finish=frames[8].tracks[i]
            for k,v in pairs(t) do assert(finish[k]==v) end
        end
    end
    return "Gesto OK | R6 e R15, hierarquia, contato e retorno"
end
