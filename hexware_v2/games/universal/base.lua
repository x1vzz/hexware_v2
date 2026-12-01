local loadStart = os.clock()
local run = function(func) func() end
local prun = function(func) pcall(func) end
local assertDo = function(condition, func, ...)
    if not condition then
        if func then
            func(...)
        end
        return nil
    end 
    return condition 
end
local hwErr = function(str: string) return warn('[ hexware v2 | error ]: ' .. str) end
local loadfile = loadfile or function(path: string)
    if not assertDo(isfile(path), hwErr, 'File ' .. path .. ' not found') then
        return
    end

    return loadstring(readfile(path))
end
local import = function(path: string)
    local fPath = 'importAssets/hexware_v2/' .. path
    local chunk = loadfile(fPath)

    if not assertDo(chunk, hwErr, 'Chunk not loaded for file ' .. fPath) then
        return
    end

    return chunk()
end
local cloneref = cloneref or function(service) return service end
local services = setmetatable({}, {
    __index = function(self, index)
        local service = game:GetService(index)
        if not service then
            service = game:FindFirstChildOfClass(index)
        end
        rawset(self, index, service)
        
        return service and cloneref(service)
    end
})

local plrs = services.Players
local teams = services.Teams
local runService = services.RunService
local actionService = services.ContextActionService
local inputService = services.UserInputService
local httpService = services.HttpService
local reflectionService = services.ReflectionService
local marketplaceService = services.MarketplaceService
local soundService = services.SoundService
local lightingService = services.Lighting
local debrisService = services.Debris
local guiService = services.GuiService
local starterGui = services.StarterGui
local coreGui = services.CoreGui
local replicatedStorage = services.ReplicatedStorage
local replicatedFirst = services.ReplicatedFirst

local lplr = plrs.LocalPlayer
local lchar = lplr.Character
local lhrp = lchar:FindFirstChild('HumanoidRootPart')
local lhum = lchar:FindFirstChildOfClass('Humanoid')
local lcam = cloneref(workspace.CurrentCamera or workspace:FindFirstChildWhichIsA('Camera') or Instance.new('Camera'))
local mouse = cloneref(lplr:GetMouse())
local _mouse = lplr:GetMouse() -- for hooks

local plrlist = {}

---------------------------------
--- ui lib init

if not isfolder('HexwareV2') then
    makefolder('HexwareV2')
    hwErr('You don\'t have the ui library file in folder \'HexwareV2\' in workspace')
end

local imGui = loadstring(game:HttpGet('https://github.com/lithium1on/imgui-roblox/releases/latest/download/imgui.luau'))()
local imGuiUI = import('Libraries/UI.lua')
local Library = imGuiUI.new(imGui, {
    Accent = Color3.fromRGB(195, 155, 255)
})
local library = Library

---------------------------------
--- functions

local function formatTime(seconds, day)
    day = day or false
    seconds = math.floor(seconds)

    if not day then
        local hours = math.floor(seconds / 3600)
        local minutes = math.floor((seconds % 3600) / 60)
        local seconds = seconds % 60

        return string.format('%02d:%02d:%02d', hours, minutes, seconds)
    else
        local days = math.floor(seconds / 86400)
        local hours = math.floor((seconds % 86400) / 3600)
        local minutes = math.floor((seconds % 3600) / 60)
        local seconds = seconds % 60

        return string.format('%d:%02d:%02d:%02d', days, hours, minutes, seconds)
    end
end

local function waitForChildOfClass(parent, class, fallbackTime)
    fallbackTime = fallbackTime or math.huge
    local startTime = os.clock()
    local child

    while not child do
        if os.clock() - startTime >= fallbackTime then
            break
        end

        child = parent:FindFirstChildOfClass(class)
        task.wait()
    end

    return child
end

local function getScreenCenter()
    local viewportSize = lcam.ViewportSize

    return Vector2.new(viewportSize.X / 2, viewportSize.Y / 2)
end

---------------------------------
--- connections

library:Clean(lplr.CharacterAdded:Connect(function(char)
    lchar = char
    lhrp = char:WaitForChild('HumanoidRootPart', 15)
    lhum = waitForChildOfClass(char, 'Humanoid', 15)
end))

library:Clean(plrs.PlayerAdded:Connect(function(plr)
    table.insert(plrlist, plr)
end))

library:Clean(plrs.PlayerRemoving:Connect(function(plr)
    local index = table.find(plrlist, plr)
    if index then
        table.remove(plrlist, index)
    end
end))

---------------------------------
--- ui elements

local mainSize = Vector2.new(520, 575)
local screen = (function()
    local succ, size = pcall(function()
        return imGui.GetIO().DisplaySize
    end)
    if succ and typeof(size) == 'Vector2' and size.X > 0 then
        return size
    end
    succ, size = pcall(function()
        return imGui.GetMainViewport().Size
    end)
    if succ and typeof(size) == 'Vector2' and size.X > 0 then
        return size
    end

    return lcam and lcam.ViewportSize or Vector2.new(1920, 1080)
end)()
local mainPosition = Vector2.new(
    math.floor((screen.X - mainSize.X) / 2),
    math.floor((screen.Y - mainSize.Y) / 2)
)

local Window = Library:CreateWindow({
    Title = 'window',
    Subtitle = 'hexware v2',
    Size = mainSize,
    Position = mainPosition
})

local panels = library:CreateDefaultPanels({
    Dock = {
        Size = dockSize
    },
    Players = {
        Size = playerSize
    },
    Appearance = {
        Size = appearanceSize
    },
    Configs = {
        Size = configsSize
    }
})
task.spawn(function()
    library:SortGui(Window)
end)

local Tabs = {
    Main = Window:AddTab('main'),
    World = Window:AddTab('world'),
    Visuals = Window:AddTab('visuals'),
    Client = Window:AddTab('client'),
    Misc = Window:AddTab('misc')
}
---------------------------------
--- main tab

Tabs.Main:AddButton('test', function()
    print('pressed button')
end)

Library:LoadAutoLoad()

local elapsed = math.round((os.clock() - loadStart) * 100) / 100
Library:Notify(
    'Success',
    'hexware v2 loaded',
    'load time: '..elapsed..' seconds',
    5
)