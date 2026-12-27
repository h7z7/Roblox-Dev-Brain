-- ModuleScript no servidor. Tempo injetado permite testar sem task.wait().
local Combo = {}
function Combo.new()
    return {step=0, nextAt=0, resetAt=0, charge=0}
end
function Combo.try(state, now, action)
    if action~="M1" and action~="Eclipse" then return nil, "ação" end
    if now<state.nextAt then return nil, "recarga" end
    if action=="Eclipse" then
        if state.charge<100 then return nil, "carga" end
        state.nextAt, state.step, state.charge = now+1.2,0,0
        return {step=5, wind=.5, damage=30, range=11, gain=0}
    end
    local step = (now>=state.resetAt or state.step==4) and 1 or state.step+1
    local last = step==4
    state.step, state.resetAt = step, now+1.1
    state.nextAt = now+(last and .75 or .34)
    return {step=step, wind=last and .18 or .12, damage=last and 9 or 5,
        range=6, gain=last and 16 or 8}
end
function Combo.confirm(state, attack)
    if attack.confirmed then return end
    attack.confirmed=true
    state.charge=math.min(100,state.charge+attack.gain)
end
return Combo
