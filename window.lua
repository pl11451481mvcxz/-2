local StarterGui = game:GetService("StarterGui")
    StarterGui:SetCore("SendNotification", {
    Title = "窗脚本",
    Text = "欢迎使用窗脚本",
    Duration = 5,
    Button1 = "确定"
})

-- 安全加载函数
local function safeLoad(url)
    local mirrors = {
        url,
        "https://ghproxy.com/" .. url,
        "https://gh-proxy.com/" .. url,
        "https://mirror.ghproxy.com/" .. url,
    }
    for _, mirror in ipairs(mirrors) do
        local success, result = pcall(function()
            return loadstring(game:HttpGet(mirror))()
        end)
        if success then return true end
        wait(0.3)
    end
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "窗脚本",
            Text = "加载失败，链接可能已失效",
            Duration = 3,
            Button1 = "确定"
        })
    end)
    return false
end

local WindUI = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"
))()

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local rootPart = character:WaitForChild("HumanoidRootPart")
local humanoid = character:WaitForChild("Humanoid")
local camera = workspace.CurrentCamera

player.CharacterAdded:Connect(function(newChar)
    character = newChar
    rootPart = character:WaitForChild("HumanoidRootPart")
    humanoid = character:WaitForChild("Humanoid")
end)

-- 状态
local noclip = false
local infiniteJump = false
local god = false
local antiAFK = false
local frozen = false
local invisible = false
local esp = false
local espObj = {}
local aimbot = false
local aimRange = 500
local spinning = false
local spinSpeed = 10
local spinConnection = nil
local nightVision = false
local playerJoinNotify = false
local gravityValue = workspace.Gravity
local musicVolume = 100
local currentMusic = nil

-- 追踪
local trackTarget = nil
local trackConnection = nil

-- 飞行
local flyGui = nil
local nowe = false
local tpwalking = false

-- UI设置
local uiFontSize = 14
local uiFontColor = Color3.fromRGB(255, 255, 255)
local currentR = 255
local currentG = 255
local currentB = 255
local uiBackgroundId = "129429398197953"

-- 更新脚本UI背景函数
local function updateScriptUIBackground(imageId)
    pcall(function()
        local playerGui = player:WaitForChild("PlayerGui")
        for _, screenGui in ipairs(playerGui:GetChildren()) do
            if screenGui:IsA("ScreenGui") then
                for _, obj in ipairs(screenGui:GetDescendants()) do
                    if obj:IsA("ImageLabel") and obj.Name == "BackgroundImage" then
                        obj.Image = "rbxassetid://" .. imageId
                    end
                end
            end
        end
    end)
end

-- 更新脚本UI字体函数
local function updateScriptUI()
    pcall(function()
        local playerGui = player:WaitForChild("PlayerGui")
        for _, screenGui in ipairs(playerGui:GetChildren()) do
            if screenGui:IsA("ScreenGui") then
                for _, obj in ipairs(screenGui:GetDescendants()) do
                    if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                        pcall(function()
                            obj.TextSize = uiFontSize
                        end)
                        pcall(function()
                            obj.TextColor3 = uiFontColor
                        end)
                    end
                end
            end
        end
    end)
end

function getPlayerList()
    local t = {}
    for _,p in ipairs(Players:GetPlayers()) do if p ~= player then table.insert(t, p.Name) end end
    return #t > 0 and t or {"无其他玩家"}
end

function openFlyGUI()
    if flyGui then flyGui:Destroy() end
    local function restoreCharacter()
        nowe = false; tpwalking = false
        local sp = game.Players.LocalPlayer
        if sp.Character then
            for _, v in ipairs(sp.Character:GetDescendants()) do
                if v:IsA("BodyGyro") or v:IsA("BodyVelocity") or v:IsA("BodyPosition") then v:Destroy() end
            end
            local hum = sp.Character:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.PlatformStand = false
                for _, s in ipairs(Enum.HumanoidStateType:GetEnumItems()) do hum:SetStateEnabled(s, true) end
                hum:ChangeState(Enum.HumanoidStateType.RunningNoPhysics)
            end
            if sp.Character:FindFirstChild("Animate") then sp.Character.Animate.Disabled = false end
        end
    end
    local main = Instance.new("ScreenGui")
    local Frame = Instance.new("Frame")
    local up = Instance.new("TextButton")
    local down = Instance.new("TextButton")
    local onof = Instance.new("TextButton")
    local TextLabel = Instance.new("TextLabel")
    local plus = Instance.new("TextButton")
    local speed = Instance.new("TextLabel")
    local mine = Instance.new("TextButton")
    local closebutton = Instance.new("TextButton")
    local mini = Instance.new("TextButton")
    local mini2 = Instance.new("TextButton")
    main.Name = "main"; main.Parent = player:WaitForChild("PlayerGui"); main.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; main.ResetOnSpawn = false
    Frame.Parent = main; Frame.BackgroundColor3 = Color3.fromRGB(255,255,255); Frame.BorderColor3 = Color3.fromRGB(103,221,213)
    Frame.Position = UDim2.new(0.1,0,0.38,0); Frame.Size = UDim2.new(0,190,0,57)
    up.Name = "up"; up.Parent = Frame; up.BackgroundColor3 = Color3.fromRGB(255,255,255); up.Size = UDim2.new(0,44,0,28); up.Font = Enum.Font.SourceSans; up.Text = "上升"; up.TextColor3 = Color3.fromRGB(0,0,0); up.TextSize = 14
    down.Name = "down"; down.Parent = Frame; down.BackgroundColor3 = Color3.fromRGB(255,255,255); down.Position = UDim2.new(0,0,0.49,0); down.Size = UDim2.new(0,44,0,28); down.Font = Enum.Font.SourceSans; down.Text = "下降"; down.TextColor3 = Color3.fromRGB(0,0,0); down.TextSize = 14
    onof.Name = "onof"; onof.Parent = Frame; onof.BackgroundColor3 = Color3.fromRGB(255,255,255); onof.Position = UDim2.new(0.7,0,0.49,0); onof.Size = UDim2.new(0,56,0,28); onof.Font = Enum.Font.SourceSans; onof.Text = "窗飞行"; onof.TextColor3 = Color3.fromRGB(0,0,0); onof.TextSize = 14
    TextLabel.Parent = Frame; TextLabel.BackgroundColor3 = Color3.fromRGB(255,255,255); TextLabel.Position = UDim2.new(0.47,0,0,0); TextLabel.Size = UDim2.new(0,100,0,28); TextLabel.Font = Enum.Font.SourceSans; TextLabel.Text = "窗飞行"; TextLabel.TextColor3 = Color3.fromRGB(0,0,0); TextLabel.TextScaled = true; TextLabel.TextSize = 14; TextLabel.TextWrapped = true
    plus.Name = "plus"; plus.Parent = Frame; plus.BackgroundColor3 = Color3.fromRGB(255,255,255); plus.Position = UDim2.new(0.23,0,0,0); plus.Size = UDim2.new(0,45,0,28); plus.Font = Enum.Font.SourceSans; plus.Text = "+"; plus.TextColor3 = Color3.fromRGB(0,0,0); plus.TextScaled = true; plus.TextSize = 14; plus.TextWrapped = true
    speed.Name = "speed"; speed.Parent = Frame; speed.BackgroundColor3 = Color3.fromRGB(255,255,255); speed.Position = UDim2.new(0.47,0,0.49,0); speed.Size = UDim2.new(0,44,0,28); speed.Font = Enum.Font.SourceSans; speed.Text = "1"; speed.TextColor3 = Color3.fromRGB(0,0,0); speed.TextScaled = true; speed.TextSize = 14; speed.TextWrapped = true
    mine.Name = "mine"; mine.Parent = Frame; mine.BackgroundColor3 = Color3.fromRGB(255,255,255); mine.Position = UDim2.new(0.23,0,0.49,0); mine.Size = UDim2.new(0,45,0,29); mine.Font = Enum.Font.SourceSans; mine.Text = "-"; mine.TextColor3 = Color3.fromRGB(0,0,0); mine.TextScaled = true; mine.TextSize = 14; mine.TextWrapped = true
    closebutton.Name = "Close"; closebutton.Parent = Frame; closebutton.BackgroundColor3 = Color3.fromRGB(255,255,255); closebutton.Font = "SourceSans"; closebutton.Size = UDim2.new(0,45,0,28); closebutton.Text = "x"; closebutton.TextSize = 30; closebutton.Position = UDim2.new(0,0,-1,27)
    mini.Name = "minimize"; mini.Parent = Frame; mini.BackgroundColor3 = Color3.fromRGB(255,255,255); mini.Font = "SourceSans"; mini.Size = UDim2.new(0,45,0,28); mini.Text = "-"; mini.TextSize = 40; mini.Position = UDim2.new(0,44,-1,27)
    mini2.Name = "minimize2"; mini2.Parent = Frame; mini2.BackgroundColor3 = Color3.fromRGB(255,255,255); mini2.Font = "SourceSans"; mini2.Size = UDim2.new(0,45,0,28); mini2.Text = "+"; mini2.TextSize = 40; mini2.Position = UDim2.new(0,44,-1,57); mini2.Visible = false
    local speeds = 1; Frame.Active = true; Frame.Draggable = true
    onof.MouseButton1Down:connect(function()
        if nowe then restoreCharacter(); return end
        if not player.Character then return end
        nowe = true; tpwalking = true
        for i = 1, speeds do spawn(function() local hb = RunService.Heartbeat; while tpwalking and hb:Wait() and player.Character do local chr = player.Character; local hum = chr and chr:FindFirstChildWhichIsA("Humanoid"); if hum and hum.MoveDirection.Magnitude > 0 then chr:TranslateBy(hum.MoveDirection) end end end) end
        if player.Character then
            if player.Character:FindFirstChild("Animate") then player.Character.Animate.Disabled = true end
            local hum = player.Character:FindFirstChildOfClass("Humanoid")
            if hum then for _, s in ipairs(Enum.HumanoidStateType:GetEnumItems()) do hum:SetStateEnabled(s, false) end; hum:ChangeState(Enum.HumanoidStateType.Swimming) end
        end
        if player.Character then
            local hum = player.Character:FindFirstChildOfClass("Humanoid")
            local torso = hum and hum.RigType == Enum.HumanoidRigType.R6 and player.Character:FindFirstChild("Torso") or (hum and player.Character:FindFirstChild("UpperTorso"))
            if hum and torso then
                local ctrl = {f=0,b=0,l=0,r=0}; local lastctrl = {f=0,b=0,l=0,r=0}; local maxspeed = 50; local spd = 0
                local bg = Instance.new("BodyGyro", torso); bg.P = 9e4; bg.maxTorque = Vector3.new(9e9,9e9,9e9); bg.cframe = torso.CFrame
                local bv = Instance.new("BodyVelocity", torso); bv.velocity = Vector3.new(0,0.1,0); bv.maxForce = Vector3.new(9e9,9e9,9e9)
                if nowe then hum.PlatformStand = true end
                while nowe and player.Character and hum and hum.Health > 0 do wait()
                    if ctrl.l+ctrl.r~=0 or ctrl.f+ctrl.b~=0 then spd=spd+0.5+(spd/maxspeed); if spd>maxspeed then spd=maxspeed end
                    elseif spd~=0 then spd=spd-1; if spd<0 then spd=0 end end
                    if (ctrl.l+ctrl.r)~=0 or (ctrl.f+ctrl.b)~=0 then bv.velocity = ((camera.CFrame.LookVector*(ctrl.f+ctrl.b))+((camera.CFrame*CFrame.new(ctrl.l+ctrl.r,(ctrl.f+ctrl.b)*0.2,0).p)-camera.CFrame.p))*spd; lastctrl={f=ctrl.f,b=ctrl.b,l=ctrl.l,r=ctrl.r}
                    elseif spd~=0 then bv.velocity = ((camera.CFrame.LookVector*(lastctrl.f+lastctrl.b))+((camera.CFrame*CFrame.new(lastctrl.l+lastctrl.r,(lastctrl.f+lastctrl.b)*0.2,0).p)-camera.CFrame.p))*spd
                    else bv.velocity=Vector3.new(0,0,0) end
                    bg.cframe = camera.CFrame*CFrame.Angles(-math.rad((ctrl.f+ctrl.b)*50*spd/maxspeed),0,0)
                end
                bg:Destroy(); bv:Destroy()
            end
        end
    end)
    local tis; up.MouseButton1Down:connect(function() tis = RunService.Heartbeat:Connect(function() local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart"); if hrp then hrp.CFrame = hrp.CFrame * CFrame.new(0,1,0) end end) end)
    up.MouseLeave:connect(function() if tis then tis:Disconnect(); tis=nil end end); up.MouseButton1Up:connect(function() if tis then tis:Disconnect(); tis=nil end end)
    local dis; down.MouseButton1Down:connect(function() dis = RunService.Heartbeat:Connect(function() local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart"); if hrp then hrp.CFrame = hrp.CFrame * CFrame.new(0,-1,0) end end) end)
    down.MouseLeave:connect(function() if dis then dis:Disconnect(); dis=nil end end); down.MouseButton1Up:connect(function() if dis then dis:Disconnect(); dis=nil end end)
    plus.MouseButton1Down:connect(function() speeds=speeds+1; speed.Text=speeds; if nowe then tpwalking=false; for i=1,speeds do spawn(function() local hb=RunService.Heartbeat; tpwalking=true; while tpwalking and hb:Wait() and player.Character do local chr=player.Character; local hum=chr and chr:FindFirstChildWhichIsA("Humanoid"); if hum and hum.MoveDirection.Magnitude>0 then chr:TranslateBy(hum.MoveDirection) end end end) end end end)
    mine.MouseButton1Down:connect(function() if speeds==1 then speed.Text='不能小于1'; wait(1); speed.Text=speeds else speeds=speeds-1; speed.Text=speeds; if nowe then tpwalking=false; for i=1,speeds do spawn(function() local hb=RunService.Heartbeat; tpwalking=true; while tpwalking and hb:Wait() and player.Character do local chr=player.Character; local hum=chr and chr:FindFirstChildWhichIsA("Humanoid"); if hum and hum.MoveDirection.Magnitude>0 then chr:TranslateBy(hum.MoveDirection) end end end) end end end end)
    closebutton.MouseButton1Click:Connect(function() restoreCharacter(); main:Destroy() end)
    mini.MouseButton1Click:Connect(function() up.Visible=false;down.Visible=false;onof.Visible=false;plus.Visible=false;speed.Visible=false;mine.Visible=false;mini.Visible=false;mini2.Visible=true; Frame.BackgroundTransparency=1; closebutton.Position=UDim2.new(0,0,-1,57) end)
    mini2.MouseButton1Click:Connect(function() up.Visible=true;down.Visible=true;onof.Visible=true;plus.Visible=true;speed.Visible=true;mine.Visible=true;mini.Visible=true;mini2.Visible=false; Frame.BackgroundTransparency=0; closebutton.Position=UDim2.new(0,0,-1,27) end)
    flyGui = main
end

-- 功能函数
function enNoclip() noclip=true;spawn(function() while noclip do RunService.Stepped:Wait();if character then for _,v in ipairs(character:GetDescendants())do if v:IsA("BasePart")then v.CanCollide=false end end end end end)end
function disNoclip() noclip=false end
function enGod() god=true;spawn(function() while god do wait();if humanoid and humanoid.Health>0 then humanoid.Health=humanoid.MaxHealth end end end)end
function disGod() god=false end
function enIJ() infiniteJump=true;UserInputService.JumpRequest:Connect(function() if infiniteJump and humanoid then humanoid:ChangeState(Enum.HumanoidStateType.Jumping)end end)end
function disIJ() infiniteJump=false end
function enFrozen() frozen=true;if rootPart then rootPart.Anchored=true end end
function disFrozen() frozen=false;if rootPart then rootPart.Anchored=false end end
function setWS(s) if humanoid then humanoid.WalkSpeed=s end end
function enESP() esp=true;for _,p in ipairs(Players:GetPlayers())do if p~=player and p.Character then local h=Instance.new("Highlight");h.FillColor=Color3.fromRGB(255,0,0);h.FillTransparency=0.5;h.Parent=p.Character;espObj[p]=h end end end
function disESP() esp=false;for _,v in pairs(espObj)do if v then v:Destroy()end end;espObj={}end
function enAFK() antiAFK=true;spawn(function() while antiAFK do VirtualInputManager:SendMouseMoveEvent(1,0,true,game,false);wait(0.1);VirtualInputManager:SendMouseMoveEvent(-1,0,true,game,false)end end)end
function disAFK() antiAFK=false end
function enInvisible() invisible=true;if character then for _,v in ipairs(character:GetDescendants())do if v:IsA("BasePart")then v.Transparency=1 end end end end
function disInvisible() invisible=false;if character then for _,v in ipairs(character:GetDescendants())do if v:IsA("BasePart")then v.Transparency=0 end end end end
function suicide() if character and humanoid then humanoid.Health=0 end end
function killAll() for _,p in ipairs(Players:GetPlayers())do if p~=player and p.Character then local h=p.Character:FindFirstChild("Humanoid");if h and h.Health>0 then h:TakeDamage(h.MaxHealth)end end end end
function rejoin() TeleportService:Teleport(game.PlaceId,player)end
function leave() game:Shutdown()end
function closeScript() if flyGui then nowe=false;tpwalking=false;flyGui:Destroy()end;disNoclip();disIJ();disGod();disFrozen();disESP();disAFK();disSpin();disNV();disPJN();stopTrack();if Window then Window:Destroy()end end
function enAimbot() aimbot=true;spawn(function() while aimbot do wait();local cl,cd=nil,aimRange;for _,p in ipairs(Players:GetPlayers())do if p~=player and p.Character then local hd=p.Character:FindFirstChild("Head");local hu=p.Character:FindFirstChild("Humanoid");if hd and hu and hu.Health>0 then local sp,on=camera:WorldToViewportPoint(hd.Position);if on then local mp=UserInputService:GetMouseLocation();local d=(Vector2.new(sp.X,sp.Y)-mp).Magnitude;if d<cd then cd=d;cl=hd end end end end end;if cl then camera.CFrame=CFrame.new(camera.CFrame.Position,cl.Position)end end end)end
function disAimbot() aimbot=false end
function enSpin() spinning=true;spinConnection=RunService.Heartbeat:Connect(function() if rootPart then rootPart.CFrame=rootPart.CFrame*CFrame.Angles(0,math.rad(spinSpeed),0) end end)end
function disSpin() spinning=false;if spinConnection then spinConnection:Disconnect();spinConnection=nil end end
function setSpinSpeed(v) spinSpeed=v;if spinning then disSpin();enSpin() end end
function enNV() nightVision=true;game:GetService("Lighting").Brightness=2;game:GetService("Lighting").ClockTime=14 end
function disNV() nightVision=false;game:GetService("Lighting").Brightness=1 end
function enPJN() playerJoinNotify=true;Players.PlayerAdded:Connect(function(p) if playerJoinNotify then StarterGui:SetCore("SendNotification",{Title="窗脚本",Text=p.Name.." 加入了服务器",Duration=3,Button1="确定"})end end)end
function disPJN() playerJoinNotify=false end
function setGravity(v) workspace.Gravity=v;gravityValue=v end
function setMusicVolume(v) 
    musicVolume = v
    if currentMusic then 
        currentMusic.Volume = v / 100
    end
end

-- 追踪
function startTrack(name)
    stopTrack()
    for _,p in ipairs(Players:GetPlayers()) do if p.Name==name and p~=player and p.Character then trackTarget=p;break end end
    if not trackTarget then return end
    trackConnection=RunService.Heartbeat:Connect(function()
        if not trackTarget or not trackTarget.Character then stopTrack();return end
        local tr=trackTarget.Character:FindFirstChild("HumanoidRootPart")
        local mr=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if tr and mr then mr.CFrame=tr.CFrame*CFrame.new(0,0,5) end
    end)
end
function stopTrack() trackTarget=nil;if trackConnection then trackConnection:Disconnect();trackConnection=nil end end

-- 甩飞
function flingOne(name)
    for _,p in ipairs(Players:GetPlayers()) do
        if p.Name==name and p~=player and p.Character then
            local tr=p.Character:FindFirstChild("HumanoidRootPart")
            if tr then
                local old=tr.CFrame
                for i=1,5 do tr.CFrame=tr.CFrame+Vector3.new(0,5000,0);wait()end
                tr.CFrame=old+Vector3.new(math.random(-200,200),math.random(500,2000),math.random(-200,200))
            end
            break
        end
    end
end

local musicData={}
local musicFile="chuang_music.json"
pcall(function() musicData=HttpService:JSONDecode(readfile(musicFile)) end)

-- UI
local Window=WindUI:CreateWindow({Title="窗脚本",Icon="zap",Theme="Indigo",KeySystem={Key={"何意味"},SaveKey=true}})

-- 设置UI背景图片
spawn(function()
    wait(0.5)
    pcall(function()
        local playerGui = player:WaitForChild("PlayerGui")
        local uiContainer = playerGui:FindFirstChild("WindUI") or playerGui:FindFirstChild("ScreenGui")
        if uiContainer then
            for _, child in ipairs(uiContainer:GetDescendants()) do
                if child:IsA("Frame") then
                    如果child.Size==UDim2.new(1,0,1,0) 或子级：getattribute("主背景") 然后
                        当地的bgImage=Instance.new("ImageLabel")
bgImage.Name="BackgroundImage"
bgImage.Image="rbxassetid://"..ui BackgroundId
bgImage.Size=UDim2.new(1,0,1,0)
bgImage.Position=UDim2.new(0,0,0,0)
bgImage.BackgroundTransparency=1
bgImage.ZIndex=0
bgImage.Parent=child
                        打破
                    结束
                结束
            结束
        结束
    结束)
结束)

当地的通知标签=窗口：标签({Title="公告"，图标="扩音器"})
NoticeTab：按钮({Title="下载"，Callback=功能()结束})
NoticeTab：按钮({Title="脚本是让AI写的"，Callback=功能()结束})
NoticeTab：按钮({Title="脚本完全免费"，Callback=功能()结束})
NoticeTab：按钮({Title="注入器: "..(识别执行者和identify executor()或 "未知")，回调=功能()结束})
NoticeTab：按钮({Title="用户名: "..player.name，回叫=功能()结束})

当地的GeneralTab=窗口：Tab({Title="通用"，图标="用户"})
GeneralTab：按钮({Title="窗飞行"，Callback=功能()openFlyGUI()结束})
GeneralTab：切换({Title="穿墙"，Value=假的，Callback=功能(s)如果s然后enNClip()其他disNClip()结束 结束})
GeneralTab:Slider({Title="走路速度"，值={Min=16，最大值=500，默认值=16}，步骤=5，Callback=功能(v)setWS(v)结束})
GeneralTab：切换({Title="无限跳"，Value=假的，Callback=功能(s)如果s然后enIJ()其他disIJ()结束 结束})
GeneralTab：切换({Title="无法移动"，Value=假的，Callback=功能(s)如果s然后enFrozen()其他解冻()结束 结束})
GeneralTab：切换({Title="无敌"，Value=假的，Callback=功能(s)如果s然后enGod()其他disGod()结束 结束})
GeneralTab：切换({Title="隐身"，Value=假的，Callback=功能(s)如果s然后enInvisible()其他disInvisible()结束 结束})
GeneralTab：切换({Title="ESP透视"，Value=假的，Callback=功能(s)如果s然后enESP()其他disESP()结束 结束})
GeneralTab：按钮({Title="击杀所有人"，Callback=功能()killall()结束})
GeneralTab：按钮({Title="自杀"，Callback=功能()自杀()结束})
GeneralTab：按钮({Title="人物螺旋上天"，Callback=功能()loadstring(游戏：HttpGet("https://pastefy.app/xV1T3PAi/raw"))()结束})
GeneralTab：按钮({Title="踏空行走"，Callback=功能()loadstring(游戏：HttpGet('https://raw.githubusercontent.com/GhostPlayer352/Test4/main/Float'))()结束})
GeneralTab：按钮({Title="静默甩飞所有人"，Callback=功能()安全加载("https://pastebin.com/raw/zqyDSUWX")结束})
GeneralTab：按钮({Title="铁拳甩飞"，Callback=功能()安全加载("https://raw.githubusercontent.com/0Ben1/fe/main/obf_rf6iQURzu1fqrytcnLBAvW34C9N55kS9g9G3CKz086rC47M6632sEd4ZZYB0AYgV.lua.txt")结束})
GeneralTab：按钮({Title="FPS(变流畅)"，Callback=功能()安全加载("https://raw.githubusercontent.com/gclich/FPS-X-GUI/main/FPS_X.lua")结束})
GeneralTab：按钮({Title="获取管理员"，Callback=功能()安全加载("https://pastebin.com/raw/sZpgTVas")结束})
GeneralTab：按钮({Title="死亡笔记"，Callback=功能()安全加载("https://raw.githubusercontent.com/dingding123hhh/tt/main/%E6%AD%BB%E4%BA%A1%E7%AC%94%E8%AE%B0%20(1).txt")结束})
GeneralTab：按钮({Title="飞车"，Callback=功能()安全加载("https://raw.githubusercontent.com/dingding123hhh/vb/main/%E9%A3%9E%E8%BD%A6.lua")结束})
GeneralTab：按钮({Title="r15无敌少侠飞行脚本"，Callback=功能()安全加载("https://raw.githubusercontent.com/396abc/Script/refs/heads/main/MobileFly.lua")结束})
GeneralTab：按钮({Title="r6无敌少侠飞行脚本"，Callback=功能()安全加载("https://rawscripts.net/raw/Universal-Script-Invincible-Mark-42041")结束})
GeneralTab：按钮({Title="r6鹿管脚本"，Callback=功能()安全加载("https://pastefy.app/wa3v2Vgm/raw")结束})
GeneralTab：按钮({Title="R15鹿管脚本"，Callback=功能()安全加载("https://pastefy.app/YZoglOyJ/raw")结束})
GeneralTab：按钮({Title="祖国人"，Callback=功能()安全加载("https://raw.githubusercontent.com/kongbaNB/-/refs/heads/main/%E7%A5%96%E5%9B%BD%E4%BA%BA%E6%B1%89%E5%8C%96")结束})
GeneralTab：切换({Title="旋转"，Value=假的，Callback=功能(s)如果s然后enSpin()其他disSpin()结束 结束})
GeneralTab:Slider({Title="旋转速度"，值={Min=1，最大值=50，默认值=10}，步骤=1，Callback=功能(v)setSpinSpeed(v)结束})
GeneralTab：切换({Title="夜视"，Value=假的，Callback=功能(s)如果s然后enNV()其他disNV()结束 结束})
GeneralTab：切换({Title="玩家进入通知"，Value=假的，Callback=功能(s)如果s然后enPJN()其他disPJN()结束 结束})
GeneralTab:Slider({Title="重力设置"，值={Min=0，最大值=500，默认值=重力值}，步长=10，Callback=功能(v)设置重力(v)结束})
GeneralTab:Slider({Title="自瞄范围"，值={Min=100，最大值=1000，默认值=500}，步骤=50，Callback=功能(v)目标范围=v结束})
GeneralTab:Toggle({Title="自瞄",Value=false,Callback=function(s)if s then enAimbot()else disAimbot()end end})
GeneralTab:Toggle({Title="反挂机",Value=false,Callback=function(s)if s then enAFK()else disAFK()end end})
GeneralTab:Button({Title="重新加入",Callback=function()rejoin()end})
GeneralTab:Button({Title="离开游戏",Callback=function()leave()end})
GeneralTab:Button({Title="关闭脚本",Callback=function()closeScript()end})

-- 甩飞标签
local FlingTab=Window:Tab({Title="甩飞",Icon="zap"})
local flingDropdown=FlingTab:Dropdown({Title="选择玩家",Values=getPlayerList(),Value="",Callback=function(v)end})
FlingTab:Button({Title="甩飞一次",Callback=function()local v=flingDropdown.Value;if v and v~=""and v~="无其他玩家"then flingOne(v)end end})
FlingTab:Button({Title="刷新列表",Callback=function()flingDropdown:Refresh(getPlayerList())end})

-- 追踪类标签
local TrackingTab=Window:Tab({Title="追踪类",Icon="crosshair"})
local trackDropdown=TrackingTab:Dropdown({Title="追踪玩家",Values=getPlayerList(),Value="",Callback=function(v)if v~=""then startTrack(v)end end})
TrackingTab:Button({Title="停止追踪",Callback=function()stopTrack()end})
TrackingTab:Button({Title="刷新列表",Callback=function()trackDropdown:Refresh(getPlayerList())end})

-- 转圈功能
local circling = false
local circleTarget = nil
local circleConnection = nil
local circleDropdown = TrackingTab:Dropdown({Title="选择转圈目标",Values=getPlayerList(),Value="",Callback=function(v)end})
TrackingTab:Toggle({Title="转圈",Value=false,Callback=function(s)
    circling = s
    if s then
        local targetName = circleDropdown.Value
        if targetName and targetName ~= "" and targetName ~= "无其他玩家" then
            for _, p in ipairs(Players:GetPlayers()) do
                if p.Name == targetName and p ~= player then
                    circleTarget = p
                    break
                end
            结束
"255"
当地的角度=
结束
circleConnection=RunService.Heartbeat:Connect(功能()
如果不circleTarget或不circleTarget。字符然后
如果circleConnection然后circleConnection：断开连接()结束
                返回
            结束
当地的TR=circleTarget。字符：FindFirstChild("HumanoidRootPart")"HumanoidRootPart")"HumanoidRootPart")"HumanoidRootPart")
当地的Mr=player.Character和player.Character:FindFirstChild("HumanoidRootPart")"HumanoidRootPart")"HumanoidRootPart")"HumanoidRootPart")
            如果TR和先生然后
角度=角度+0.050.050.050.05
先生。cframe=cframe.New(tr.Position+Vector3.new(Math.Cos(角度)*5，0，Math.sin(角度)*5)，tr.位置)5，0，Math.Sin(角度)*5)，tr.位置)5，0，Math.Sin(角度)*5)，tr.位置)5, 0，Math.sin(角度)*5)，tr.Position)
            结束
        结束)
    其他
circleTarget=零
如果circleConnection然后circleConnection:Disconnect()；circleConnection=零结束
    结束
结束})
TrackingTab：按钮({Title="刷新转圈列表"，回调=功能()circleDropdown:Refresh(getPlayerList())结束})"刷新转圈列表"，回调=功能()circleDropdown:Refresh(getPlayerList())结束})"刷新转圈列表"，回调=功能()circleDropdown:Refresh(getPlayerList())结束})"刷新转圈列表"，回调=功能()circleDropdown:Refresh(getPlayerList())结束})
TrackingTab：按钮({title="天下布武"，回调=功能()安全加载("https://raw.githubusercontent.com/cytj777i/Deliver-through-the-wall-perspective/main/%E5%A4%A9%E4%B8%8B%E5%B8%83%E6%AD%A6")掖})"天下布武"，回调=功能(")安全加载("https://raw.githubusercontent.com/cytj777i/Deliver-through-the-wall-perspective/main/%E5%A4%A9%E4%B8%8B%E5%B8%83%E6%AD%A6")"天下布武"，回调=功能()安全加载("https://raw.githubusercontent.com/cytj777i/Deliver-through-the-wall-perspective/main/%E5%A4%A9%E4%B8%8B%E5%B8%83%E6%AD%A6")捆绑})"天下布武"，回调=功能()安全加载("https://raw.githubusercontent.com/cytj777i/Deliver-through-the-wall-perspective/main/%E5%A4%A9%E4%B8%8B%E5%B8%83%E6%AD%A6")结束})

-- 自动翻译/无头断腿标签
当地的TranslateTab=窗口：选项卡({Title="自动翻译/无头断腿"，图标="地球仪"})"自动翻译/无头断腿"，图标="地球仪"})"自动翻译/无头断腿"，图标="地球仪"})"自动翻译/无头断腿"，图标="地球仪"})
TranslateTab：按钮({Title="全自动翻译"，回调=功能()"全自动翻译"，回调=功能()"全自动翻译"，回调=功能()"全自动翻译"，回调=功能()
当地的TX="TX脚本""TX脚本""TX脚本""TX脚本"
脚本="全自动翻译""全自动翻译""全自动翻译""全自动翻译"
安全加载(“https://raw.githubusercontent.com/JsYb666/Item/refs/heads/main/Auto-language”)"https://raw.githubusercontent.com/JsYb666/Item/refs/heads/main/Auto-language")"https://raw.githubusercontent.com/JsYb666/Item/refs/heads/main/Auto-language")
结束})
TranslateTab：按钮({Title="无头断腿"，回调=功能()负载串(游戏：HttpGet("https://rawscripts.net/raw/Universal-Script-Permanent-Headless-And-korblox-Script-4140"))()结束})"无端断腿"，回调=功能()负载串(游戏：HttpGet("https://rawscripts.net/raw/Universal-Script-Permanent-Headless-And-korblox-Script-4140"))()结束})"无头断腿"，回调=功能()负载串(游戏：HttpGet("https://rawscripts.net/raw/Universal-Script-Permanent-Headless-And-korblox-Script-4140"))()结束})"无头断腿"，回调=功能()负载串(游戏：HttpGet("https://rawscripts.net/raw/Universal-Script-Permanent-Headless-And-korblox-Script-4140"))()结束})

--UI设置标签
当地的UISettingsTab=窗口：选项卡({Title="UI设置"，图标="设置"})"UI设置"，图标="设置"})"UI设置"，图标="设置"})"UI设置"，图标="设置"})
当地的themeDropdown=UISettings选项卡：下拉列表({Title="选择UI主题颜色"，值={"红色"，"蓝色"，"绿色"，"紫色"，"橙色"，"白色"，"粉色"，"黄色"，"青色"，"黑色"}，值="紫色"，回调=功能(v)"选择UI主题颜色"，值={"红色"，"蓝色"，"绿色"，"紫色"，"橙色"，"白色"，"粉色"，"黄色"，"青色"，"黑色"}，值="紫色"，回调=功能(v)"选择UI主题颜色"，值={"红色"，"蓝色"，"绿色"，"紫色"，"橙色"，"白色"，"粉色"，"黄色"，"青色"，"黑色"}，值="紫色"，回调=功能(v)"选择UI主题颜色"，值={"红色","蓝色","绿色","紫色","橙色","白色","粉色","黄色","青色","黑色"}，值="紫色"，回调=功能(v)
当地的颜色={
喷油器"橙色"255165，B=["红色"]={R=255，G=0，B=0}，]={R=255，G=0，B=0},"橙色"255165，B=["红色"]={R=255，G=0，B=0}，]={R=255，G=0，B=0},"橙色"255165，B=["红色"]={R=255，G=0，B=0}，]={R=255，G=0，B=0},"橙色"255165，B=["红色"]={R=255，G=0，B=0}，]={R=255，G=0，B=0},
["蓝色"]={R=0，G=0，B=255},"蓝色"]={R=0，G=0，B=255},"蓝色"]={R=0，G=0，B=255},"蓝色"]={R=0，G=0，B=255},
"橙色""绿色"]={R=0，G=255，B=0},"绿色"]={R=0，G=255，B=0},"绿色"]={R=0，G=255，B=0},"绿色"]={R=0，G=255，B=0},
["紫色"]={R=128，G=0，B=128},"紫色"]={R=128，G=0，B=128},"紫色"]={R=128，G=0，B=128},"紫色"]={R=128，G=0，B=128},
["橙色"]={R=255，G=165，B=0},"橙色"]={R=255，G=165，B=0},"橙色"]={R=255，G=165，B=0},"橙色"]={R=255，G=165，B=0},
["白色"]={R=255，G=255，B=255}，"白色"]={R=当地的，G=，B=255255}，"白色"]={R=255，G=255，B=255}，"白色"]={R=255，G=255，B=255},"白色"]={R=255，G=255，B=255}，"白色"]={R=当地的，G=，B=255255}，"白色"]={R=255，G=255，B=255}，"白色"]={R=255，G=255，B=255},"白色"]={R=255，G=255，B=255}，"白色"]={R=当地的，G=，B=255255}，"白色"]={R=255，G=255，B=255}，"白色"]={R=255，G=255，B=255},"白色"]={R=255，G=255，B=255}，"白色"]={R=当地的，G=，B=255255}，"白色"]={R=255，G=255，B=255}，"白色"]={R=255，G=255，B=255},
["粉色"]={R=255，G=192，B=203}，"粉色"]={R=255，G=192，B=203}，"粉色"]={R=255，G=192，B=203}，" "]={R=255，G=192，B=203}，"粉色"]={R=255，G=192，B=203}，"粉色"]={R=255，G=192，B=203}，"粉色"]={R=255，G=192，B=203}，"粉色"]={R=255，G=192，B=203}，"粉色"]={R=255，G=192，B=203}，
["黄色"]={R=255，G=255，B=0}，"黄色"]={R=255，G=255，B=0}，"黄色"]={R=255，G=255，B=0}，"黄色"]={R=255，G=255，B=0}，"黄色"]={R=255，G=255，B=0}，"黄色"]={R=255，G=255，B=0}，"黄色"]={R=255，G=255，B=0}，"黄色"]={R=255，G=255，B=0}，"黄色"]={R=255，G=255，B=0}，"黄色"]={R=255，G=255，B=0}，"黄色"]={R=255，G=255，B=0},"黄色"]={R=255，G=255，B=0}，"黄色"]={R=255，G=255，B=0}，"黄色"]={R=255，G=255，B=0}，"黄色"]={R=255，G=255，B=0}，"黄色"]={R=255，G=255，B=0},"黄色"]={R=255，G=255，B=0}，"黄色"]={R=255，G=255，B=0}，"黄色"]={R=255，G=255，B=0}，"黄色"]={R=255，G=255，B=0}，"黄色"]={R=255，G=255，B=0}，"黄色"]={R=255，G=255，B=0}，"黄色"]={R=255，G=255，B=0}，"黄色"]={R=255，G=255，B=0},"黄色"]={R=255，G=255，B=0}，"黄色"]={R=255，G=255，B=0}，"黄色"]={R=255，G=255，B=0}，"黄色"]={R=255，G=255，B=0}，"黄色"]={R=255，G=255，B=0}，"黄色"]={R=255，G=255，B=0},
["青色"]={R=0，G=255，B=255}，"青色"]={R=0，G=255，B=255}，" "]={R=0，G=255，B=255}，" "]={R=0，G=255，B=255}，" "]={R=0，G=255，B=255}，" "]={R=0，G=255，B=255}，" "]={R=0，G=255，B=255}，" "]={R=0，G=255，B=255}，"青色"]={R=0，G=255，B=255}，" "]={R=0，G=255，B=255}，" "]={R=0，G=255，B=255}，" "]={R=0，G=255，B=255}，" "]={R=0，G=255，B=255}，" "]={R=0，G=255，B=255}，" "]={R=0，G=255，B=255}，" "]={R=0，G=255，B=255}，"青色"]={R=0，G=255，B=255},"青色"]={R=0，G=255，B=255}，" "]={R=0，G=255，B=255}，"青色"]={R=0，G=255，B=255}，" "]={R=0，G=255，B=255}，" "]={R=0，G=255，B=255}，"青色"]={R=0，G=255，B=255}，" "]={R=0，G=255，B=255}，"-0青色"]={R=0，G=255，B=255}，"青色"]={R=0，G=255，B=255}，" "]={R=0，G=255，B=255}，" "]={R=0，G=255，B=255}，"青色"]={R=0，G=255，B=255},"青色"]={R=0，G=255，B=255}，"青色"]={R=0，G=255，B=255}，"青色"]={R=0，G=255，B=255}，" "]={R=0，G=255，B=255}，"青色"]={R=0，G=255，B=255}，"青色"]={R=0，G=255，B=255}，"青色"]={R=0，G=255，B=255}，" "]={R=0，G=255，B=255}，" "]={R=0，G=255，B=255}，"青色"]={R=0，G=255，B=255},"青色"]={R=0，G=255，B=255}，"青色"]={R=0，G=255，B=255}，"青色"]={R=0，G=255，B=255}，"青色"]={R=0，G=255，B=255}，"青色"]={R=0，G=255，B=255}，" "]={R=0，G=255，B=255}，"青色"]={R=0，G=255，B=255},
["黑色"]={R=0，G=0，B=0}，"黑色"]={R=0，G=0，B=0}，"黑色"]={R=0，G=0，B=0}，"黑色"]={R=0，G=0，B=0}，"黑色"]={R=0，G=0，B=0}，" "]={R=0，G=0，B=0}，"黑色"]={R=0，G=0，B=0}，" "]={R=0，G=0，B=0}，" "]={R=0，G=0，B=0}，" "]={R=0，G=0，B=0}，"黑色"]={R=0，G=0，B=0},"黑色"]={R=0，G=0，B=0}，"黑色"]={R=0，G=0，B=0}，"黑色"]={R=0，G=0，B=0}，" "]={R=0，G=0，B=0},"-1黑色"]={R=0，G=0，B=0}，"黑色"]={R=0，G=0，B=0}，" "]={R=0，G=0，B=0}，" "]={R=0，G=0，B=0}，"黑色"]={R=0，G=0，B=0},"黑色"]={R=0，G=0，B=0}，"黑色"]={R=0，G=0，B=0}，"黑色"]={R=0，G=0，B=0}，"黑色"]={R=0，G=0，B=0}，"黑色"]={R=0，G=0，B=0}，"黑色"]={R=0，G=0，B=0}，" "]={R=0，G=0，B=0}，" "]={R=0，G=0，B=0}，" "]={R=0，G=0，B=0}，"黑色"]={R=0，G=0，B=0},"黑色"]={R=0，G=0，B=0}，"黑色"]={R=0，G=0，B=0}，"黑色"]={R=0，G=0，B=0}，"黑色"]={R=0，G=0，B=0}，"黑色"]={R=0，G=0，B=0}，" "]={R=0，G=0，B=0}，"黑色"]={R=0，G=0，B=0},
    }
局部c=颜色[v]或{R=255，G=255，B=255}局部c=颜色[v]或{R=255，G=255，B=255}255，G=255，B=255}当地的C=颜色[v]或{R=255，G=255，B=255}255，G=255，B=255}局部c=颜色[v]或{R=255，G=255，B=255}255，G=255，B=255}当地的C=颜色[v]或{R=255，G=255，B=255}255，G=255，B=255}局部c=颜色[v]或{R=255，G=255，B=255}255，G=255，B=255}当地的C=颜色[v]或{R=255，G=255，B=255}255，G=255，B=255}局部c=颜色[v]或{R=255，G=255，B=255}255，G=255，B=255}当地的C=颜色[v]或{R=255，G=255，B=255}
电流R=C.R；电流G=c.G；电流B=c.B
uiFontColor=Color3。FromRGB(currentR，currentG，currentB)
updateScriptUI()
结束})})
UISettings选项卡：滑块({Title="字体大小"，value={Min=8，Max=30，Default=14}，Step=1，回调=函数(v)uiFontSize=v；updateScriptUI()结束})"字体大小"，value={Min=8，Max=30，Default=14}，Step=1，回调=函数(v)uiFontSize=v；updateScriptUI()结束})"字体大小"，value={Min=8，Max=30，Default=14}，Step=1，回调=函数(v)uiFontSize=v；updateScriptUI()结束})"字体大小"，value={Min=8，Max=30，Default=14}，Step=1，回调=功能(v)uiFontSize=v；updateScriptUI()结束})"字体大小"，value={Min=8，Max=30，Default=14}，Step=1，回调=函数(v)uiFontSize=v；updateScriptUI()结束})"字体大小"，value={Min=8，Max=30，Default=14}，Step=1，回调="字体大小"，value={Min=8，Max=30，Default=14}，Step=1，回调=函数(v)uiFontSize=v；updateScriptUI()结束})"字体大小"，value={Min=8，Max=30，Default=14}，Step=1，回调=函数(v)uiFontSize=v；updateScriptUI()结束})"字体大小"，value={Min=8，Max=30，Default=14}，Step=1，回调=函数(v)uiFontSize=v；updateScriptUI()结束})"字体大小"，value={Min=8，Max=30，Default=14}，Step=1，回调=功能(v)uiFontSize=v；updateScriptUI()结束})"字体大小"，value={Min=8，Max=30，Default=14}，Step=1，回调=函数(v)uiFontSize=v；updateScriptUI()结束})"字体大小"，value={Min=8，Max=30，Default=14}，Step=1，回调=函数(v)uiFontSize=v；updateScriptUI()结束})函数(v)uiFontSize=v；updateScriptUI()结束})"字体大小"，value={Min=8，Max=30，Default=14}，Step=1，回调=函数(v)uiFontSize=v；updateScriptUI()结束})"字体大小"，value={Min=8，Max=30，Default=14}，Step=1，回调=功能(v)uiFontSize=v；updateScriptUI()结束})，value={Min=8，Max=30，Default=14}，Step=1，回调=函数(v)uiFontSize=v；updateScriptUI()结束})"字体大小",Value={Min=8,Max=30,Default=14},Step=1，Callback=功能(v)uiFontSize=v；updateScriptUI()结束})
本地r输入=uisettingstab：入口({title="字体颜色(R)"，值="255"，占位符="0-255"，回调=功能(v)rInput=UISettingsTab：输入({Title="字体颜色(R)"，值="255"，占位符="0-255"，回调=功能(v)"字体颜色(R)"，值="255"，占位符="0-255"，回调=功能(v)rInput=UISettingsTab：输入({Title="字体颜色(R)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(R)"，值="255"，占位符="0-255"，回调=功能(v)rInput=UISettingsTab：输入({Title="字体颜色(R)"，Value="255"，Placeholder="0-255"，Callback=功能(v)"字体颜色(R)"，值="255"，占位符="0-255"，回调=功能(v)rInput=UISettingsTab：输入({Title="字体颜色(R)"，值="字体颜色(R)"，值="255"，占位符="0-255"，回调=功能(v)rInput=UISettingsTab：输入({Title="字体颜色(R)"，Value="255"，Placeholder="0-255"，Callback=功能(v)"字体颜色(R)"，值="255"，占位符="0-255"，回调=功能(v)rInput=UISettingsTab：输入({Title="字体颜色(R)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(R)",Value="255"，Placeholder="0-255"，Callback=功能(v)rInput=UISettingsTab：输入({Title="字体颜色(R)",Value="255"，Placeholder="0-255"，Callback=功能(v)"字体颜色(R)",Value="255"，Placeholder="0-255"，Callback=功能(v)rInput=UISettingsTab：输入({Title="字体颜色(R)",Value="255"，占位符="0-255"，回调=功能(v),Placeholder="0-255"，回调=功能(v)
局部r=tonumber(v)；如果r和r>=0且r<=255，则当前R=r；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束本地R=tonumber(v)；如果r和r>=0且r<=255，则currentR=r；uiFontColor=Color3。从RGB(currentR，currentG，currentB)；updateScriptUI()结束"进口图纸ID"且r<=255，则当前R=r；uiFontColor=Color3.来自RGB(currentR，currentG，currentB)；updateScriptUI()结束当地的R=tonumber(v)；如果r和r>=0和r<=255然后currentR=r；uiFontColor=Color3。FromRGB(currentR，currentG，currentB)；updateScriptUI()结束当地的InjectorTab=窗口：选项卡({Title=且r<=255，则当前R=r；uiFontColor=Color3.FromRGB(cur0且r<=255，则当前R=r；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束本地R=tonumber(v)；如果r和r>=0且r<=255，则currentR=r；uiFontColor=Color3。从RGB(currentR，currentG，currentB)；updateScriptUI()结束"进口图纸ID"且r<=255，则当前R=r；uiFontColor=Color3.来自RGB(currentR，currentG，currentB)；updateScriptUI()结束当地的R=tonumber(v)；如果r和r>=0和r<=255然后currentR=r；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束当地的InjectorTab=窗口：选项卡({Title=且r<=255，则当前R=r；uiFontColor=Color3。FromRGB(currentR，c0且r<=rentR，c0且r<=255，则当前R=r；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束本地R=tonumber(v)；如果r和r>=0且r<=255，则currentR=r；uiFontColor=Color3。从RGB(currentR，currentG，currentB)；updateScriptUI()结束0且r<=255，则当前R=r；uiFontColor=Color3.来自RGB(currentR，currentG，currentB)；updateScriptUI()结束当地的R=tonumber(v)；如果r和r>=0和r<=255然后currentR=r；uiFontColor=Color3。FromRGB(currentR，currentG，currentB)；updateScriptUI()结束当地的InjectorTab=窗口：选项卡({Title=且r<=255，则当前R=r；uiFontColor=Color3。FromRGB(currentR，currentG，currentB，则当前R=r；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束本地R=tonumber(v)；如果r和r>=0且r<=255，则currentR=r；uiFontColor=Color3.从RGB(currentR，currentG，currentB)；updateScriptUI()结束0且r<=255，则当前R=r；uiFontColor=Color3.来自RGB(currentR，currentG，currentB)；updateScriptUI()结束当地的R=tonumber(v)；如果r和r>=0和r<=255然后currentR=r；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束当地的InjectorTab=窗口：选项卡({Title=且r<=255，则当前R=r；uiFontColor=Color3。FromRGB(currentR，currentG，currentB)；updateScriptUI()结束本地R=tonumber(v)；如果r和r>=urrentG，currentB)；updateScriptUI()结束本地R=tonumber(v)；如果r和r>=)；updateScriptUI()结束本地R=tonumber(v)；如果r和r>=urrentG，currentB)；updateScriptUI()结束本地R=tonumber(v)；如果r和r>=0且r<=255，则currentR=r；uiFontColor=Color3。从RGB(currentR，currentG，currentB)；更新0且r<=255，则当前R=r；uiFontColor=Color3.来自RGB(currentR，currentG，currentB)；updateScriptUI()结束当地的R=tonumber(v)；如果r和r>=0和r<=255然后currentR=r；uiFontColor=Color3。FromRGB(currentR，currentG，currentB)；updateScriptUI()结束当地的InjectorTab=窗口：选项卡({Title=且r<=255，则当前R=r；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束本地R=tonumber(且r<=255，则currentR=r；uiFontColor=Color3.从RGB(currentR，currentG，currentB)；更新0且r<=255，则当前R=r；uiFontColor=Color3.来自RGB(currentR，currentG，currentB)；updateScriptUI()结束当地的R=tonumber(v)；如果r和r>=0和r<=255然后currentR=r；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束当地的InjectorTab=窗口：选项卡({Title=且r<=255，则当前R=r；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束本地R=tonumber(v)；如果r和r>=urrentG，currentB)；updateScriptUI()结束本地R=tonumber(v)；如果r和r>=v)；如果r和r>=urrentG，currentB)；updateScriptUI()结束本地R=tonumber(v)；如果r和r>=0且r<=255，则currentR=r；uiFontColor=Color3。从RGB(currentR，currentG，currentB)；updateScriptUI()结束ScriptUI()结束0且r<=255，则当前R=r；uiFontColor=Color3.来自RGB(currentR，currentG，currentB)；updateScriptUI()结束当地的R=tonumber(v)；如果r和r>=0和r<=255然后currentR=r；uiFontColor=Color3。FromRGB(currentR，currentG，currentB)；updateScriptUI()结束且r<=255，则currentR=r；uiFontColor=Color3.从RGB(currentR，currentG，currentB)；updateScriptUI()结束0且r<=255，则当前R=r；uiFontColor=Color3.来自RGB(curr且r<=255，则currentR=r；uiFontColor=Color3.从RGB(currentR，currentG，currentB)；updateScriptUI()结束ScriptUI()结束0且r<=255，则当前R=r；uiFontColor=Color3.来自RGB(currentR，currentG，currentB)；updateScriptUI()结束当地的R=tonumber(v)；如果r和r>=0和r<=255然后currentR=r；uiFontColor=Color3。FromRGB(currentR，currentG，currentB)；updateScriptUI()结束且r<=255，则currentR=r；uiFontColor=Color3.从RGB(currentR，currentG，currentB)；updateScriptUI()结束0且r<=255，则当前R=r；uiFontColor=Color3.来自RGB(currentR，currentG，currentB)；updateScriptUI()结束当地的R=tonumber(v)；如果r和r>=entr，currentG，currentB)；updateScriptUI()结束当地的R=tonumber(v)；如果r和r>=0和r<=255然后currentR=r；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束且r<=255，则当前R=r；uiFontColor=Color3.来自RGB(currentR，currentG，currentB)；updateScriptUI()结束当地的R=tonumber(v)；如果r和r>=0和r<=255然后currentR=r；uiFontColor=Color3。FromRGB(currentR，currentG，currentB)；updateScriptUI()结束且r<=255，则currentR=r；uiFontColor=Color3.从RGB(currentR，currentG，currentB)；updateScriptUI()结束0且r<=255，则当前R=r；uiFontColor=Color3.来自RGB(currentR，currentG和r<=255然后currentR=r；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束且r<=255，则当前R=r；uiFontColor=Color3.来自RGB(currentR，currentG，currentB)；updateScriptUI()结束当地的R=tonumber(v)；如果r和r>=0和r<=255然后currentR=r；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束且r<=255，则currentR=r；uiFontColor=Color3.从RGB(currentR，currentG，currentB)；updateScriptUI()结束0且r<=255，则当前R=r；uiFontColor=Color3.来自RGB(currentR，currentG，currentB)；updateScriptUI()结束当地的R=tonumber(v)；如果r和r>=，currentB)；updateScriptUI()结束当地的R=tonumber(v)；如果r和r>=0和r<=255然后currentR=r；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束和r<=255然后currentR=r；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束
结束})})
本地g输入=uisettingstab：入口({title="字体颜色(G)"，值="255"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，Placeholder="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，Placeholder="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符="字体颜色(G)"，值="255"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，Placeholder="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，Placeholder="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符="字体颜色(G)"，值="255"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，Placeholder="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，Placeholder="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符="0-255"，回调=功能(v)g输入=UISetti，值="255"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，Placeholder="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，Placeholder="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title=ngsTab：输入({Title="字体颜色(G)"，Value="255"，Placeholder="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，Placeholder="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，占位符="0-255"，回调=功能(v)，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，Placeholder="0-255"，回调=功能(v)"字体颜色(G)"，值="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，Placeholder="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，占位符="0-255"，回调=功能(v)，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，Placeholder="0-255"，回调=功能(v)"字体颜色(G)"，值=55"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title255"，Placeholder="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，Placeholder="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，占位符="0-255"，回调=功能(v)，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，Placeholder="0-255"，回调=功能(v)"字体颜色(G)"，值=55"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title=E="字体颜色(G)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，Placeholder="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，占位符="0-255"，回调=功能(v)，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，Placeholder="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符="0-，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，Placeholder="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，占位符="0-255"，回调=功能(v)，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符="0-255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，Placeholder="0-255"，回调=功能(v)"字体颜色(G)"，值="255"，占位符=255"，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，占位符="0-255"，回调=功能(v)，回调=功能(v)gInput=UISettingsTab：输入({Title="字体颜色(G)"，Value="255"，占位符="0-255"，回调=功能(v)
局部G=tonumber(v)；如果g和g>=0且g<=255，则当前G=g；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束本地G=tonumber(v)；如果g和g>=0且g<=255，则currentG=g；uiFontColor=Color3。从RGB(currentR，currentG，currentB)；updateScriptUI()结束0且g<=255，则当前G=g；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束当地的G=吨数(v)；如果g和g>=0和g<=255然后currentG=g；uiFontColor=Color3。FromRGB(currentR，currentG，currentB)；updateScriptUI()结束0且g<=255，则当前G=g；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI0且g<=255，则当前G=g；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束本地G=tonumber(v)；如果g和g>=0且g<=255，则currentG=g；uiFontColor=Color3.从RGB(currentR，currentG，currentB)；updateScriptUI()结束0且g<=255，则当前G=g；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束当地的G=吨数(v)；如果g和g>=0和g<=255然后currentG=g；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束0且g<=255，则当前G=g；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI0且g<=0且g<=255，则当前G=g；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束本地G=tonumber(v)；如果g和g>=0且g<=255，则currentG=g；uiFontColor=Color3。从RGB(currentR，currentG，currentB)；updateScriptUI()结束0且g<=255，则当前G=g；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束当地的G=吨数(v)；如果g和g>=0和g<=255然后currentG=g；uiFontColor=Color3。FromRGB(currentR，currentG，currentB)；updateScriptUI()结束0且g<=255，则当前G=g；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI0且g<=0且g<=255，则当前G=g；ui，则当前G=g；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束本地G=tonumber(v)；如果g和g>=0且g<=255，则currentG=g；uiFontColor=Color3。从RGB(currentR，currentG，currentB)；updateScriptUI()结束0且g<=255，则当前G=g；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束当地的G=吨数(v)；如果g和g>=0和g<=255然后currentG=g；uiFontColor=Color3。FromRGB(currentR，currentG，currentB)；updateScriptUI()结束0且g<=255，则当前G=g；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI0且g<=0且g<=255，则当前G=g；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束本地G=tonumber(v)；如果g和g>=fontcolor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束本地G=tonumber(v)；如果g和g>=0且g<=255，则currentG=g；uiFontColor=Color3.从RGB(currentR，currentG，currentB)；updateScriptUI()结束0且g<=255，则当前G=g；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束当地的G=吨数(v)；如果g和g>=0和g<=255然后currentG=g；uiFontColor=Color3。FromRGB(currentR，currentG，currentB)；updateScriptUI()结束0且g<=255，则当前G=g；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束本地G=tonumber(v)；如果g，则当前G=g；uiFontColo且g<=255，则currentG=g；uiFontColor=Color3。从RGB(currentR，currentG，currentB)；updateScriptUI()结束0且g<=255，则当前G=g；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束当地的G=吨数(v)；如果g和g>=0和g<=255然后currentG=g；uiFontColor=Color3。FromRGB(currentR，currentG，currentB)；updateScriptUI()结束0且g<=255，则当前G=g；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束本地G=tonumber(v)；如果g，则当前G=g；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束本地G=tonumber(v)；如果g和g>=R=颜色3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束本地G=tonumber(v)；如果g和g>=0且g<=255，则currentG=g；uiFontColor=Color3.从RGB(currentR，currentG，currentB)；updateScriptUI()结束0且g<=255，则当前G=g；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束当地的G=吨数(v)；如果g和g>=0和g<=255然后currentG=g；uiFontColor=Color3。FromRGB(currentR，currentG，currentB)；updateScriptUI()结束0且g<=255，则当前G=g；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束本地G=tonumber(v)；如果g和g>=()结束本地G=tonumber(v)；如果且g<=255，则currentG=g；uiFontColor=Color3.从RGB(currentR，currentG，currentB)；updateScriptUI()结束0且g<=255，则当前G=g；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束当地的G=吨数(v)；如果g和g>=0和g<=255然后currentG=g；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束0且g<=255，则当前G=g；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束本地G=tonumber(v)；如果g和g>=()结束本地G=tonumber(v)；如果g和g>=和g>=()结束本地G=tonumber(v)；如果g和g>=0且g<=255，则currentG=g；uiFontColor=Color3.从RGB(currentR，currentG，currentB)；updateScriptUI()结束0且g<=255，则当前G=g；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束当地的G=吨数(v)；如果g和g>=0和g<=255然后currentG=g；uiFontColor=Color3。FromRGB(currentR，currentG，currentB)；updateScriptUI()结束且g<=255，则currentG=g；uiFontColor=Color3.从RGB(currentR，currentG，currentB)；updateScriptUI()结束0且g<=255，则当前G=g；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束当地的G=吨数(v)且g<=吨数(v)且g<=255，则currentG=g；uiFontColor=Color3.从RGB(currentR，currentG，currentB)；updateScriptUI()结束0且g<=255，则当前G=g；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束当地的G=吨数(v)；如果g和g>=0和g<=255然后currentG=g；uiFontColor=Color3，则currentG=g；uiFontColor=Color3.从RGB(currentR，currentG，currentB)；updateScriptUI()结束0且g<=255，则当前G=g；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束当地的G=吨数(v)；如果g和g>=0和g<=255然后currentG=g；uiFontColor=Color3。FromRGB(currentR，currentG，currentB)；updateScriptUI()结束且g<=。FromRGB(currentR，currentG，currentB)；updateScriptUI()结束且g<=255，则currentG=g；uiFontColor=Color3.从RGB(currentR，currentG，currentB)；updateScriptUI()结束0且g<=255，则当前G=g；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束当地的G=吨数(v)；如果g和g>=；如果g和g>=0和g<=255然后currentG=g；uiFontColor=Color3。FromRGB(currentR，currentG，currentB)；updateScriptUI()结束和g<=255然后currentG=g；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束，则currentG=g；uiFontColor=Color3.从RGB(currentR，currentG，currentB)；updateScriptUI()结束0且g<=255，则当前G=g；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束当地的G=吨数(v)；如果g和g>=；如果g和g>=0和g<=255然后currentG=g；uiFontColor=Color3。FromRGB(currentR，currentG，currentB)；updateScriptUI()结束和g<=255然后currentG=g；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束
结束})})
本地b输入=UISettings选项卡：输入({Title="字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，值="255"，占位符="0-255"，回调=函数(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，值="255"，占位符="0-255"，回调=函数(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(B)"，Valu"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，值="255"，占位符="0-255"，回调=函数(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，值="255"，占位符="0-255"，回调=函数(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(B)"，Valu"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，值="255"，占位符="0-255"，回调=函数(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，值="255"，占位符="0-255"，回调=函数(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(B)"，Valu"字体颜色(B)"，值="255"，安慰剂der="0-25，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，值="255"，占位符="0-255"，回调=函数(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，值="255"，占位符="0-255"，回调=函数(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(B)"，Valu"字体颜色(B)"，值="255"，安慰剂der=5"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，值="255"，占位符="0-255"，回调=函数(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，值="255"，占位符="0-255"，回调=函数(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(B)"，Value=E="255"，占位符="0-255"，回调=功能(v)，值="255"，占位符="0-255"，回调=功能(v)b输入=UISett，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，值="255"，占位符="0-255"，回调=函数(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，值="255"，占位符="0-255"，回调=函数(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(B)"，Value=E="255"，占位符="0-255"，回调=功能(v)，值="255"，占位符="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title=ings标签：输入({Title="字体颜色(B)"，值="255"，占位符="0-255"，回调=函数(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，值="255"，占位符="0-255"，回调=函数(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(B)"，Value=E="255"，占位符="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title=b输入=UISettings标签：输入({Title="字体颜色(，值="255"，占位符="0-255"，回调=函数(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，值="255"，占位符="0-255"，回调=函数(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(B)"，Value=E="255"，占位符="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title=b输入=UISettings标签：输入({Title=B)"，值="255"，占位符="0-255"，回调=函数(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，值="255"，占位符="0-255"，回调=函数(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，Value="255"，占位符="0-255"，回调=功能(v)，占位符="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，值="255"，占位符="0-255"，回调=函数(v)，值="255"，占位符="0-255"，回调=函数(v)"字体颜色(B)"，Va，值="255"，占位符="0-255"，回调=函数(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，值="255"，占位符="0-255"，回调=函数(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，Value="255"，占位符="0-255"，回调=功能(v)，占位符="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，值="255"，占位符="0-255"，回调=函数(v)，值="255"，占位符="0-255"，回调=函数(v)"字体颜色(B)"，Value=Lue="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，值="255"，占位符="0-255"，回调=函数(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，Value="255"，占位符="0-255"，回调=功能(v)，占位符="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，值="255"，占位符="0-255"，回调=函数(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UI设置，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，值="255"，占位符="0-255"，回调=函数(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，Value="255"，占位符="0-255"，回调=功能(v)，占位符="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，值="255"，占位符="0-255"，回调=函数(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UI设置标签：输入({Title=标签：输入({Title="字体颜色(B)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，值="255"，占位符="0-255"，回调=函数(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，Value="255"，占位符="0-255"，回调=功能(v)，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，值="255"，占位符="0-255，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，值="255"，占位符="0-255"，回调=函数(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，Value="255"，占位符="0-255"，回调=功能(v)，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，Value="255"，占位符="0-255"，回调=功能(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，值="255"，占位符="，回调=函数(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，Value="255"，占位符="0-255"，回调=功能(v)，回调=函数(v)"字体颜色(B)"，Value="255"，Placeholder="0-255"，回调=功能(v)b输入=UISettings标签：输入({Title="字体颜色(B)"，Value="255"，占位符="0-255"，回调=功能(v)
局部b=吨数(v)；如果b和b>=0且b<=255，则当前B=b；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束本地B=tonumber(v)；如果b和b>=0且b<=255，则currentB=b；uiFontColor=Color3。从RGB(currentR，currentG，currentB)；updateScriptUI()结束B=tonumber(v)；如果b和b>=0且b<=255，则当前B=b；uiFontColor=Color3。FromRGB(currentR，currentG，currentB)；updateScriptUI()结束当地的B=吨数(v)；如果b和b>=0和b<=255然后currentB=b；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束0且b<=255，则当前B=b；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)0且b<=255，则当前B=b；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束本地B=tonumber(v)；如果b和b>=0且b<=255，则currentB=b；uiFontColor=Color3。从RGB(currentR，currentG，currentB)；updateScriptUI()结束B=tonumber(v)；如果b和b>=0且b<=255，则当前B=b；uiFontColor=Color3。FromRGB(currentR，currentG，currentB)；updateScriptUI()结束当地的B=吨数(v)；如果b和b>=0和b<=255然后currentB=b；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束0且b<=255，则当前B=b；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)0且b<=255，则当前B=b；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束本地B=tonumber(v)；如果b和b>=0且b<=255，则currentB=b；uiFontColor=Color3。从RGB(currentR，cu且b<=255，则当前B=b；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束当地的B=吨数(v)；如果b和b>=0和b<=255然后currentB=b；uiFontColor=Color3。FromRGB(currentR，currentG，currentB)；updateScriptUI()结束0且b<=255，则当前B=b；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)0且b<=255，则当前B=b；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；update且b<=255，则当前B=b；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束本地B=tonumber(v)；如果b和b>=0且b<=255，则currentB=b；uiFontColor=Color3.从RGB(currentR，cu且b<=255，则当前B=b；uiFontColor=Color3。FromRGB(currentR，currentG，currentB)；updateScriptUI()结束当地的B=吨数(v)；如果b和b>=0和b<=255然后currentB=b；uiFontColor=Color3。FromRGB(currentR，currentG，currentB)；updateScriptUI()结束0且b<=255，则当前B=b；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)0且b<=255，则当前B=b；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束本地B=tonumber(v)；如果b和b>=ateScriptUI()结束本地B=tonumber(v)；如果b和b>=0且b<=255，则currentB=b；uiFontColor=Color3.从RGB(currentR，cu当地的颜色={(v)；如果b和B>=(v)；如果b和b>=0且b<=255，则当前B=b；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束当地的B=吨数(v)；如果b和b>=0和b<=255然后currentB=b；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束且b<=rrentG，currentB)；updateScriptUI()结束B=tonumber(v)；如果b和b>=0且b<=255，则当前B=b；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束当地的B=吨数(v)；如果b和b>=0和b<=255然后currentB=b；且b<=255，则currentB=b；uiFontColor=Color3。从RGB(currentR，cu当地的颜色={(v)；如果b和B>=(v)；如果b和b>=0且b<=255，则当前B=b；uiFontColor=Color3。FromRGB(currentR，currentG，currentB)；updateScriptUI()结束当地的B=吨数(v)；如果b和b>=0和b<=255然后currentB=b；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束且b<=rrentG，currentB)；updateScriptUI()结束B=tonumber(v)；如果b和b>=0且b<=255，则当前B=b；uiFontColor=Color3。FromRGB(currentR，currentG，currentB)；updateScriptUI()结束当地的B=吨数(v)；如果b和b>=0和b<=255然后currentB=b；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束uiFontColor=Color3。FromRGB(currentR，currentG，currentB)；updateScriptUI()结束0且b<=255，则当前B=b；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束本地B=tonumber(v)；如果b和b>=；updateScriptUI()结束本地B=tonumber(v)；如果b和b>=0且b<=255，则currentB=b；uiFontColor=Color3。从RGB(currentR，currentG，currentB)；updateScriptUI()结束B=tonumber255，则当前B=b；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束当地的B=吨数(v)；如果b和b>=0和b<=255然后currentB=b；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；更新且b<=255，则当前B=b；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束本地B=tonumber(v)；如果b和b>=；updateScriptUI()结束本地B=tonumber(v)；如果b和b>=0且b<=255，则currentB=b；uiFontColor=Color3。从RGB(currentR，currentG，currentB)；updateScriptUI()结束B=tonumber255，则当前B=b；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束当地的B=吨数(v)；如果b和b>=0和b<=255然后currentB=b；uiFontColor=Color3。FromRGB(currentR，currentG，currentB)；updateScriptUI()结束且b<=ScriptUI()结束且b<=255，则currentB=b；uiFontColor=Color3.从RGB(currentR，currentG，currentB)；updateScriptUI()结束B=tonumber(v)；如果b和b>=0且b<=255，则当前B=b；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束当地的B=吨数(v)；如果b和b>=0和b<=255然后currentB=b；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束，则currentB=b；uiFontColor=Color3。从RGB(currentR，currentG，currentB)；updateScriptUI()结束B=tonumber(v)；如果b和b>=0且b<=255，则当前B=b；uiFontColor=Color3。FromRGB(currentR，currentG，currentB)；updateScriptUI()结束当地的B=吨数(v)；如果b和b>=0和b<=255然后currentB=b；uiFontColor=Color3.FromRGB(currentR，currentG，currentB)；updateScriptUI()结束
结束})})
UISettings选项卡：输入({Title="UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=功能(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=功能(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=功能(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=功能(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=功能(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=功能(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符=身份标识"，回调=函数(v)"UI背景图片ID"，值=UIUI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=功能(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=功能(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符=身份标识"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符=BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=功能(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=功能(v)，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=功能(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI Ba，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=功能(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=功能(v)，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=功能(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符=ckgroundId，占位符="进口图纸ID"，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=功能(v)，回调=函数(v)"UI背景图片ID"，值=UI BackgroundId，占位符="进口图纸ID"，回调=功能(v)
如果v和v~="，则uiBackgroundId=v；updateScriptUIBackground(v)endifv和v~=""，则uiBackgroundId=v；updateScriptUIBackground(v)结束v和v~=""然后uiBackgroundId=v；updateScriptUIBackground(v)endifv和v~=""然后uibackgroundid=v；updatescriptuibackground(v)团结"，原则"uiBackgroundId=v；updateScriptUIBackground(v)endifv和v~=""，则uiBackgroundId=v；updateScriptUIBackground(v)结束v和v~=""然后uiBackgroundId=v；updateScriptUIBackground(v)endifv和v~=""然后uibabackgroundid=v；updatescriptuibackground(v)缔结，规则uiBackgroundId=v；updateScriptUIBackground(v)endifv和v~=""，规则ui"注入器"，规则uiBackgroundId=v；updateScriptUIBackground(v)endifv和v~=，则uiBackgroundId=v；updateScriptUIBackground(v)结束v和v~=""然后uiBackgroundId=v；updateScriptUIBackground(v)endifv和v~=""然后uibackgroundid=v；updatescriptuibackground(v)团结，原则一，原则uiBackgroundId=v；updateScriptUIBackground(v)endifv和v~=""，则uiBackgroundId=v；updateScriptUIBackground(v)结束v和v~=""然后uiBackgroundId=v；updateScriptUIBackground(v)endifv和v~=""然后uibackgroundid=v；updatescriptuibackground(v)团结"，原则"uiBackgroundId=v；updateScriptUIBackground(v)endifv和v~=""，则uiBackgroundId=v；updateScriptUIBackground(v)结束v和v~=""然后uiBackgroundId=v；updateScriptUIBackground(v)endifv和v~=""然后uiba backgroundid=v；updatescriptuibackground(v)结"，规则uiBackgroundId=v；updateScriptUIBackground(v)endifv和v~=""，规则uibackgr"，则uiBackgroundId=v；updateScriptUIBackground(v)结束v和v~=""然后uiBackgroundId=v；updateScriptUIBackground(v)endifv和v~=""然后uibabackgroundid=v；updatescriptuibackground(v)结"，规则uiBackgroundId=v；updateScriptUIBackground(v)endifv和v~=""，规则ui"，则uiBackgroundId=v；updateScriptUIBackground(v)endifv和v~=""，则uiBackgroundId=v；updateScriptUIBackground(v)结束v和v~=""然后uiBackgroundId=v；updateScriptUIBackground(v)endifv和v~=""然后uibackgroundid=v；updatescriptuibackground(v)团结"，原则"uiBackgroundId=v；updateScriptUIBackground(v)endifv和v~=""，则uiBackgroundId=v；updateScriptUIBackground(v)结束v和v~=""然后uiBackgroundId=v；updateScriptUIBackground(v)endifv和v~=""然后uibackgroundid=v；updatescriptuibackground(v)结束oundId=v；updateScriptUIBackground(v)结束v和v~=BackgroundId=v；updateScriptUIBackground(v)结束v和v~=""然后uiBackgroundId=v；updateScriptUIBackground(v)endifv和v~=""然后uibackgroundid=v；updatescriptuibackground(v)团结"，原则"uiBackgroundId=v；updateScriptUIBackground(v)endifv和v~=""，则uiBackgroundId=v；updateScriptUIBackground(v)结束v和v~=""然后uiBackgroundId=v；updateScriptUIBackground(v)endifv和v~=""然后uiba backgroundid=v；updatescriptuibackground(v)结果后uiBackgroundId=v；updateScriptUIBackground(v)endifv和v~=""然后uibackgroundid=v；updatescriptu"，则uiBackgroundId=v；updateScriptUIBackground(v)结束v和v~=BackgroundId=v；updateScriptUIBackground(v)结束v和v~=""然后uiBackgroundId=v；updateScriptUIBackground(v)endifv和v~=""然后uibackgroundid=v；updatescriptuibackground(v)团结，原则i background(v)团结"，原则"uiBackgroundId=v；updateScriptUIBackground(v)endifv和v~=""，则uiBackgroundId=v；updateScriptUIBackground(v)结束v和v~=""然后uiBackgroundId=v；updateScriptUIBackground(v)endifv和v~=""然后uibabackgroundid=v；updatescriptuibackground(v)结"，规则uiBackgroundId=v；updateScriptUIBackground(v)结束v和v~=""然后uiBackgroundId=v；updateScriptUIBackground(v)endifv和v~=""然后uiba backgroundid=v；updatescriptuibackground(v)团结后uibackgroundId=v；updateScriptUIBackground(v)endifv和v~=""然后uibackgroundid=v；updatescriptuibackground(v)团结"，原则"uiBackgroundId=v；updateScriptUIBackground(v)endifv和v~=""，则uiBackgroundId=v；updateScriptUIBackground(v)结束v和v~=""然后uiBackgroundId=v；updateScriptUIBackground(v)endifv和v~=""然后uibackgroundid=v；updatescriptuibackground(v)结束
结束})})
UISettings选项卡：按钮({Title="应用UI设置"，callback=功能()"应用UI设置"，callback=功能()"应用UI设置"，callback=功能()"应用UI设置"，callback=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，callback=功能()"应用UI设置"，回调=功能()"应用UI设置"，callback=功能()"应用UI设置"，callback=功能()"应用UI设置"，callback=功能()"应用UI设置"，callback=功能()"应用U"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回拨=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回拨=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回拨=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回拨=功能()"应用UI设置"，回调=功能()I设置"，callback=功能()"应用UI设置"，callback=功能()"应用UI设置"，callback=功能()"应用UI设置"，回调=功能()，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()"应用UI设置"，回调=功能()
updateScriptUI()；updateScriptUIBackground(uiBackgroundId)
    StarterGui:SetCore("SendNotification",{Title="UI设置"，text="UI设置已应用"，duration=2,Button1="确定"})"SendNotification""，{Title=""UI设置"，text="UI设置已应用"，duration=2,Button1="确定"})"SendNotification",{Title="UI设置"，text="UI设置已应用"，duration=2,Button1="确定"})"SendNotification",{Title="UI设置",Text="UI设置已应用",Duration=2,Button1="确定"})"SendNotification",{Title="UI设置"，text="UI设置已应用"，duration=2,Button1="确定"})"SendNotification""，{Title=""UI设置"，text="UI设置已应用"，duration=2,Button1="确定"})"SendNotification",{Title="UI设置"，text="UI设置已应用"，duration=2,Button1="确定"})"SendNotification",{Title="UI设置",Text="UI设置已应用",Duration=2,Button1="确定"})"SendNotification"，{标题"发送"发送通知"，{Title="UI设置"，text="UI设置已应用"，duration=2，Button1="确定"})"发送通知"",{Title=""UI设置"，text="UI设置已应用"，duration=2，Button1="确定"})"发送通知"，{Title="UI设置"，text="UI设置已应用"，duration=2，Button1="确定"})"发送通知"，{Title="UI设置"，文本="UI设置已应用"，持续时间=2，Button1="确定"})"发送通知"，{Title="UI设置"，text="UI设置已应用"，duration=2，Button1="确定"})"发送通知"",{Title=""UI设置"，text="UI设置已应用"，duration=2，Button1="确定"})"发送通知"，{Title="UI设置"，text="UI设置已应用"，duration=2，Button1="确定"})"发送通知"，{Title="UI设置"，文本="UI设置已应用"，持续时间=2，Button1="确定"})"发送通知"，{标题通知",{Title="UI设置"，text="UI设置已应用"，duration=2,Button1="确定"})"SendNotification""，{Title=""UI设置"，text="UI设置已应用"，duration=2,Button1="确定"})"SendNotification",{Title="UI设置"，text="UI设置已应用"，duration=2,Button1="确定"})"SendNotification",{Title="UI设置",Text="UI设置已应用",Duration=2,Button1="确定"})"SendNotification",{Title="UI设置"，text="UI设置已应用"，duration=2,Button1="确定"})"SendNotification""，{Title=""UI设置"，text="UI设置已应用"，duration=2,Button1="确定"})"SendNotification",{Title="UI设置"，text="UI设置已应用"，duration=2,Button1="确定"})"SendNotification",{Title="UI设置",Text="UI设置已应用",Duration=2,Button1="确定"})"SendNotification"，{Title=="UI设置"，text="UI设置已应用，{Title="UI设置"，text="UI设置已应用"，duration=2，Button1="确定"})"发送通知"",{Title=""UI设置"，text="UI设置已应用"，duration=2，Button1="确定"})"发送通知"，{Title="UI设置"，text="UI设置已应用"，duration=2，Button1="确定"})"发送通知"，{Title="UI设置"，文本="UI设置已应用"，持续时间=2，Button1="确定"})"发送通知"，{Title="UI设置"，text="UI设置已应用"，duration=2，Button1="确定"})"发送通知"",{Title=""UI设置"，text="UI设置已应用"，duration=2，Button1="确定"})"发送通知"，{Title="UI设置"，text="UI设置已应用"，duration=2，Button1="确定"})"发送通知"，{Title="UI设置"，文本="UI设置已应用"，持续时间=2，Button1="确定"})"发送通知"，{Title=="UI设置"，text="，duration=2,Button1="确定"})"SendNotification""，{Title=""UI设置"，text="UI设置已应用"，duration=2,Button1="确定"})"SendNotification",{Title="UI设置"，text="UI设置已应用"，duration=2,Button1="确定"})"SendNotification",{Title="UI设置",Text="UI设置已应用",Duration=2,Button1="确定"})"SendNotification",{Title="UI设置"，text="UI设置已应用"，duration=2,Button1="确定"})"SendNotification""，{Title=""UI设置"，text="UI设置已应用"，duration=2,Button1="确定"})"SendNotification",{Title="UI设置"，text="UI设置已应用"，duration=2,Button1="确定"})"SendNotification",{Title="UI设置",Text="UI设置已应用",Duration=2,Button1="确定"})，text="UI设置已应用"，duration=2,Button1="确定"})"SendNotification""，{Title=""UI设置"，Te，duration=2,Button1="确定"})"SendNotification""，{Title=""UI设置"，text="UI设置已应用"，duration=2,Button1="确定"})"SendNotification",{Title="UI设置"，text="UI设置已应用"，duration=2,Button1="确定"})"SendNotification",{Title="UI设置",Text="UI设置已应用",Duration=2,Button1="确定"})"SendNotification",{Title="UI设置"，text="UI设置已应用"，duration=2,Button1="确定"})"SendNotification""，{Title=""UI设置"，text="UI设置已应用"，duration=2,Button1="确定"})"SendNotification",{Title="UI设置"，text="UI设置已应用"，duration=2,Button1="确定"})"SendNotification",{Title="UI设置",Text="UI设置已应用",Duration=2,Button1="确定"})，text="UI设置已应用"，duration=2,Button1="确定"})"SendNotification""，{Title=""UI设置"，text=XT="UI设置已应用"，duration=2,Button1="确定"})"SendNotification",{Title="UI设置"，text="UI设置已应用"，duration=2,Button1="确定"})"SendNotification",{Title="UI设置",Text="UI设置已应用",Duration=2,Button1="确定"})"SendNotification",{Title="UI设置"，text="UI设置已应用"，duration=2,Button1="确定"})"SendNotification""，{Title=""UI设置"，text="UI设置已应用"，duration=2,Button1="确定"})"SendNotification",{Title="UI设置"，text="UI设置已应用"，duration=2,Button1="确定"})"SendNotification",{Title="UI设置",Text="UI设置已应用",Duration=2,Button1="确定"})，duration=2,Button1="确定"})"SendNotification",{Title="UI设置"，text="UI设置已应用"，duration=2,Button1="确定"})"SendNotification",{Title="UI设置",Text="UI设置已应用",Duration=2,Button1="确定"})"SendNotification",{Title="UI设置"，text="UI设置已应用"，duration=2,Button1="确定"})"SendNotification""，{Title=""UI设置"，text="UI设置已应用"，duration=2,Button1="确定"})"SendNotification",{Title="UI设置"，text="UI设置已应用"，duration=2,Button1="确定"})"SendNotification",{Title="UI设置",Text="UI设置已应用",Duration=2,Button1="确定"})
结束})})

当地的InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})"注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})"注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})"注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})InjectorTab=窗"注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})"注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})"注入器"，图标="下载"})InjectorTab=窗口：标签({标题="注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})"注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})InjectorTab=窗"注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})"注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})"注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})"注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title=口：选项卡({Title="注入，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})"注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})"注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})"注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})InjectorTab=窗口：选项卡({Title=口：选项卡({Title=器"，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})，图标=，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})，图标="下载"})InjectorTab=窗口：选项卡({Title="注入器"，图标="下载"})
Injector
