-- ar2 esp 

local cfg = {
    on = true,
    maxDist = 1000,
    showNames = true,
    showDist = true,
    showSkel = true,
    zombies = true,
    vehicles = true,
    zombieDist = 150,
    vehDist = 500,
    skelCol = Color3.fromRGB(255,255,255),
    zCol = Color3.fromRGB(255,0,0),
    vCol = Color3.fromRGB(0,255,0),
    sz = 13,
    font = "Tamzen",
    fadeIn = 250, fadeOut = 600, minAlpha = 0.08,
    s2m = 0.28
}

local plrs = game:GetService("Players")
local rs = game:GetService("RunService")
local me = plrs.LocalPlayer
local white = Color3.fromRGB(255,255,255)

local function toScreen(p)
    local c = workspace.CurrentCamera
    if not c then return Vector2.new(0,0), false end
    return c:WorldToScreenPoint(p)
end

local function getDist(a,b)
    local dx,dy,dz = a.X-b.X, a.Y-b.Y, a.Z-b.Z
    return math.sqrt(dx*dx+dy*dy+dz*dz)
end

local function drawBone(a,b,col,op)
    if not a or not b then return end
    local p1,v1 = toScreen(a.Position)
    local p2,v2 = toScreen(b.Position)
    if v1 and v2 then
        DrawingImmediate.Line(Vector2.new(p1.X,p1.Y), Vector2.new(p2.X,p2.Y), col, op or 1, 1, 1.5)
    end
end

local function txt(pos,size,col,op,str,centered)
    DrawingImmediate.OutlinedText(pos,size,col,op,str,centered,cfg.font)
end

rs.Render:Connect(function()
    if not cfg.on then return end
    pcall(function()

    local cam = workspace.CurrentCamera
    if not cam then return end
    local ch = me.Character
    if not ch then return end
    local rp = ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Torso")
    local mpos = rp and rp.Position or cam.CFrame.Position

    if cfg.zombies then
        local zf = workspace:FindFirstChild("Zombies")
        if zf then for _,z in zf:GetChildren() do
            local h = z:FindFirstChild("HumanoidRootPart")
            if not h then continue end
            local d = getDist(h.Position,mpos)
            if d*cfg.s2m > cfg.zombieDist then continue end
            local s,v = toScreen(h.Position)
            if not v then continue end
            local m = math.floor(d*cfg.s2m)
            txt(s, cfg.sz, cfg.zCol, 1, z.Name, true)
            txt(Vector2.new(s.X, s.Y+14), cfg.sz, cfg.zCol, 1, "["..m.."m]", true)
        end end
    end

    if cfg.vehicles then
        local vf = workspace:FindFirstChild("Vehicles")
        if vf then for _,veh in vf:GetChildren() do pcall(function()
            local s = veh:FindFirstChild("VehicleSeat") or veh:FindFirstChild("DriveSeat")
            if not s then for _,c in veh:GetChildren() do
                if c.ClassName == "Part" or c.ClassName == "MeshPart" or c.ClassName == "VehicleSeat" then s = c; break end
            end end
            if not s then return end
            local d = getDist(s.Position,mpos)
            if d*cfg.s2m > cfg.vehDist then return end
            local sp,vis = toScreen(s.Position)
            if not vis then return end
            local m = math.floor(d*cfg.s2m)
            txt(sp, cfg.sz, cfg.vCol, 1, veh.Name, true)
            txt(Vector2.new(sp.X, sp.Y+14), cfg.sz, cfg.vCol, 1, "["..m.."m]", true)
        end) end end
    end

    for _,p in plrs:GetChildren() do
        if p == me then continue end
        local c; local s,_ = pcall(function() c = p.Character end)
        if not s or not c then continue end
        if not c:FindFirstChildOfClass("Humanoid") then continue end

        local root = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("LowerTorso") or c:FindFirstChild("Torso")
        if not root then continue end
        local dm = getDist(root.Position,mpos) * cfg.s2m
        if dm > cfg.maxDist then continue end

        local op = 1
        if dm > cfg.fadeIn then
            op = math.max(cfg.minAlpha, math.min(1, 1-(dm-cfg.fadeIn)/(cfg.fadeOut-cfg.fadeIn)))
        end

        local head = c:FindFirstChild("Head") or root
        local sp,vis = toScreen(head.Position)
        if not vis then continue end

        if cfg.showNames then
            local n = p.DisplayName or p.Name
            local b = DrawingImmediate.GetTextBounds(cfg.font,cfg.sz,n)
            txt(Vector2.new(sp.X-b.X/2, sp.Y-cfg.sz-4), cfg.sz, white, op, n, false)
        end

        if cfg.showDist then
            local foot = c:FindFirstChild("LeftFoot") or c:FindFirstChild("RightFoot") or c:FindFirstChild("Left Leg") or c:FindFirstChild("Right Leg") or root
            local fp,fv = toScreen(foot.Position)
            if fv then
                local t = math.floor(dm).."m"
                local tb = DrawingImmediate.GetTextBounds(cfg.font,cfg.sz,t)
                txt(Vector2.new(fp.X-tb.X/2, fp.Y+4), cfg.sz, white, op, t, false)
            end
        end

        if cfg.showSkel then
            local sc = cfg.skelCol
            if c:FindFirstChild("UpperTorso") then
                local ut,lt = c:FindFirstChild("UpperTorso"), c:FindFirstChild("LowerTorso")
                local lua,rua = c:FindFirstChild("LeftUpperArm"), c:FindFirstChild("RightUpperArm")
                local lla,rla = c:FindFirstChild("LeftLowerArm"), c:FindFirstChild("RightLowerArm")
                local lul,rul = c:FindFirstChild("LeftUpperLeg"), c:FindFirstChild("RightUpperLeg")
                local lll,rll = c:FindFirstChild("LeftLowerLeg"), c:FindFirstChild("RightLowerLeg")
                drawBone(head,ut,sc,op); drawBone(ut,lt,sc,op)
                drawBone(ut,lua,sc,op); drawBone(lua,lla,sc,op); drawBone(lla,c:FindFirstChild("LeftHand"),sc,op)
                drawBone(ut,rua,sc,op); drawBone(rua,rla,sc,op); drawBone(rla,c:FindFirstChild("RightHand"),sc,op)
                drawBone(lt,lul,sc,op); drawBone(lul,lll,sc,op); drawBone(lll,c:FindFirstChild("LeftFoot"),sc,op)
                drawBone(lt,rul,sc,op); drawBone(rul,rll,sc,op); drawBone(rll,c:FindFirstChild("RightFoot"),sc,op)
            else
                local t = c:FindFirstChild("Torso")
                drawBone(head,t,sc,op)
                drawBone(t,c:FindFirstChild("Left Arm"),sc,op); drawBone(t,c:FindFirstChild("Right Arm"),sc,op)
                drawBone(t,c:FindFirstChild("Left Leg"),sc,op); drawBone(t,c:FindFirstChild("Right Leg"),sc,op)
            end
        end
    end

    end)
end)

print("[ar2] loaded")