--!nonstrict
-- imguiui v4.1.1
-- built on https://github.com/lithium1on/imgui-roblox

local ImGuiUI = {}
ImGuiUI.__index = ImGuiUI

local Window = {}
Window.__index = Window

local cleanupObject
local Overlay = {}
Overlay.__index = Overlay

function Overlay:SetPosition(position)
    if typeof(position) == 'Vector2' then
        self.Position = position
        self.ApplyPosition = true
    elseif type(position) == 'table' then
        self.Position = Vector2.new(
            tonumber(position.X or position[1]) or 0,
            tonumber(position.Y or position[2]) or 0
        )
        self.ApplyPosition = true
    end
end

function Overlay:SetText(text)
    self.Text = tostring(text)
end

function Overlay:SetVisible(state)
    self.Visible = state == true
end

function Overlay:Clean(obj)
    if obj ~= nil then
        if self.Destroyed then
            pcall(cleanupObject, obj)
            return obj
        end

        table.insert(self.Tasks, obj)
        return obj
    end

    for _, item in ipairs(self.Tasks) do
        pcall(cleanupObject, item)
    end

    table.clear(self.Tasks)
end

function Overlay:Destroy()
    if self.Destroyed then
        return
    end

    self.Destroyed = true
    self:Clean()

    local overlays = self.Library.Overlays
    local index = table.find(overlays, self)

    if index then
        table.remove(overlays, index)
    end

    self.Render = nil
    self.Library = nil
end

ImGuiUI.Tasks = {}

local Themes = {
    Default = {
        Accent = Color3.fromRGB(177, 83, 226),

        Metrics = {
            WindowRounding = 2,
            ChildRounding = 1,
            FrameRounding = 2,
            PopupRounding = 2,
            ScrollbarRounding = 2,
            GrabRounding = 1,
            TabRounding = 3,
            WindowBorderSize = 1,
            ChildBorderSize = 1,
            FrameBorderSize = 1,
            WindowPadding = Vector2.new(10, 9),
            FramePadding = Vector2.new(6, 4),
            ItemSpacing = Vector2.new(7, 5),
            ItemInnerSpacing = Vector2.new(5, 4),
            ScrollbarSize = 10,
        },

        Colors = function(accent, tint)
            return {
                WindowBg = { 0.055, 0.055, 0.060, 1 },
                ChildBg = { 0.075, 0.075, 0.080, 1 },
                PopupBg = { 0.075, 0.075, 0.080, 1 },
                Border = { 0.20, 0.20, 0.21, 1 },
                BorderShadow = { 0, 0, 0, 0 },
                Text = { 0.84, 0.84, 0.86, 1 },
                TextDisabled = { 0.43, 0.43, 0.45, 1 },
                TextSelectedBg = tint(0.15, accent, 0.45),

                FrameBg = { 0.105, 0.105, 0.11, 1 },
                FrameBgHovered = tint(0.15, accent, 0.18),
                FrameBgActive = tint(0.18, accent, 0.25),

                TitleBg = { 0.045, 0.045, 0.05, 1 },
                TitleBgActive = { 0.065, 0.065, 0.07, 1 },
                TitleBgCollapsed = { 0.045, 0.045, 0.05, 1 },

                Button = { 0.12, 0.12, 0.13, 1 },
                ButtonHovered = tint(0.19, accent, 0.30),
                ButtonActive = tint(0.23, accent, 0.45),

                Header = { 0.12, 0.12, 0.13, 1 },
                HeaderHovered = tint(0.19, accent, 0.30),
                HeaderActive = tint(0.22, accent, 0.45),

                Separator = { 0.20, 0.20, 0.21, 1 },
                SeparatorHovered = tint(0.30, accent, 0.50),
                SeparatorActive = tint(0.38, accent, 0.80),

                CheckMark = { accent.R, accent.G, accent.B, 1 },
                SliderGrab = { accent.R, accent.G, accent.B, 1 },
                SliderGrabActive = {
                    math.min(accent.R + 0.12, 1),
                    math.min(accent.G + 0.12, 1),
                    math.min(accent.B + 0.12, 1),
                    1,
                },

                ScrollbarGrabHovered = tint(0.31, accent, 0.40),
                ScrollbarGrabActive = tint(0.41, accent, 0.60),
                ResizeGrip = tint(0.20, accent, 0.25),
                ResizeGripHovered = tint(0.30, accent, 0.55),
                ResizeGripActive = tint(0.40, accent, 0.80),

                Tab = { 0.10, 0.10, 0.11, 1 },
                TabHovered = tint(0.18, accent, 0.40),
                TabSelected = tint(0.15, accent, 0.30),
                TabActive = tint(0.15, accent, 0.30),
                TabSelectedOverline = { accent.R, accent.G, accent.B, 1 },
                TabDimmed = { 0.085, 0.085, 0.09, 1 },
                TabDimmedSelected = tint(0.12, accent, 0.20),
                TabDimmedSelectedOverline = { accent.R, accent.G, accent.B, 1 },
                TabUnfocused = { 0.085, 0.085, 0.09, 1 },
                TabUnfocusedActive = tint(0.12, accent, 0.20),
            }
        end,
    }
}
local Tab = {}
local TabMeta = {}

local Section = {}
Section.__index = Section

local Tabbox = {}
Tabbox.__index = Tabbox

local Element = {}
Element.__index = function(self, key)
    if key == 'Key' and rawget(self, 'Type') == 'Keybind' then
        return rawget(self, 'Value')
    end

    return Element[key]
end

local cloneref = cloneref or function(service) return service end
local services = {}
services.__index = function(self, index)
    local service = game:GetService(index)
    if not service then
        service = game:FindFirstChildOfClass(index)
    end
    rawset(self, index, service)
    
    return service and cloneref(service)
end
setmetatable(services, services)

local HttpService = services.HttpService
local UserInputService = services.UserInputService
local Players = services.Players
local workspace = services.Workspace
local Teams
pcall(function() Teams = services.Teams end)

local VERSION = '4.1.1'
local DEFAULT_ACCENT = Color3.fromRGB(177, 83, 226)
local RISKY_COLOR = Color3.fromRGB(255, 50, 50)
local NEXT_ID = 0

local SPACING = 7
local COLOR_W = 34
local KEY_W = 96
local CONTROL_FRACTION = 0.55 -- share of the row used by wide controls (slider/dropdown/input)

local MOUSE_BINDS = {
    MB1 = Enum.UserInputType.MouseButton1,
    MB2 = Enum.UserInputType.MouseButton2,
    MB3 = Enum.UserInputType.MouseButton3,
}

---------------------------------
-- helpers

local function newId(prefix)
    NEXT_ID += 1
    return string.format('%s_%d', prefix or 'item', NEXT_ID)
end

local function safeCallback(callback, ...)
    if type(callback) ~= 'function' then
        return
    end
    local ok, err = pcall(callback, ...)
    if not ok then
        warn('[ImGuiUI] Callback error: ' .. tostring(err))
    end
end

function cleanupObject(obj)
    local objType = typeof(obj)

    if objType == 'RBXScriptConnection' then
        obj:Disconnect()
    elseif objType == 'Instance' then
        obj:Destroy()
    elseif type(obj) == 'function' then
        obj()
    elseif type(obj) == 'thread' then
        task.cancel(obj)
    end
end

local function colorToArray(color, alpha)
    return { color.R, color.G, color.B, alpha or 1 }
end

local function normalizeColor(value)
    if typeof(value) == 'Color3' then
        return colorToArray(value, 1)
    end
    if type(value) == 'table' then
        return {
            math.clamp(tonumber(value[1]) or 1, 0, 1),
            math.clamp(tonumber(value[2]) or 1, 0, 1),
            math.clamp(tonumber(value[3]) or 1, 0, 1),
            math.clamp(tonumber(value[4]) or 1, 0, 1),
        }
    end
    return { 1, 1, 1, 1 }
end

local function cloneValue(value)
    if type(value) ~= 'table' then
        return value
    end
    local copy = {}
    for key, item in pairs(value) do
        copy[key] = cloneValue(item)
    end
    return copy
end

local function shallowCopy(t)
    local copy = {}
    for k, v in pairs(t or {}) do
        copy[k] = v
    end
    return copy
end

local function escapeFmt(text)
    return (tostring(text):gsub('%%', '%%%%'))
end

local function keyNameOf(value)
    if typeof(value) == 'EnumItem' then
        return value.Name
    end
    if type(value) == 'string' and value ~= '' then
        return value
    end
    return 'None'
end

local function inputToName(input)
    if input.UserInputType == Enum.UserInputType.Keyboard then
        if input.KeyCode == Enum.KeyCode.Unknown then
            return nil
        end
        return input.KeyCode.Name
    end
    for name, inputType in pairs(MOUSE_BINDS) do
        if input.UserInputType == inputType then
            return name
        end
    end
    return nil
end

local function inputMatches(input, name)
    if name == 'None' then
        return false
    end
    if MOUSE_BINDS[name] then
        return input.UserInputType == MOUSE_BINDS[name]
    end
    return input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode.Name == name
end

-- accepts (idx, props) or a single props table
local function parseArgs(idx, props)
    if type(idx) == 'table' and props == nil then
        props = idx
        idx = props.Idx or props.Id
    end
    props = shallowCopy(props)
    if props.Text == nil then
        props.Text = props.Name
    end
    props.Name = props.Text
    return idx, props
end

local function screenSize(ImGui)
    local ok, size = pcall(function()
        return ImGui.GetIO().DisplaySize
    end)
    if ok and typeof(size) == 'Vector2' and size.X > 0 then
        return size
    end
    ok, size = pcall(function()
        return ImGui.GetMainViewport().Size
    end)
    if ok and typeof(size) == 'Vector2' and size.X > 0 then
        return size
    end
    local camera = workspace.CurrentCamera
    return camera and camera.ViewportSize or Vector2.new(1280, 720)
end

---------------------------------
-- elements

function Element:OnChanged(func)
    table.insert(self.Changed, func)
    return self
end

function Element:_fire(...)
    safeCallback(self.Properties.Callback, ...)
    for _, func in ipairs(self.Changed) do
        safeCallback(func, ...)
    end
end

function Element:GetValue()
    return self.Value
end

function Element:Clean(obj)
    if self.Type ~= 'Toggle' then
        return
    end

    if obj ~= nil then
        if not self.Value then
            pcall(cleanupObject, obj)
            return obj
        end

        table.insert(self.Tasks, obj)
        return obj
    end

    for _, item in ipairs(self.Tasks) do
        pcall(cleanupObject, item)
    end

    table.clear(self.Tasks)
end

function Element:SetText(text)
    self.Text = tostring(text)
    self.Properties.Text = self.Text
    if self.Type == 'Label' or self.Type == 'SectionLabel' then
        self.Value = self.Text
    end
end

function Element:SetVisible(state)
    self.Visible = state ~= false
end

function Element:SetDisabled(state)
    self.Disabled = state == true
end

function Element:SetTooltip(text)
    self.Tooltip = text
end

function Element:Destroy()
    if self.Destroyed then
        return
    end
    self.Destroyed = true

    if self.Clean then
        pcall(self.Clean, self)
    end

    for _, connection in ipairs(self.Connections) do
        pcall(cleanupObject, connection)
    end
    table.clear(self.Connections)

    self.Listening = false

    if self.Library and self.Library.ListeningKeybind == self then
        self.Library.ListeningKeybind = nil
    end

    for _, addon in ipairs(self.Addons) do
        addon:Destroy()
    end
    table.clear(self.Addons)
end

function Element:AddColorPicker(idx, props)
    local addon = self.Owner:_makeWidget('ColorPicker', idx, props, self)
    table.insert(self.Addons, addon)
    return addon
end

function Element:AddKeyPicker(idx, props)
    local addon = self.Owner:_makeWidget('Keybind', idx, props, self)
    table.insert(self.Addons, addon)
    return addon
end

local function setupDropdown(element, props)
    element.Multi = props.Multi == true
    element.AllowNull = props.AllowNull == true
    element.SpecialType = props.SpecialType
    element.Values = cloneValue(props.Values or {})
    element.DisabledSet = {}
    for _, value in ipairs(props.DisabledValues or {}) do
        element.DisabledSet[value] = true
    end

    local function resolve(entry)
        if type(entry) == 'number' then
            return element.Values[entry]
        end
        return entry
    end

    if element.Multi then
        element.Value = {}
        if type(props.Default) == 'table' then
            for key, entry in pairs(props.Default) do
                if type(key) == 'number' then
                    local name = resolve(entry)
                    if name ~= nil then
                        element.Value[name] = true
                    end
                elseif entry then
                    element.Value[key] = true
                end
            end
        end
    else
        element.Value = resolve(props.Default)
    end

    function element:_validate()
        local lookup = {}
        for _, value in ipairs(self.Values) do
            lookup[value] = true
        end
        if self.Multi then
            for name in pairs(self.Value) do
                if not lookup[name] then
                    self.Value[name] = nil
                end
            end
        elseif self.Value ~= nil and not lookup[self.Value] then
            self.Value = nil
        end
    end

    function element:SetValues(values)
        self.Values = cloneValue(values or {})
        self:_validate()
    end

    function element:AddValues(values)
        if type(values) ~= 'table' then
            values = { values }
        end
        for _, value in ipairs(values) do
            if not table.find(self.Values, value) then
                table.insert(self.Values, value)
            end
        end
    end

    function element:AddValue(...)
        local args = { ... }
        if #args == 1 and type(args[1]) == 'table' then
            args = args[1]
        end
        self:AddValues(args)
    end

    function element:RemoveValues(values)
        if type(values) ~= 'table' then
            values = { values }
        end
        for _, value in ipairs(values) do
            local at = table.find(self.Values, value)
            if at then
                table.remove(self.Values, at)
            end
        end
        self:_validate()
    end

    function element:RemoveValue(...)
        local args = { ... }
        if #args == 1 and type(args[1]) == 'table' then
            args = args[1]
        end
        self:RemoveValues(args)
    end

    function element:SetValue(value, silent)
        if self.Multi then
            local new = {}
            if type(value) == 'table' then
                for key, entry in pairs(value) do
                    if type(key) == 'number' then
                        new[entry] = true
                    elseif entry then
                        new[key] = true
                    end
                end
            end
            self.Value = new
        else
            if type(value) == 'number' then
                value = self.Values[value]
            end
            self.Value = value
        end
        if not silent then
            self:_fire(self.Multi and cloneValue(self.Value) or self.Value)
        end
    end

    function element:GetActiveValues()
        if self.Multi then
            local list = {}
            for _, value in ipairs(self.Values) do
                if self.Value[value] then
                    table.insert(list, value)
                end
            end
            return list
        end
        return self.Value ~= nil and { self.Value } or {}
    end

    function element:SetDisabledValues(values)
        self.DisabledSet = {}
        self:AddDisabledValues(values)
    end

    function element:AddDisabledValues(values)
        if type(values) ~= 'table' then
            values = { values }
        end
        for _, value in ipairs(values) do
            self.DisabledSet[value] = true
        end
    end

    function element:AddDisabledValue(...)
        local args = { ... }
        if #args == 1 and type(args[1]) == 'table' then
            args = args[1]
        end
        self:AddDisabledValues(args)
    end

    function element:RemoveDisabledValues(values)
        if type(values) ~= 'table' then
            values = { values }
        end
        for _, value in ipairs(values) do
            self.DisabledSet[value] = nil
        end
    end

    function element:RemoveDisabledValue(...)
        local args = { ... }
        if #args == 1 and type(args[1]) == 'table' then
            args = args[1]
        end
        self:RemoveDisabledValues(args)
    end

    function element:_select(option, wasSelected)
        if self.Multi then
            local count = 0
            for _ in pairs(self.Value) do
                count += 1
            end
            if wasSelected and count <= 1 and not self.AllowNull then
                return
            end
            self.Value[option] = (not wasSelected) or nil
            self:_fire(cloneValue(self.Value))
        else
            if wasSelected then
                if not self.AllowNull then
                    return
                end
                self.Value = nil
            else
                self.Value = option
            end
            self:_fire(self.Value)
        end
    end

    function element:_refreshSpecial()
        local values = {}
        if self.SpecialType == 'Player' then
            for _, player in ipairs(Players:GetPlayers()) do
                if not (props.ExcludeLocalPlayer and player == Players.LocalPlayer) then
                    table.insert(values, player.Name)
                end
            end
        elseif self.SpecialType == 'Team' and Teams then
            for _, team in ipairs(Teams:GetTeams()) do
                table.insert(values, team.Name)
            end
        end
        table.sort(values)
        self.Values = values
        self:_validate()
    end

    if element.SpecialType then
        element:_refreshSpecial()
    end
end

local function setupSlider(element, props)
    element.Min = tonumber(props.Min) or 0
    element.Max = tonumber(props.Max) or 100
    local rounding = props.Rounding
    if rounding == nil then
        rounding = props.Integer == false and 1 or 0
    end
    element.Rounding = math.max(math.floor(rounding), 0)

    local function fix(value)
        value = tonumber(value) or element.Min
        local factor = 10 ^ element.Rounding
        value = math.floor(value * factor + 0.5) / factor
        return math.clamp(value, element.Min, element.Max)
    end

    element.Value = fix(props.Default or element.Min)

    function element:SetValue(value, silent)
        self.Value = fix(value)
        if not silent then
            self:_fire(self.Value)
        end
    end

    function element:SetMax(value)
        self.Max = tonumber(value) or self.Max
        self.Value = fix(self.Value)
    end

    function element:SetMin(value)
        self.Min = tonumber(value) or self.Min
        self.Value = fix(self.Value)
    end
end

local function setupInput(element, props)
    element.Value = tostring(props.Default or '')
    element.Buffer = element.Value

    function element:SetValue(text, silent)
        text = tostring(text or '')
        self.Value = text
        self.Buffer = text
        if not silent then
            self:_fire(text)
        end
    end
end

local function setupColor(element, props)
    local default = typeof(props.Default) == 'Color3' and props.Default or Color3.new(1, 1, 1)
    element.Transparency = props.Transparency
    element.Value = default
    element.Color = colorToArray(default, element.Transparency and (1 - element.Transparency) or 1)
    element.Hue, element.Sat, element.Vib = default:ToHSV()
    element.Title = props.Title

    function element:SetValueRGB(color, transparency)
        if typeof(color) ~= 'Color3' then
            return
        end
        if transparency ~= nil then
            self.Transparency = transparency
        end
        self.Value = color
        self.Hue, self.Sat, self.Vib = color:ToHSV()
        self.Color = colorToArray(color, self.Transparency and (1 - self.Transparency) or 1)
        self:_fire(self.Value, self.Transparency)
    end

    function element:SetValue(value, silent)
        local color, transparency = nil, nil
        if typeof(value) == 'Color3' then
            color = value
        elseif type(value) == 'table' then
            color = Color3.fromHSV(value[1] or 0, value[2] or 0, value[3] or 0)
            transparency = value[4]
        end
        if not color then
            return
        end
        if silent then
            local saved = self._fire
            self._fire = function() end
            self:SetValueRGB(color, transparency)
            self._fire = saved
            return
        end
        self:SetValueRGB(color, transparency)
    end

    function element:_applyArray(array)
        self.Color = normalizeColor(array)
        self.Value = Color3.new(self.Color[1], self.Color[2], self.Color[3])
        self.Hue, self.Sat, self.Vib = self.Value:ToHSV()
        if self.Transparency ~= nil then
            self.Transparency = 1 - self.Color[4]
        end
        self:_fire(self.Value, self.Transparency)
    end
end

local function setupKeybind(element, props, parent)
    local library = element.Library
    element.Parent = parent
    element.Value = keyNameOf(props.Default)
    element.Mode = props.Mode or 'Toggle'
    element.Toggled = false
    element.Held = false
    element.NoUI = props.NoUI == true
    element.Clicked = {}
    if not props.Text or props.Text == '' then
        element.Text = parent and parent.Text or 'Keybind'
    end

    function element:GetState()
        if self.Mode == 'Always' then
            return true
        end
        if props.SyncToggleState and self.Parent and self.Parent.Type == 'Toggle' then
            return self.Parent.Value
        end
        if self.Mode == 'Hold' then
            return self.Held
        end
        return self.Toggled
    end

    function element:OnClick(func)
        table.insert(self.Clicked, func)
    end

    function element:SetValue(data, silent)
        local key, mode = data, nil
        if type(data) == 'table' then
            key, mode = data[1], data[2]
        end
        if key ~= nil then
            self.Value = keyNameOf(key)
        end
        if mode == 'Always' or mode == 'Toggle' or mode == 'Hold' then
            self.Mode = mode
        end
        self.Toggled = false
        self.Held = false
        self.Listening = false
        if library.ListeningKeybind == self then
            library.ListeningKeybind = nil
        end
        if not silent then
            safeCallback(props.ChangedCallback, self.Value)
            self:_fire(self.Value)
        end
    end

    function element:DoClick()
        safeCallback(props.ClickCallback)
        for _, func in ipairs(self.Clicked) do
            safeCallback(func)
        end
        local parentToggle = self.Parent
        if props.SyncToggleState and parentToggle and parentToggle.Type == 'Toggle' then
            if self.Mode == 'Toggle' then
                parentToggle:SetValue(not parentToggle.Value)
            elseif self.Mode == 'Hold' then
                parentToggle:SetValue(true)
            end
        end
        safeCallback(props.Callback, self:GetState())
    end

    table.insert(element.Connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if library.Destroyed then
            return
        end

        if element.Listening then
            local name = inputToName(input)
            if not name then
                return
            end
            if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
                name = 'None'
            end
            element.Value = name
            element.Toggled = false
            element.Held = false
            element.Listening = false
            library.ListeningKeybind = nil
            safeCallback(props.ChangedCallback, name)
            element:_fire(name)
            return
        end

        if library.ListeningKeybind or gameProcessed then
            return
        end

        if inputMatches(input, element.Value) then
            element.Held = true
            if element.Mode == 'Toggle' then
                element.Toggled = not element.Toggled
            end
            element:DoClick()
        end
    end))

    table.insert(element.Connections, UserInputService.InputEnded:Connect(function(input)
        if library.Destroyed or not element.Held then
            return
        end
        if inputMatches(input, element.Value) then
            element.Held = false
            if element.Mode == 'Hold' then
                if props.SyncToggleState and element.Parent and element.Parent.Type == 'Toggle' then
                    element.Parent:SetValue(false)
                end
                safeCallback(props.Callback, element:GetState())
            end
        end
    end))
end

local function makeButtonRecord(root, props)
    local record = setmetatable({
        Id = newId('button'),
        Text = props.Text or 'Button',
        Func = props.Func or props.Callback,
        DoubleClick = props.DoubleClick == true,
        Tooltip = props.Tooltip,
        Disabled = props.Disabled == true,
        Root = root,
        Armed = 0,
    }, {
        __index = function(_, key)
            if key == 'SetText' then
                return function(self, text) self.Text = tostring(text) end
            elseif key == 'SetDisabled' then
                return function(self, state) self.Disabled = state == true end
            elseif key == 'SetTooltip' then
                return function(self, text) self.Tooltip = text end
            elseif key == 'AddButton' then
                return function(self, a, b) return self.Root:AddButton(a, b) end
            elseif key == 'SetVisible' then
                return function(self, state) self.Root.Visible = state ~= false end
            end
            return nil
        end,
    })
    return record
end

local function makeWidget(owner, kind, idx, props, parent)
    idx, props = parseArgs(idx, props)
    local library = owner.Library

    local element = setmetatable({
        Id = newId(kind),
        Idx = idx,
        Type = kind,
        Text = tostring(props.Text or kind),
        Properties = props,
        Library = library,
        Owner = owner,
        Visible = props.Visible ~= false,
        Disabled = props.Disabled == true,
        Tooltip = props.Tooltip,
        Changed = {},
        Addons = {},
        Connections = {},
        Tasks = {},
        Listening = false,
    }, Element)

    if kind == 'Toggle' then
        element.Value = props.Default == true

        function element:SetValue(value, silent)
            self.Value = value == true

            if not self.Value then
                self:Clean()
            end

            if not silent then
                self:_fire(self.Value)
            end
        end
    elseif kind == 'Slider' then
        setupSlider(element, props)
    elseif kind == 'Dropdown' then
        setupDropdown(element, props)
    elseif kind == 'Input' then
        setupInput(element, props)
    elseif kind == 'ColorPicker' then
        setupColor(element, props)
    elseif kind == 'Keybind' then
        setupKeybind(element, props, parent)
    elseif kind == 'Label' or kind == 'SectionLabel' then
        element.Value = element.Text
    elseif kind == 'Button' then
        element.Subs = {}
        element.Main = makeButtonRecord(element, props)
        function element:AddButton(a, b)
            local p = type(a) == 'table' and a or { Text = a, Func = b }
            local sub = makeButtonRecord(self, p)
            table.insert(self.Subs, sub)
            return sub
        end

        function element:SetText(text) self.Main.Text = tostring(text) end
        function element:SetDisabled(state) self.Main.Disabled = state == true end
        function element:SetTooltip(text) self.Main.Tooltip = text end
    end

    if kind == 'Toggle' then
        library.Toggles[idx or element.Id] = element
    elseif kind == 'Slider' or kind == 'Dropdown' or kind == 'Input'
        or kind == 'ColorPicker' or kind == 'Keybind' then
        library.Options[idx or element.Id] = element
    end

    if not parent then
        table.insert(owner.Elements, element)
    end
    return element
end

---------------------------------
-- section / groupbox

local WIDGET_METHODS = {}

local function exposeMethod(name, fn)
    Section[name] = fn
    WIDGET_METHODS[name] = true
end

function Section:_makeWidget(kind, idx, props, parent)
    return makeWidget(self, kind, idx, props, parent)
end

for _, kind in ipairs({ 'Toggle', 'Slider', 'Dropdown', 'Input', 'ColorPicker' }) do
    local fn = function(self, idx, props)
        return makeWidget(self, kind, idx, props)
    end
    exposeMethod(kind, fn)
    exposeMethod('Add' .. kind, fn)
end

do
    local function multi(self, idx, props)
        idx, props = parseArgs(idx, props)
        props.Multi = true
        return makeWidget(self, 'Dropdown', idx, props)
    end
    exposeMethod('MultiDropdown', multi)
    exposeMethod('AddMultiDropdown', multi)

    local function keybind(self, idx, props)
        return makeWidget(self, 'Keybind', idx, props)
    end
    exposeMethod('Keybind', keybind)
    exposeMethod('AddKeyPicker', keybind)

    local function button(self, a, b)
        local props = type(a) == 'table' and a or { Text = a, Func = b }
        return makeWidget(self, 'Button', nil, props)
    end
    exposeMethod('Button', button)
    exposeMethod('AddButton', button)

    local function label(self, a, b)
        local props
        if type(a) == 'table' then
            props = shallowCopy(a)
        else
            props = { Text = a, DoesWrap = b }
        end
        props.Text = tostring(props.Text or '')
        return makeWidget(self, 'Label', props.Idx, props)
    end
    exposeMethod('Label', label)
    exposeMethod('AddLabel', label)

    local function divider(self)
        return makeWidget(self, 'Divider', nil, {})
    end
    exposeMethod('AddDivider', divider)

    exposeMethod('Separator', function(self, text)
        if text and text ~= '' then
            return makeWidget(self, 'SectionLabel', nil, { Text = tostring(text) })
        end
        return makeWidget(self, 'Divider', nil, {})
    end)

    local function dependencyBox(self)
        local box = setmetatable({
            Id = newId('depbox'),
            Library = self.Library,
            Elements = {},
            Dependencies = {},
        }, Section)

        function box:SetupDependencies(dependencies)
            self.Dependencies = dependencies or {}
        end

        table.insert(self.Elements, {
            Type = 'DependencyBox',
            Id = box.Id,
            Box = box,
            Visible = true,
            Destroy = function() box:Destroy() end,
        })
        return box
    end
    exposeMethod('AddDependencyBox', dependencyBox)
end

function Section:Destroy()
    for _, element in ipairs(self.Elements) do
        element:Destroy()
    end
    table.clear(self.Elements)
end

function Tabbox:AddTab(name)
    local section = setmetatable({
        Id = newId('tabboxtab'),
        Name = name or 'Tab',
        Library = self.Library,
        Elements = {},
    }, Section)
    table.insert(self.Tabs, section)
    return section
end

function Tabbox:Destroy()
    for _, section in ipairs(self.Tabs) do
        section:Destroy()
    end
end

---------------------------------
-- tabs

function Tab:CreateSection(name, properties)
    properties = properties or {}

    local side = type(properties.Side) == 'string' and string.lower(properties.Side) or nil
    local sideColumn = (side == 'left' or side == 'l') and 1
        or (side == 'right' or side == 'r') and 2
    local column = sideColumn or math.clamp(tonumber(properties.Column) or 1, 1, 2)

    local section = setmetatable({
        Id = newId('section'),
        Name = name or 'Section',
        Column = column,
        Height = tonumber(properties.Height),
        Library = self.Library,
        Elements = {},
    }, Section)

    table.insert(self.Sections, section)
    return section
end

function Tab:AddLeftGroupbox(name)
    return self:CreateSection(name, { Side = 'left' })
end

function Tab:AddRightGroupbox(name)
    return self:CreateSection(name, { Side = 'right' })
end

local function createTabbox(tab, column)
    local tabbox = setmetatable({
        Id = newId('tabbox'),
        Column = column,
        Library = tab.Library,
        Tabs = {},
        IsTabbox = true,
    }, Tabbox)
    table.insert(tab.Sections, tabbox)
    return tabbox
end

function Tab:AddLeftTabbox()
    return createTabbox(self, 1)
end

function Tab:AddRightTabbox()
    return createTabbox(self, 2)
end

function Tab:_defaultSection()
    if not self.Default then
        self.Default = self:CreateSection(self.DefaultName or 'Main', { Side = 'left' })
    end
    return self.Default
end

-- forwards widget methods called on a tab to its default section
TabMeta.__index = function(self, key)
    local method = rawget(Tab, key)
    if method ~= nil then
        return method
    end
    if WIDGET_METHODS[key] then
        return function(tab, ...)
            return Section[key](tab:_defaultSection(), ...)
        end
    end
    return nil
end

---------------------------------
-- windows

function Window:SetOpen(state)
    self.Open = state == true
end

function Window:Toggle()
    self.Open = not self.Open
end

function Window:ToggleOpen()
    self.Open = not self.Open
end

function Window:SetTitle(title)
    self.Title = tostring(title)
end

function Window:SetSize(size)
    if typeof(size) == 'Vector2' then
        self.Size = size
        self.ApplySize = true
    end
end

function Window:SetPosition(position)
    if typeof(position) == 'Vector2' then
        self.Position = position
        self.ApplyPosition = true
    end
end

function Window:CreateTab(properties)
    if type(properties) == 'string' then
        properties = { Name = properties }
    end
    properties = properties or {}

    local tab = setmetatable({
        Id = newId('tab'),
        Name = properties.Name or 'Tab',
        Icon = properties.Icon,
        Library = self.Library,
        Sections = {},
    }, TabMeta)

    table.insert(self.Tabs, tab)
    return tab
end

Window.AddTab = Window.CreateTab

---------------------------------
-- library

local function tint(base, accent, t)
    return {
        base + (accent.R - base) * t,
        base + (accent.G - base) * t,
        base + (accent.B - base) * t,
        1,
    }
end

local function setStyle(ImGui, accent, theme)
    theme = theme or Themes.Default
    local style = ImGui.GetStyle()
    if not style then
        return
    end

    for name, value in pairs(theme.Metrics or Themes.Default.Metrics) do
        pcall(function() style[name] = value end)
    end

    local colors = (theme.Colors or Themes.Default.Colors)(accent, tint)
    for name, value in pairs(colors) do
        local index = ImGui.Col and ImGui.Col[name]
        if index ~= nil then
            pcall(function() style.Colors[index] = value end)
        end
    end
end

---------------------------------
-- addons
-- accepts an addon table (what notify.luau / ide.luau return) or a list of them from the same release build

local function isAddon(value)
    return type(value) == 'table' and type(value.Install) == 'function'
end

local function resolveAddons(value)
    if value == nil then
        return nil
    end

    if type(value) == 'function' then
        local ok, result = pcall(value)
        if not ok then
            warn('[ImGuiUI] Failed to run addon chunk: ' .. tostring(result))
            return nil
        end
        return resolveAddons(result)
    end

    if isAddon(value) then
        return value
    end

    if type(value) == 'table' and value[1] ~= nil then
        local list = {}
        for _, entry in ipairs(value) do
            local resolved = resolveAddons(entry)
            if resolved ~= nil then
                table.insert(list, resolved)
            end
        end
        return #list > 0 and list or nil
    end

    warn('[ImGuiUI] Ignoring invalid addon (got ' .. typeof(value) .. '). Pass the value returned by loadstring(game:HttpGet(addonUrl))().')
    return nil
end

function ImGuiUI.new(ImGui, config)
    assert(type(ImGui) == 'table', 'ImGuiUI.new expects the imgui-roblox module')
    config = config or {}

    local theme = config.Theme or Themes.Default
    if type(theme) == 'string' then
        theme = assert(Themes[theme], 'Unknown theme: ' .. theme)
    end

    if not ImGui.IsInitialized() then
        local addons = config.Addons or config.NotifyAddon

        -- the notify addon must come from the same release as imgui.luau and be linked during ImGui.Init()
        if addons == nil and config.DisableNotifyAddon ~= true then
            local ok, addonOrError = pcall(function()
                local source = game:HttpGet(
                    'https://github.com/lithium1on/imgui-roblox/releases/latest/download/notify.luau'
                )
                local loader = loadstring(source)
                assert(type(loader) == 'function', 'loadstring did not return a function')
                return loader()
            end)
            if ok then
                addons = addonOrError
            else
                warn('[ImGuiUI] Could not load the Notify addon: ' .. tostring(addonOrError))
            end
        end

        ImGui.Init({
            RenderMode = config.RenderMode or 'Auto',
            Theme = config.BaseTheme or 'Dark',
            Font = config.Font or 'Monospace',
            FontSize = config.FontSize or 13,
            Addons = resolveAddons(addons),
            Share = config.Share,
        })
    end

    local self = setmetatable({
        ImGui = ImGui,
        Theme = theme,
        Overrides = { Metrics = {}, Colors = {} },
        StyleControls = {},
        Look = { ToggleRounding = 2, ToggleCheck = true, WatermarkBorder = true },
        Windows = {},
        Overlays = {},
        Options = {},
        Toggles = {},
        UnloadCallbacks = {},
        NotifyAvailable = type(ImGui.InsertNotification) == 'function'
            and type(ImGui.RenderNotifications) == 'function',
        Destroyed = false,
        Unloaded = false,
        Accent = config.Accent or theme.Accent or DEFAULT_ACCENT,
        Visible = config.Visible ~= false,
        OnFrameConnection = nil,
    }, ImGuiUI)

    self:ApplyStyle()

    self.OnFrameConnection = ImGui.OnFrame(function()
        if self.Destroyed then
            return
        end

        if self.Visible then
            self:Render()
        end

        self:RenderOverlays()
        self:RenderWatermark()
        self:RenderNotifications()
    end)

    return self
end

function ImGuiUI:SetVisible(state)
    self.Visible = state == true
end

function ImGuiUI:Toggle()
    self.Visible = not self.Visible

    for _, window in ipairs(self.Windows) do
        if not window.Tabless then
            window.Open = self.Visible
        end
    end
end

function ImGuiUI:SetAccent(color)
    assert(typeof(color) == 'Color3', 'Color3 expected got '..typeof(color))
    self.Accent = color
    self:ApplyStyle()
end

function ImGuiUI:SetTheme(theme)
    if type(theme) == 'string' then
        theme = assert(Themes[theme], 'Unknown theme: ' .. theme)
    end
    self.Theme = theme
    self.Accent = theme.Accent or self.Accent
    self.Overrides = { Metrics = {}, Colors = {} }
    self:ApplyStyle()

    local colors = (theme.Colors or Themes.Default.Colors)(self.Accent, tint)
    for _, ctl in ipairs(self.StyleControls or {}) do
        if ctl.kind == 'metric' then
            local v = theme.Metrics[ctl.name] or Themes.Default.Metrics[ctl.name]
            if typeof(v) == 'Vector2' then v = v.X end
            if v ~= nil then ctl.element:SetValue(v, true) end
        elseif ctl.kind == 'color' then
            local c = colors[ctl.name]
            if c then ctl.element:SetValue(Color3.new(c[1], c[2], c[3]), true) end
        end
    end
    local accentPicker = self.Options.imguiAccent
    if accentPicker then accentPicker:SetValue(self.Accent, true) end
end

function ImGuiUI:ApplyStyle()
    setStyle(self.ImGui, self.Accent, self.Theme)

    local style = self.ImGui.GetStyle()
    if not style then return end

    for name, value in pairs(self.Overrides.Metrics) do
        pcall(function() style[name] = value end)
    end
    for name, value in pairs(self.Overrides.Colors) do
        local index = self.ImGui.Col and self.ImGui.Col[name]
        if index ~= nil then
            pcall(function() style.Colors[index] = value end)
        end
    end
end

function ImGuiUI:SetMetric(name, value)
    self.Overrides.Metrics[name] = value
    self:ApplyStyle()
end

function ImGuiUI:SetStyleColor(name, color, alpha)
    self.Overrides.Colors[name] = { color.R, color.G, color.B, alpha or 1 }
    self:ApplyStyle()
end

local NOTIFY_TYPES = {
    none = 'None',
    info = 'Info',
    success = 'Success',
    warning = 'Warning',
    error = 'Error',
}

-- lifetime is measured in seconds but the addon expects milliseconds
function ImGuiUI:Notify(kind, title, msg, lifetime)
    if not self.NotifyAvailable then
        warn('[ImGuiUI] Notify addon is unavailable. If ImGui was initialized before '
            .. 'ImGuiUI.new(), initialize it with Addons = NotifyAddon first; addons '
            .. 'cannot be attached after the context has already been initialized.')
        return false
    end

    local notifyType = NOTIFY_TYPES[string.lower(tostring(kind or 'info'))] or 'Info'
    local seconds = tonumber(lifetime)
    if seconds == nil then
        seconds = 3
    end

    self.ImGui.InsertNotification({
        Type = notifyType,
        Title = title ~= nil and tostring(title) or (notifyType ~= 'None' and notifyType or nil),
        Content = tostring(msg or ''),
        DismissTime = math.max(0, seconds * 1000),
    })

    return true
end

-- shorthands
for _, kind in ipairs({ 'Info', 'Success', 'Warning', 'Error' }) do
    ImGuiUI['Notify' .. kind] = function(self, title, msg, lifetime)
        return self:Notify(kind, title, msg, lifetime)
    end
end

function ImGuiUI:ClearNotifications()
    if self.NotifyAvailable and type(self.ImGui.ClearNotifications) == 'function' then
        self.ImGui.ClearNotifications()
    end
end

function ImGuiUI:Clean(obj)
    if obj then
        if self.Destroyed then
            cleanupObject(obj)
            return obj
        end

        table.insert(self.Tasks, obj)
        return obj
    end

    for _, item in ipairs(self.Tasks) do
        pcall(cleanupObject, item)
    end

    table.clear(self.Tasks)
end

function ImGuiUI:OnUnload(callback)
    table.insert(self.UnloadCallbacks, callback)
end

function ImGuiUI:AddOverlay(properties)
    properties = properties or {}

    local id = tostring(properties.Id or properties.Name or newId('overlay'))

    local position = properties.Position
    if type(position) == 'table' then
        position = Vector2.new(
            tonumber(position.X or position[1]) or 0,
            tonumber(position.Y or position[2]) or 0
        )
    end

    local backgroundTransparency = properties.BackgroundTransparency

    if backgroundTransparency == nil then
        backgroundTransparency = 1 - (properties.BgAlpha or 0.35)
    end

    local overlay = setmetatable({
        Id = id,
        ConfigId = id,

        Tasks = {},

        Title = tostring(properties.Title or properties.Name or 'Overlay'),
        Library = self,
        Position = typeof(position) == 'Vector2' and position or nil,
        Size = properties.Size,
        Flags = properties.Flags,

        BackgroundTransparency = math.clamp(backgroundTransparency, 0, 1),
        TextTransparency = math.clamp(properties.TextTransparency or 0, 0, 1),
        TextColor = properties.TextColor,
        Font = properties.Font,
        FontSize = properties.FontSize,

        Text = properties.Text,
        Draggable = properties.Draggable == true,
        Resizable = properties.Resizable == true,
        ClickThrough = properties.ClickThrough ~= false,

        Visible = properties.Visible ~= false,
        ApplyPosition = typeof(position) == 'Vector2',
        Render = properties.Render or properties.Callback,
        Destroyed = false,
    }, Overlay)

    table.insert(self.Overlays, overlay)
    return overlay
end

function ImGuiUI:CreateWindow(properties)
    properties = properties or {}

    local window = setmetatable({
        Id = newId('window'),
        Title = properties.Title or 'ImGuiUI',
        Subtitle = properties.Subtitle or ('ImGuiUI v' .. VERSION),
        Library = self,
        Size = properties.Size or Vector2.new(520, 575),
        Position = properties.Position,
        ApplySize = true,
        ApplyPosition = properties.Position ~= nil,
        Open = properties.AutoShow ~= false and properties.Open ~= false,
        Tabs = {},
        SelectedTab = 1,
    }, Window)

    table.insert(self.Windows, window)
    return window
end

---------------------------------
-- widget rendering

local function cursorX(ImGui)
    if ImGui.GetCursorPosX then
        return ImGui.GetCursorPosX()
    end
    return ImGui.GetCursorPos().X
end

local function availWidth(ImGui)
    local avail = ImGui.GetContentRegionAvail()
    if typeof(avail) == 'Vector2' then
        return avail.X
    end
    return tonumber(avail) or 200
end

local function frameHeight(ImGui)
    if ImGui.GetFrameHeight then
        return ImGui.GetFrameHeight()
    end
    return 22
end

local function textWidth(ImGui, text)
    if ImGui.CalcTextSize then
        local ok, size = pcall(ImGui.CalcTextSize, text)
        if ok and typeof(size) == 'Vector2' then
            return size.X
        end
    end
    return #text * 7
end

local function tooltip(ImGui, element)
    if element.Tooltip and ImGui.IsItemHovered() then
        ImGui.SetTooltip(tostring(element.Tooltip))
    end
end

local function beginRow(ImGui, element, rightWidth)
    local avail = availWidth(ImGui)
    local startX = cursorX(ImGui)
    local text = tostring(element.Text or '')

    ImGui.AlignTextToFramePadding()
    if element.Properties.Risky then
        ImGui.TextColored(RISKY_COLOR, text)
    else
        ImGui.Text(text)
    end
    tooltip(ImGui, element)

    local rightEdge = startX + avail
    local minX = startX + textWidth(ImGui, text) + SPACING
    local offset = math.max(rightEdge - rightWidth, minX)
    ImGui.SameLine(offset)
    return math.max(rightEdge - offset, 30)
end

local function renderColorSwatch(ImGui, element)
    local flags = ImGui.ColorEditFlags
    local swatchFlags = flags and flags.NoTooltip or 0
    local popupId = '##color_popup_' .. element.Id

    if ImGui.ColorButton('##swatch_' .. element.Id, element.Color, swatchFlags, Vector2.new(COLOR_W, 16)) then
        ImGui.OpenPopup(popupId)
    end

    if ImGui.BeginPopup(popupId) then
        ImGui.Text(tostring(element.Title or element.Text or 'Color'))
        ImGui.Separator()

        local pickerFlags = 0
        if flags then
            pickerFlags = flags.PickerHueWheel or 0
            if element.Transparency ~= nil then
                pickerFlags = bit32.bor(pickerFlags, flags.AlphaBar or 0)
            else
                pickerFlags = bit32.bor(pickerFlags, flags.NoAlpha or 0)
            end
        end

        local changed, value = ImGui.ColorPicker4('##wheel_' .. element.Id, element.Color, pickerFlags)
        if changed then
            element:_applyArray(value)
        end

        ImGui.Separator()
        ImGui.Text('RGB')
        ImGui.SameLine()

        local rgb = {
            math.floor(element.Color[1] * 255 + 0.5),
            math.floor(element.Color[2] * 255 + 0.5),
            math.floor(element.Color[3] * 255 + 0.5),
        }

        ImGui.SetNextItemWidth(58)
        local rChanged
        rChanged, rgb[1] = ImGui.InputInt('R##r_' .. element.Id, rgb[1], 1, 10)
        ImGui.SameLine()
        ImGui.SetNextItemWidth(58)
        local gChanged
        gChanged, rgb[2] = ImGui.InputInt('G##g_' .. element.Id, rgb[2], 1, 10)
        ImGui.SameLine()
        ImGui.SetNextItemWidth(58)
        local bChanged
        bChanged, rgb[3] = ImGui.InputInt('B##b_' .. element.Id, rgb[3], 1, 10)

        if rChanged or gChanged or bChanged then
            element:_applyArray({
                math.clamp(rgb[1], 0, 255) / 255,
                math.clamp(rgb[2], 0, 255) / 255,
                math.clamp(rgb[3], 0, 255) / 255,
                element.Color[4],
            })
        end

        if ImGui.Button((element.ShowHex and 'RGB' or 'HEX') .. '##hex_toggle_' .. element.Id) then
            element.ShowHex = not element.ShowHex
        end

        if element.ShowHex then
            local hex = string.format(
                '%02X%02X%02X',
                math.floor(element.Color[1] * 255 + 0.5),
                math.floor(element.Color[2] * 255 + 0.5),
                math.floor(element.Color[3] * 255 + 0.5)
            )

            ImGui.SameLine()
            ImGui.SetNextItemWidth(145)
            local hexChanged
            hexChanged, hex = ImGui.InputText('##hex_value_' .. element.Id, hex, 7)

            if hexChanged then
                local cleaned = string.gsub(hex, '#', '')
                if #cleaned == 6 and string.match(cleaned, '^[%x]+$') then
                    element:_applyArray({
                        tonumber(string.sub(cleaned, 1, 2), 16) / 255,
                        tonumber(string.sub(cleaned, 3, 4), 16) / 255,
                        tonumber(string.sub(cleaned, 5, 6), 16) / 255,
                        element.Color[4],
                    })
                end
            end
        end

        ImGui.EndPopup()
    end
end

local function renderKeyButton(ImGui, element)
    local keyName = 'None'
    if element.Listening then
        keyName = '...'
    elseif element.Value ~= 'None' then
        keyName = element.Value
    end

    if ImGui.Button('[' .. keyName .. ']##key_' .. element.Id, Vector2.new(KEY_W, 0)) then
        element.Listening = true
        element.Library.ListeningKeybind = element
    end

    if ImGui.IsItemHovered() then
        ImGui.SetTooltip('Mode: ' .. element.Mode .. '\nClick to bind (Esc/Backspace clears)\nRight click to change mode')
    end

    local popupId = '##keymode_' .. element.Id
    if not element.Listening then
        local ok, rightClicked = pcall(ImGui.IsItemClicked, 1)
        if ok and rightClicked then
            ImGui.OpenPopup(popupId)
        end
    end

    if ImGui.BeginPopup(popupId) then
        for _, mode in ipairs({ 'Always', 'Toggle', 'Hold' }) do
            if ImGui.Selectable(mode .. '##mode_' .. element.Id .. mode, element.Mode == mode) then
                element.Mode = mode
                element.Toggled = false
                element.Held = false
                safeCallback(element.Properties.ChangedCallback, element.Value)
                element:_fire(element.Value)
            end
        end
        ImGui.EndPopup()
    end
end

local function renderAddon(ImGui, addon)
    ImGui.PushID(addon.Id)
    if addon.Type == 'ColorPicker' then
        renderColorSwatch(ImGui, addon)
    else
        renderKeyButton(ImGui, addon)
    end
    ImGui.PopID()
end

local function visibleAddons(element)
    local list = {}
    for _, addon in ipairs(element.Addons) do
        if addon.Visible and not addon.NoUI then
            table.insert(list, addon)
        end
    end
    return list
end

local function addonsWidth(addons)
    local width = 0
    for _, addon in ipairs(addons) do
        width += (addon.Type == 'ColorPicker' and COLOR_W or KEY_W) + SPACING
    end
    return width
end

local function rgba(ImGui, r, g, b, a)
    return ImGui.COL32(
        math.floor(math.clamp(r, 0, 1) * 255 + 0.5),
        math.floor(math.clamp(g, 0, 1) * 255 + 0.5),
        math.floor(math.clamp(b, 0, 1) * 255 + 0.5),
        math.floor(math.clamp(a or 1, 0, 1) * 255 + 0.5)
    )
end

local function renderElement(ImGui, element)
    local kind = element.Type
    local properties = element.Properties
    local controlId = '##' .. element.Id
    local changed, value

    if kind == 'Button' then
        local buttons = { element.Main }
        for _, sub in ipairs(element.Subs) do
            table.insert(buttons, sub)
        end

        local total = availWidth(ImGui)
        local width = (total - SPACING * (#buttons - 1)) / #buttons

        for index, record in ipairs(buttons) do
            if index > 1 then
                ImGui.SameLine()
            end

            local armed = record.DoubleClick and (os.clock() - record.Armed) < 1
            local text = armed and 'Are you sure?' or record.Text

            if record.Disabled and ImGui.BeginDisabled then
                ImGui.BeginDisabled(true)
            end
            if ImGui.Button(tostring(text) .. '##' .. record.Id, Vector2.new(width, 0)) and not record.Disabled then
                if record.DoubleClick and not armed then
                    record.Armed = os.clock()
                else
                    record.Armed = 0
                    safeCallback(record.Func)
                end
            end
            if record.Disabled and ImGui.EndDisabled then
                ImGui.EndDisabled()
            end
            if record.Tooltip and ImGui.IsItemHovered() then
                ImGui.SetTooltip(tostring(record.Tooltip))
            end
        end

    elseif kind == 'Toggle' then
        local addons = visibleAddons(element)
        beginRow(ImGui, element, frameHeight(ImGui) + addonsWidth(addons))
        for _, addon in ipairs(addons) do
            renderAddon(ImGui, addon)
            ImGui.SameLine()
        end

        local accent = element.Library.Accent
        local size = frameHeight(ImGui)
        local min = ImGui.GetCursorScreenPos()
        local max = min + Vector2.new(size, size)

        local clicked = ImGui.InvisibleButton(controlId, Vector2.new(size, size))
        local hovered = ImGui.IsItemHovered()

        -- draw lists ignore disabled dimming, so alpha is applied manually
        local alpha = element.Disabled and 0.45 or 1

        local border = { 0.20, 0.20, 0.21 }
        local fill = { 0.105, 0.105, 0.11 }
        if element.Value then
            fill = { accent.R, accent.G, accent.B }
            border = { accent.R * 0.7, accent.G * 0.7, accent.B * 0.7 }
        elseif hovered and not element.Disabled then
            fill = {
                0.15 + (accent.R - 0.15) * 0.18,
                0.15 + (accent.G - 0.15) * 0.18,
                0.15 + (accent.B - 0.15) * 0.18,
            }
            border = { accent.R * 0.7, accent.G * 0.7, accent.B * 0.7 }
        end

        local drawList = ImGui.GetWindowDrawList()
        drawList:AddRectFilled(min, max, rgba(ImGui, border[1], border[2], border[3], alpha), 2)
        drawList:AddRectFilled(
            min + Vector2.new(1, 1),
            max - Vector2.new(1, 1),
            rgba(ImGui, fill[1], fill[2], fill[3], alpha),
            2
        )

        if element.Value then
            local checkColor = rgba(ImGui, 1, 1, 1, alpha)
            local p1 = min + Vector2.new(size * 0.25, size * 0.52)
            local p2 = min + Vector2.new(size * 0.43, size * 0.70)
            local p3 = min + Vector2.new(size * 0.75, size * 0.32)
            drawList:AddLine(p1, p2, checkColor, 2)
            drawList:AddLine(p2, p3, checkColor, 2)
        end

        if clicked and not element.Disabled then
            element:SetValue(not element.Value)
        end

    elseif kind == 'Slider' then
        local width
        local prefix = ''
        if properties.Compact then
            width = availWidth(ImGui)
            prefix = escapeFmt(element.Text) .. ': '
        else
            width = beginRow(ImGui, element, math.floor(availWidth(ImGui) * CONTROL_FRACTION))
        end

        local suffix = escapeFmt(properties.Suffix or '')
        local tail = suffix
        if not properties.HideMax then
            tail = suffix .. '/' .. escapeFmt(element.Max) .. suffix
        end

        ImGui.SetNextItemWidth(width)
        if element.Rounding == 0 then
            changed, value = ImGui.SliderInt(
                controlId,
                math.floor(element.Value),
                math.floor(element.Min),
                math.floor(element.Max),
                properties.Format or (prefix .. '%d' .. tail)
            )
        else
            changed, value = ImGui.SliderFloat(
                controlId,
                element.Value,
                element.Min,
                element.Max,
                properties.Format or (prefix .. '%.' .. element.Rounding .. 'f' .. tail)
            )
        end
        if changed then
            element:SetValue(value)
        end

    elseif kind == 'Dropdown' then
        if element.SpecialType then
            element:_refreshSpecial()
        end

        local width = beginRow(ImGui, element, math.floor(availWidth(ImGui) * CONTROL_FRACTION))
        ImGui.SetNextItemWidth(width)

        local preview = 'None'
        if element.Multi then
            local active = element:GetActiveValues()
            if #active > 0 then
                preview = table.concat(active, ', ')
            end
        elseif element.Value ~= nil then
            preview = tostring(element.Value)
        end

        if ImGui.BeginCombo(controlId, preview) then
            for index, option in ipairs(element.Values) do
                local selected
                if element.Multi then
                    selected = element.Value[option] == true
                else
                    selected = element.Value == option
                end
                local disabled = element.DisabledSet[option] == true
                local flags = 0
                if disabled and ImGui.SelectableFlags then
                    flags = ImGui.SelectableFlags.Disabled or 0
                end
                if ImGui.Selectable(tostring(option) .. '##opt_' .. index, selected, flags) and not disabled then
                    element:_select(option, selected)
                end
            end
            ImGui.EndCombo()
        end

    elseif kind == 'Input' then
        local width
        if element.Text ~= '' then
            width = beginRow(ImGui, element, math.floor(availWidth(ImGui) * CONTROL_FRACTION))
        else
            width = availWidth(ImGui)
        end
        ImGui.SetNextItemWidth(width)

        local maxLength = properties.MaxLength or 256
        local display = element.Buffer or element.Value
        if properties.Placeholder and ImGui.InputTextWithHint then
            changed, value = ImGui.InputTextWithHint(controlId, tostring(properties.Placeholder), display, maxLength)
        else
            changed, value = ImGui.InputText(controlId, display, maxLength)
        end

        if type(value) == 'string' then
            if properties.Numeric then
                value = (string.gsub(value, '[^%d%.%-]', ''))
            end
            element.Buffer = value
        end

        if properties.Finished then
            if ImGui.IsItemDeactivatedAfterEdit and ImGui.IsItemDeactivatedAfterEdit() then
                element:SetValue(element.Buffer)
            end
        elseif changed then
            element:SetValue(element.Buffer)
        end

    elseif kind == 'ColorPicker' then
        beginRow(ImGui, element, COLOR_W)
        renderColorSwatch(ImGui, element)

    elseif kind == 'Keybind' then
        beginRow(ImGui, element, KEY_W)
        renderKeyButton(ImGui, element)

    elseif kind == 'Label' then
        local addons = visibleAddons(element)
        if #addons > 0 then
            beginRow(ImGui, element, addonsWidth(addons) - SPACING)
            for index, addon in ipairs(addons) do
                if index > 1 then
                    ImGui.SameLine()
                end
                renderAddon(ImGui, addon)
            end
        elseif properties.DoesWrap then
            ImGui.TextWrapped(tostring(element.Value))
            tooltip(ImGui, element)
        else
            ImGui.Text(tostring(element.Value))
            tooltip(ImGui, element)
        end

    elseif kind == 'SectionLabel' then
        ImGui.SeparatorText(tostring(element.Value))

    elseif kind == 'Divider' then
        ImGui.Separator()
    end
end

local function dependenciesMet(box)
    for _, dependency in ipairs(box.Dependencies) do
        local object, expected = dependency[1], dependency[2]
        if not object or object.Value ~= expected then
            return false
        end
    end
    return true
end

local function renderElements(ImGui, list)
    for _, element in ipairs(list) do
        if element.Type == 'DependencyBox' then
            if dependenciesMet(element.Box) then
                renderElements(ImGui, element.Box.Elements)
            end
        elseif element.Visible then
            ImGui.PushID(element.Id)
            local disable = element.Disabled and ImGui.BeginDisabled ~= nil
            if disable then
                ImGui.BeginDisabled(true)
            end
            renderElement(ImGui, element)
            if disable and ImGui.EndDisabled then
                ImGui.EndDisabled()
            end
            ImGui.PopID()
        end
    end
end

local function childFlagsFor(ImGui, fixedHeight)
    local flags = ImGui.ChildFlags and ImGui.ChildFlags.Borders or 1
    if not fixedHeight and ImGui.ChildFlags and ImGui.ChildFlags.AutoResizeY then
        flags = bit32.bor(flags, ImGui.ChildFlags.AutoResizeY)
    end
    return flags
end

local function renderSection(ImGui, section)
    if section.IsTabbox then
        ImGui.BeginChild(section.Id, Vector2.new(0, 0), childFlagsFor(ImGui, false))
        if ImGui.BeginTabBar(section.Id .. '_tabs') then
            for _, sub in ipairs(section.Tabs) do
                if ImGui.BeginTabItem(tostring(sub.Name) .. '##' .. sub.Id) then
                    renderElements(ImGui, sub.Elements)
                    ImGui.EndTabItem()
                end
            end
            ImGui.EndTabBar()
        end
        ImGui.EndChild()
        return
    end

    ImGui.BeginChild(section.Id, Vector2.new(0, section.Height or 0), childFlagsFor(ImGui, section.Height ~= nil))
    -- sections with an empty name (panels) get no header
    if section.Name ~= '' then
        ImGui.Text(tostring(section.Name))
        ImGui.Separator()
    end
    renderElements(ImGui, section.Elements)
    ImGui.EndChild()
end

function Tab:Render(ImGui)
    if #self.Sections == 0 then
        ImGui.TextDisabled('This tab is empty.')
        return
    end

    if self.SingleColumn then
        for _, section in ipairs(self.Sections) do
            renderSection(ImGui, section)
        end
        return
    end

    if ImGui.BeginTable(self.Id .. '_layout', 2) then
        ImGui.TableNextColumn()
        for _, section in ipairs(self.Sections) do
            if section.Column == 1 then
                renderSection(ImGui, section)
            end
        end

        ImGui.TableNextColumn()
        for _, section in ipairs(self.Sections) do
            if section.Column == 2 then
                renderSection(ImGui, section)
            end
        end

        ImGui.EndTable()
    end
end

---------------------------------
-- mainframe

function ImGuiUI:Render()
    local ImGui = self.ImGui

    for _, window in ipairs(self.Windows) do
        if window.Open then
            if window.Position then
                ImGui.SetNextWindowPos(window.Position, window.ApplyPosition and ImGui.Cond.Always or ImGui.Cond.FirstUseEver)
                window.ApplyPosition = false
            end
            ImGui.SetNextWindowSize(window.Size, window.ApplySize and ImGui.Cond.Always or ImGui.Cond.FirstUseEver)
            window.ApplySize = false

            local visible
            visible, window.Open = ImGui.Begin(window.Title .. '##' .. window.Id, window.Open)

            -- panels track their own position and size so configs can save them
            local okPos, pos = pcall(ImGui.GetWindowPos)
            if okPos and typeof(pos) == 'Vector2' then
                window.Position = pos
            end
            -- skipped while collapsed so the title bar height is not saved as the size
            if visible then
                local okSize, size = pcall(ImGui.GetWindowSize)
                if okSize and typeof(size) == 'Vector2' then
                    window.Size = size
                end
            end
            
            if not window.Open and not window.Tabless then
                self.Visible = false
            end

            if visible then
                if window.Tabless then
                    if window.OnRender then
                        safeCallback(window.OnRender, ImGui, window)
                    end
                    local tab = window.MainTab
                    if tab and (#tab.Sections > 0 or not window.OnRender) then
                        tab:Render(ImGui)
                    end
                else
                    ImGui.TextColored(self.Accent, window.Subtitle)
                    ImGui.Separator()

                    if #window.Tabs > 0 and ImGui.BeginTabBar(window.Id .. '_tabs') then
                        for _, tab in ipairs(window.Tabs) do
                            local tabLabel = tab.Name
                            if tab.Icon and tab.Icon ~= '' then
                                tabLabel = tostring(tab.Icon) .. '  ' .. tabLabel
                            end

                            if ImGui.BeginTabItem(tabLabel .. '##' .. tab.Id) then
                                tab:Render(ImGui)
                                ImGui.EndTabItem()
                            end
                        end
                        ImGui.EndTabBar()
                    else
                        ImGui.TextDisabled('Create a tab to add content.')
                    end
                end
            end

            ImGui.End()
        end
    end

end

local function pushVar(ImGui, name, value)
    if ImGui.StyleVar and ImGui.StyleVar[name] ~= nil and ImGui.PushStyleVar then
        return pcall(ImGui.PushStyleVar, ImGui.StyleVar[name], value) and 1 or 0
    end
    return 0
end

local function pushColor(ImGui, name, color)
    if ImGui.Col and ImGui.Col[name] ~= nil and ImGui.PushStyleColor then
        return pcall(ImGui.PushStyleColor, ImGui.Col[name], color) and 1 or 0
    end
    return 0
end

local function windowFlags(ImGui)
    local flags = 0
    local names = {
        'NoTitleBar', 'NoResize', 'NoMove', 'NoScrollbar', 'NoCollapse',
        'NoSavedSettings', 'NoFocusOnAppearing', 'NoNav', 'NoDocking',
        'NoInputs', 'NoBringToFrontOnFocus',
    }
    for _, name in ipairs(names) do
        local flag = ImGui.WindowFlags and ImGui.WindowFlags[name]
        if flag then
            flags = bit32.bor(flags, flag)
        end
    end
    return flags
end

---------------------------------
-- overlays
-- reminder: needs updating later

local function resolveOverlayFlags(ImGui, flags)
    if type(flags) == 'number' then
        return flags
    end

    if type(flags) ~= 'table' then
        flags = {
            'NoDecoration',
            'AlwaysAutoResize',
            'NoSavedSettings',
            'NoFocusOnAppearing',
            'NoNav',
            'NoInputs',
        }
    end

    local result = 0

    for _, name in ipairs(flags) do
        local flag = type(name) == 'number'
            and name
            or ImGui.WindowFlags and ImGui.WindowFlags[name]

        if flag then
            result = bit32.bor(result, flag)
        end
    end

    return result
end

local function getOverlayTextColor(ImGui, color, transparency)
    if typeof(color) == 'Color3' then
        return ImGui.COL32(
            math.floor(color.R * 255),
            math.floor(color.G * 255),
            math.floor(color.B * 255),
            math.floor((1 - transparency) * 255)
        )
    end

    return color or ImGui.COL32(255, 255, 255, math.floor((1 - transparency) * 255))
end

function ImGuiUI:RenderOverlays()
    local ImGui = self.ImGui

    for _, overlay in ipairs(self.Overlays) do
        if overlay.Visible and not overlay.Destroyed then
            if overlay.ApplyPosition and overlay.Position then
                ImGui.SetNextWindowPos(
                    overlay.Position,
                    ImGui.Cond.Always
                )
                overlay.ApplyPosition = false
            elseif overlay.Position then
                ImGui.SetNextWindowPos(
                    overlay.Position,
                    ImGui.Cond.FirstUseEver
                )
            end

            if overlay.Size then
                ImGui.SetNextWindowSize(
                    overlay.Size,
                    ImGui.Cond.FirstUseEver
                )
            end

            if ImGui.SetNextWindowBgAlpha then
                ImGui.SetNextWindowBgAlpha(1 - overlay.BackgroundTransparency)
            end

            local flags = overlay.Flags
            if type(flags) ~= 'number' then
                flags = {
                    'NoSavedSettings',
                    'NoFocusOnAppearing',
                    'NoNav',
                }

                if not overlay.Draggable then
                    table.insert(flags, 'NoDecoration')
                    table.insert(flags, 'NoMove')
                end

                if not overlay.Resizable then
                    table.insert(flags, 'NoResize')
                end

                if overlay.ClickThrough then
                    table.insert(flags, 'NoInputs')
                end

                if type(overlay.Flags) == 'table' then
                    flags = overlay.Flags
                end
            end

            flags = resolveOverlayFlags(ImGui, flags)

            local visible = ImGui.Begin(
                overlay.Title .. '##' .. overlay.Id,
                nil,
                flags
            )

            if visible then
                local pushedColor = false
                local pushedFont = false

                if ImGui.PushStyleColor and ImGui.Col and ImGui.Col.Text then
                    ImGui.PushStyleColor(
                        ImGui.Col.Text,
                        getOverlayTextColor(ImGui, overlay.TextColor, overlay.TextTransparency)
                    )
                    pushedColor = true
                end

                if overlay.Font and ImGui.PushFont then
                    ImGui.PushFont(overlay.Font, overlay.FontSize)
                    pushedFont = true
                end

                if overlay.Text then
                    ImGui.Text(tostring(overlay.Text))
                end

                if type(overlay.Render) == 'function' then
                    safeCallback(overlay.Render, ImGui, overlay)
                end

                if pushedFont then
                    ImGui.PopFont()
                end

                if pushedColor then
                    ImGui.PopStyleColor(1)
                end
            end

            local ok, position = pcall(ImGui.GetWindowPos)
            if ok and typeof(position) == 'Vector2' then
                overlay.Position = position
            end

            ImGui.End()
        end
    end
end

---------------------------------
-- watermark

function ImGuiUI:SetWatermark(text)
    self.WatermarkText = text ~= nil and tostring(text) or nil
end

function ImGuiUI:SetWatermarkVisibility(state)
    self.WatermarkVisible = state == true
end

function ImGuiUI:SetWatermarkPosition(position)
    if typeof(position) == 'Vector2' then
        self.WatermarkPosition = position
        self.WatermarkApplyPosition = true
    end
end

function ImGuiUI:SetWatermarkRounding(value)
    self.WatermarkRounding = math.clamp(tonumber(value) or 2, 0, 20)
end

function ImGuiUI:SetWatermarkDraggable(state)
    self.WatermarkDraggable = state ~= false
end

function ImGuiUI:RenderWatermark()
    local text = self.WatermarkText
    if not text or text == '' or self.WatermarkVisible == false then
        return
    end

    local ImGui = self.ImGui

    local names = {
        'NoTitleBar', 'NoResize', 'NoScrollbar', 'NoScrollWithMouse',
        'NoCollapse', 'AlwaysAutoResize', 'NoSavedSettings',
        'NoFocusOnAppearing', 'NoNav',
    }
    if self.WatermarkDraggable == false then
        table.insert(names, 'NoMove')
        table.insert(names, 'NoInputs')
    end

    local flags = 0
    for _, name in ipairs(names) do
        local flag = ImGui.WindowFlags and ImGui.WindowFlags[name]
        if flag then
            flags = bit32.bor(flags, flag)
        end
    end

    local position = self.WatermarkPosition or Vector2.new(10, 10)
    if self.WatermarkApplyPosition then
        ImGui.SetNextWindowPos(position, ImGui.Cond.Always)
        self.WatermarkApplyPosition = false
    else
        ImGui.SetNextWindowPos(position, ImGui.Cond.FirstUseEver)
    end

    if ImGui.SetNextWindowBgAlpha then
        ImGui.SetNextWindowBgAlpha(0.95)
    end

    local vars = pushVar(ImGui, 'WindowPadding', Vector2.new(8, 6)) + pushVar(ImGui, 'WindowRounding', self.WatermarkRounding or 2) + pushVar(ImGui, 'WindowBorderSize', 1)
    local colors = pushColor(ImGui, 'Border', colorToArray(self.Accent))

    ImGui.Begin('##watermark', nil, flags)
    ImGui.Text(text)

    local ok, pos = pcall(ImGui.GetWindowPos)
    if ok and typeof(pos) == 'Vector2' then
        self.WatermarkPosition = pos
    end

    ImGui.End()

    if colors > 0 then ImGui.PopStyleColor(colors) end
    if vars > 0 then ImGui.PopStyleVar(vars) end
end

---------------------------------
-- notifications

function ImGuiUI:RenderNotifications()
    if self.NotifyAvailable then
        self.ImGui.RenderNotifications()
    end
end

---------------------------------
-- configuration (keyed by element idx, options and toggles)

function ImGuiUI:ExportConfig()
    local data = {
        Version = VERSION,
        Toggles = {},
        Options = {},
        Overlays = {},
    }

    for idx, toggle in pairs(self.Toggles) do
        if not toggle.Properties.NoConfig then
            data.Toggles[idx] = toggle.Value
        end
    end

    for idx, option in pairs(self.Options) do
        if not option.Properties.NoConfig then
            local kind = option.Type
            if kind == 'ColorPicker' then
                data.Options[idx] = { option.Value.R, option.Value.G, option.Value.B, option.Transparency }
            elseif kind == 'Keybind' then
                data.Options[idx] = { option.Value, option.Mode }
            else
                data.Options[idx] = cloneValue(option.Value)
            end
        end
    end

    for _, overlay in ipairs(self.Overlays) do
        if overlay.Position then
            data.Overlays[overlay.ConfigId] = {
                X = overlay.Position.X,
                Y = overlay.Position.Y,
            }
        end
    end

    data.Panels = {}
    for _, window in ipairs(self.Windows) do
        if window.Tabless and window.ConfigId and window.Position then
            data.Panels[window.ConfigId] = {
                X = window.Position.X,
                Y = window.Position.Y,
                W = window.Size.X,
                H = window.Size.Y,
            }
        end
    end

    if self.WatermarkPosition then
        data.Watermark = { X = self.WatermarkPosition.X, Y = self.WatermarkPosition.Y }
    end

    return HttpService:JSONEncode(data)
end

function ImGuiUI:ImportConfig(json)
    local ok, decoded = pcall(function()
        return HttpService:JSONDecode(json)
    end)

    if not ok or type(decoded) ~= 'table' or type(decoded.Options) ~= 'table' then
        return false, 'Invalid ImGuiUI configuration'
    end

    for idx, value in pairs(decoded.Toggles or {}) do
        local toggle = self.Toggles[idx]
        if toggle and not toggle.Properties.NoConfig then
            toggle:SetValue(value)
        end
    end

    for idx, value in pairs(decoded.Options) do
        local option = self.Options[idx]
        if option and not option.Properties.NoConfig then
            if option.Type == 'ColorPicker' and type(value) == 'table' then
                option:SetValueRGB(Color3.new(value[1] or 1, value[2] or 1, value[3] or 1), value[4])
            else
                option:SetValue(value)
            end
        end
    end

    for _, overlay in ipairs(self.Overlays) do
        local saved = decoded.Overlays
            and decoded.Overlays[overlay.ConfigId]

        if type(saved) == 'table' then
            overlay:SetPosition(saved)
        end
    end

    if type(decoded.Panels) == 'table' then
        local screen = screenSize(self.ImGui)
        for _, window in ipairs(self.Windows) do
            local saved = window.Tabless and decoded.Panels[window.ConfigId]
            if type(saved) == 'table' then
                -- clamped so a config from a bigger screen can't leave a panel off-screen
                window:SetPosition(Vector2.new(
                    math.clamp(tonumber(saved.X) or 0, 0, math.max(screen.X - 80, 0)),
                    math.clamp(tonumber(saved.Y) or 0, 0, math.max(screen.Y - 40, 0))
                ))
                if saved.W and saved.H then
                    window:SetSize(Vector2.new(
                        math.max(tonumber(saved.W) or 300, 120),
                        math.max(tonumber(saved.H) or 300, 60)
                    ))
                end
            end
        end
    end

    if type(decoded.Watermark) == 'table' then
        self:SetWatermarkPosition(Vector2.new(
            tonumber(decoded.Watermark.X) or 10,
            tonumber(decoded.Watermark.Y) or 10
        ))
    end

    return true
end

---------------------------------
-- cleanup

function ImGuiUI:Unload(shutdownImGui)
    self:Clean()
    self:Destroy(shutdownImGui)
end

function ImGuiUI:Destroy(shutdownImGui)
    if self.Destroyed then
        return
    end

    self.Destroyed = true
    self.Unloaded = true
    self.ListeningKeybind = nil

    for _, callback in ipairs(self.UnloadCallbacks) do
        safeCallback(callback)
    end

    for _, window in ipairs(self.Windows) do
        for _, tab in ipairs(window.Tabs) do
            for _, section in ipairs(tab.Sections) do
                section:Destroy()
            end
        end
    end

    for _, overlay in ipairs(self.Overlays) do
        overlay.Destroyed = true
    end
    table.clear(self.Overlays)

    if self.OnFrameConnection and type(self.OnFrameConnection.Disconnect) == 'function' then
        self.OnFrameConnection:Disconnect()
    end

    if shutdownImGui == true then
        self.ImGui.Shutdown()
    end
end

---------------------------------
-- file system configs

ImGuiUI.ConfigFolder = ImGuiUI.ConfigFolder or 'ImGuiUI/configs'

local function hasFs()
    return type(writefile) == 'function' and type(readfile) == 'function' and type(isfile) == 'function' and type(isfolder) == 'function' and type(makefolder) == 'function'
end

local function ensureFolder(path)
    local current = ''
    for part in string.gmatch(path, '[^/\\]+') do
        current = current == '' and part or (current .. '/' .. part)
        if not isfolder(current) then
            makefolder(current)
        end
    end
end

-- letters, numbers, spaces, - and _ only (keeps names from escaping the folder)
local function cleanConfigName(name)
    local cleaned = string.gsub(tostring(name or ''), '[^%w _%-]', '')
    cleaned = string.match(cleaned, '^%s*(.-)%s*$')
    if cleaned == '' then
        return nil
    end
    return cleaned
end

function ImGuiUI:SetConfigFolder(path)
    self.ConfigFolder = (string.gsub(tostring(path), '[\\/]+$', ''))
end

function ImGuiUI:_configPath(name)
    return self.ConfigFolder .. '/' .. name .. '.json'
end

function ImGuiUI:ListConfigs()
    local list = {}
    if not hasFs() or type(listfiles) ~= 'function' or not isfolder(self.ConfigFolder) then
        return list
    end

    local ok, files = pcall(listfiles, self.ConfigFolder)
    if not ok or type(files) ~= 'table' then
        return list
    end

    for _, path in ipairs(files) do
        local name = string.match(path, '([^/\\]+)%.json$')
        if name then
            table.insert(list, name)
        end
    end

    table.sort(list)
    return list
end

-- all of these return (ok, nameOrError)
function ImGuiUI:SaveConfig(name)
    if not hasFs() then
        return false, 'File system functions are not available in this executor'
    end

    name = cleanConfigName(name)
    if not name then
        return false, 'Invalid config name'
    end

    local ok, err = pcall(function()
        ensureFolder(self.ConfigFolder)
        writefile(self:_configPath(name), self:ExportConfig())
    end)

    if not ok then
        return false, tostring(err)
    end
    return true, name
end

function ImGuiUI:LoadConfig(name)
    if not hasFs() then
        return false, 'File system functions are not available in your executor'
    end

    name = cleanConfigName(name)
    if not name then
        return false, 'Invalid config name'
    end

    local path = self:_configPath(name)
    if not isfile(path) then
        return false, 'Config "' .. name .. '" does not exist'
    end

    local ok, content = pcall(readfile, path)
    if not ok then
        return false, tostring(content)
    end

    local imported, err = self:ImportConfig(content)
    if not imported then
        return false, err
    end
    return true, name
end

function ImGuiUI:DeleteConfig(name)
    if not hasFs() or type(delfile) ~= 'function' then
        return false, 'delfile is not available in your executor'
    end

    name = cleanConfigName(name)
    if not name then
        return false, 'Invalid config name'
    end

    local path = self:_configPath(name)
    if not isfile(path) then
        return false, 'Config "' .. name .. '" does not exist'
    end

    local ok, err = pcall(delfile, path)
    if not ok then
        return false, tostring(err)
    end

    if self:GetAutoLoad() == name then
        self:SetAutoLoad(nil)
    end
    return true, name
end

-- autoload (stores the config name in <folder>/autoload.txt)

function ImGuiUI:GetAutoLoad()
    if not hasFs() then
        return nil
    end

    local path = self.ConfigFolder .. '/autoload.txt'
    if isfile(path) then
        local ok, content = pcall(readfile, path)
        if ok then
            return cleanConfigName(content)
        end
    end
    return nil
end

function ImGuiUI:SetAutoLoad(name) -- nil clears it
    if not hasFs() then
        return false, 'File system functions are not available in this executor'
    end

    local cleaned = name ~= nil and cleanConfigName(name) or nil
    if name ~= nil and not cleaned then
        return false, 'Invalid config name'
    end

    local ok, err = pcall(function()
        ensureFolder(self.ConfigFolder)
        writefile(self.ConfigFolder .. '/autoload.txt', cleaned or '')
    end)

    if not ok then
        return false, tostring(err)
    end
    return true, cleaned
end

function ImGuiUI:LoadAutoLoad()
    local name = self:GetAutoLoad()
    if not name then
        return false, 'No autoload config set'
    end
    return self:LoadConfig(name)
end

---------------------------------
-- panels (tabless windows)

local panelMeta = {}
panelMeta.__index = function(self, key)
    -- widget methods go to the panel's single tab, everything else to window
    if not WIDGET_METHODS[key] then
        local own = Window[key]
        if own ~= nil then
            return own
        end
    end

    local tab = rawget(self, 'MainTab')
    if not tab then
        return nil
    end

    local member = tab[key]
    if type(member) == 'function' then
        return function(_, ...)
            return member(tab, ...)
        end
    end
    return member
end

function ImGuiUI:CreatePanel(properties)
    properties = properties or {}

    local window = self:CreateWindow({
        Title = properties.Title or 'Panel',
        Size = properties.Size or Vector2.new(320, 360),
        Position = properties.Position,
        Open = properties.Open,
    })

    window.Tabless = true
    window.ConfigId = tostring(properties.Id or properties.Title or window.Id)
    window.OnRender = properties.OnRender or properties.Render
    setmetatable(window, panelMeta)

    local tab = Window.CreateTab(window, { Name = 'Main' })
    tab.SingleColumn = properties.Columns ~= 2
    tab.DefaultName = properties.Header or ''
    window.MainTab = tab

    return window
end

-- presets open by default
local function presetPanel(library, properties, title, size)
    properties = shallowCopy(properties)
    properties.Title = properties.Title or title
    properties.Size = properties.Size or size
    if properties.Open == nil then
        properties.Open = true
    end
    return library:CreatePanel(properties)
end

---------------------------------
-- config panel

function ImGuiUI:CreateConfigPanel(properties)
    local library = self
    local panel = presetPanel(self, properties, 'configs', Vector2.new(300, 380))
    local list, autoLabel, refresh

    local function say(ok, text)
        if library.NotifyAvailable then
            library:Notify(ok and 'success' or 'error', 'Configs', text, 3)
        elseif not ok then
            warn('[ImGuiUI] ' .. tostring(text))
        end
    end

    local function selectedName()
        local name = list.Value
        if not name then
            say(false, 'Select a config first')
        end
        return name
    end

    -- runs fn(name) on the selected config and reports the result
    local function withSelected(fn, doneText, refreshAfter)
        local name = selectedName()
        if not name then
            return
        end
        local ok, res = fn(name)
        say(ok, ok and (doneText .. ' "' .. tostring(name) .. '"') or res)
        if refreshAfter then
            refresh()
        end
    end

    panel:Separator('Create')
    local nameInput = panel:AddInput(nil, { Text = 'Name', Placeholder = 'config name', NoConfig = true })
    panel:AddButton({ Text = 'Create config', Func = function()
        local ok, res = library:SaveConfig(nameInput.Value)
        if ok then
            say(true, 'Saved "' .. res .. '"')
            nameInput:SetValue('', true)
            refresh()
            list:SetValue(res, true)
        else
            say(false, res)
        end
    end })

    panel:Separator('Existing')
    list = panel:AddDropdown(nil, {
        Text = 'Config',
        Values = library:ListConfigs(),
        AllowNull = true,
        NoConfig = true,
    })

    local loadRow = panel:AddButton({ Text = 'Load', Func = function()
        withSelected(function(name) return library:LoadConfig(name) end, 'Loaded')
    end })
    loadRow:AddButton({ Text = 'Overwrite', DoubleClick = true, Func = function()
        withSelected(function(name) return library:SaveConfig(name) end, 'Overwrote')
    end })

    local deleteRow = panel:AddButton({ Text = 'Delete', DoubleClick = true, Func = function()
        withSelected(function(name) return library:DeleteConfig(name) end, 'Deleted', true)
    end })
    deleteRow:AddButton({ Text = 'Refresh', Func = function() refresh() end })

    panel:Separator('Autoload')
    autoLabel = panel:AddLabel('Autoload: none')
    local autoRow = panel:AddButton({ Text = 'Set autoload', Func = function()
        withSelected(function(name) return library:SetAutoLoad(name) end, 'Autoload set to', true)
    end })
    autoRow:AddButton({ Text = 'Clear', Func = function()
        library:SetAutoLoad(nil)
        refresh()
    end })

    panel:AddButton({ Text = 'Unload menu', Func = function()
        self:Unload()
    end })

    refresh = function()
        list:SetValues(library:ListConfigs())
        autoLabel:SetText('Autoload: ' .. (library:GetAutoLoad() or 'none'))
    end
    refresh()

    return panel
end

---------------------------------
-- appearance panel

function ImGuiUI:CreateAppearancePanel(properties)
    local library = self
    local panel = presetPanel(self, properties, 'appearance', Vector2.new(300, 340))

    local watermark
    local watermarkDraggable
    local watermarkRounding
    local watermarkTitle
    local watermarkFields
    local watermarkMultiline
    local watermarkResetPosition

    local menuKeybind
    local sortGui
    
    panel:Separator('Theme')
    panel:AddColorPicker('imguiAccent', {
        Text = 'Accent color',
        Default = library.Accent,
        Callback = function(color) library:SetAccent(color) end,
    })

    if library.Themes or Themes then
        local names = {}
        for name in pairs(Themes) do table.insert(names, name) end
        table.sort(names)

        panel:AddDropdown('imguiTheme', {
            Text = 'Theme',
            Values = names,
            Default = 'Default',
            Callback = function(name) library:SetTheme(name) end,
        })
    end

    panel:Separator('Shape')

    local function metricSlider(idx, text, name, min, max, default)
        local el = panel:AddSlider(idx, {
            Text = text, Min = min, Max = max, Default = default, HideMax = true,
            Callback = function(v) library:SetMetric(name, v) end,
        })
        table.insert(library.StyleControls, { element = el, kind = 'metric', name = name })
    end

    metricSlider('imguiWindowRounding', 'Window rounding', 'WindowRounding', 0, 14, 2)
    metricSlider('imguiFrameRounding',  'Frame rounding',  'FrameRounding',  0, 12, 2)
    metricSlider('imguiGrabRounding',   'Grab rounding',   'GrabRounding',   0, 12, 1)
    metricSlider('imguiTabRounding',    'Tab rounding',    'TabRounding',    0, 12, 3)
    metricSlider('imguiScrollRounding', 'Scrollbar rounding', 'ScrollbarRounding', 0, 12, 2)
    metricSlider('imguiScrollSize',     'Scrollbar size',  'ScrollbarSize',  6, 20, 10)
    metricSlider('imguiWindowBorder',   'Window border',   'WindowBorderSize', 0, 2, 1)
    metricSlider('imguiFrameBorder',    'Frame border',    'FrameBorderSize',  0, 2, 1)

    panel:Separator('Spacing')

    local function vec2Slider(idx, text, name, default)
        panel:AddSlider(idx, {
            Text = text, Min = 0, Max = 20, Default = default, HideMax = true,
            Callback = function(v) library:SetMetric(name, Vector2.new(v, v)) end,
        })
        table.insert(library.StyleControls, { element = el, kind = 'metric', name = name })
    end

    vec2Slider('imguiWindowPadding', 'Window padding', 'WindowPadding', 10)
    vec2Slider('imguiFramePadding',  'Frame padding',  'FramePadding',  5)
    vec2Slider('imguiItemSpacing',   'Item spacing',   'ItemSpacing',   6)

    panel:Separator('Colors')

    local function colorOption(idx, text, name, default)
        panel:AddColorPicker(idx, {
            Text = text, Default = default,
            Callback = function(c) library:SetStyleColor(name, c) end,
        })
        table.insert(library.StyleControls, { element = el, kind = 'color', name = name })
    end

    colorOption('imguiWindowBg', 'Window background', 'WindowBg', Color3.fromRGB(14, 14, 15))
    colorOption('imguiChildBg',  'Section background', 'ChildBg',  Color3.fromRGB(19, 19, 20))
    colorOption('imguiFrameBg',  'Control background', 'FrameBg',  Color3.fromRGB(27, 27, 28))
    colorOption('imguiBorder',   'Border',             'Border',   Color3.fromRGB(51, 51, 54))
    colorOption('imguiText',     'Text',               'Text',     Color3.fromRGB(214, 214, 219))
    colorOption('imguiTextDim',  'Disabled text',      'TextDisabled', Color3.fromRGB(110, 110, 115))

    panel:Separator('Controls')

    panel:AddSlider('imguiToggleRounding', {
        Text = 'Toggle rounding', Min = 0, Max = 8, Default = 2, HideMax = true,
        Callback = function(v) library.Look.ToggleRounding = v end,
    })
    panel:AddToggle('imguiToggleCheck', {
        Text = 'Toggle checkmark', Default = true,
        Callback = function(v) library.Look.ToggleCheck = v end,
    })
    panel:AddToggle('imguiWatermarkBorder', {
        Text = 'Watermark border', Default = true,
        Callback = function(v) library.Look.WatermarkBorder = v end,
    })

    menuKeybind = panel:AddKeyPicker('imguiMenuKeypicker', {
        Text = 'Menu toggle key',
        Default = 'RightShift',
        Mode = 'Always',
        NoUI = false
    })
    library:Clean(services.UserInputService.InputBegan:Connect(function(input, processed)
        if processed or library.Destroyed then
            return
        end

        if input.KeyCode.Name == menuKeybind.Value then
            library:Toggle()
        end
    end))
    
    panel:Separator('Watermark')

    local stats = services.Stats
    local fps, frames, last = 60, 0, os.clock()

    local function getPing()
        local succ, ping = pcall(function()
            return stats.Network.ServerStatsItem['Data Ping']:GetValue()
        end)
        return succ and math.floor(ping) or 0
    end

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

    local function buildText()
        local parts = {}

        local title = watermarkTitle.Value
        if title ~= '' then
            table.insert(parts, title)
        end

        for _, field in ipairs(watermarkFields:GetActiveValues()) do
            if field == 'Name' then
                table.insert(parts, Players.LocalPlayer.Name)
            elseif field == 'FPS' then
                table.insert(parts, string.format('%d fps', fps))
            elseif field == 'Ping' then
                table.insert(parts, string.format('%d ms', getPing()))
            elseif field == 'Elapsed Time' then
                table.insert(parts, formatTime(workspace.DistributedGameTime, false))
            elseif field == 'Time' then
                table.insert(parts, os.date('%H:%M:%S'))
            end
        end

        local separator = watermarkMultiline.Value and '\n' or ' | '
        return table.concat(parts, separator)
    end

    watermark = panel:AddToggle('imguiWatermarkVisible', {
        Text = 'Show watermark',
        Default = library.WatermarkVisible ~= false,
        Callback = function(value)
            library:SetWatermarkVisibility(value)

            watermark:Clean(services.RunService.RenderStepped:Connect(function()
                frames += 1
                local now = os.clock()
                if now - last >= 0.5 then
                    fps = math.floor(frames / (now - last) + 0.5)
                    frames, last = 0, now
                end
            end))

            watermark:Clean(task.spawn(function()
                while not library.Destroyed do
                    library:SetWatermark(buildText())
                    task.wait(0.25)
                end
            end))
        end,
    })
    watermarkDraggable = panel:AddToggle('imguiWatermarkDraggable', {
        Text = 'Draggable',
        Default = library.WatermarkDraggable ~= false,
        Callback = function(value) library:SetWatermarkDraggable(value) end
    })
    watermarkRounding = panel:AddSlider('imguiWatermarkRounding', {
        Text = 'Rounding',
        Min = 0, Max = 20, Default = library.WatermarkRounding or 2,
        Callback = function(value) library:SetWatermarkRounding(value) end,
    })
    watermarkTitle = panel:AddInput('imguiWatermarkTitle', {
        Text = 'Text',
        Default = library.WatermarkText or '',
        Callback = function(text) library:SetWatermark(text) end
    })
    watermarkFields = panel:AddDropdown('imguiWatermarkFields', {
        Text = 'Fields',
        Values = { 'Name', 'FPS', 'Ping', 'Elapsed Time', 'Time' },
        Default = { 'Name', 'FPS', 'Ping', 'Elapsed Time' },
        Multi = true,
        AllowNull = true
    })
    watermarkMultiline = panel:AddToggle('imguiWatermarkMultiline', {
        Text = 'Multiple lines',
        Default = false,
        Tooltip = 'Joins fields with \\n instead of " | "'
    })
    watermarkResetPosition = panel:AddButton('Reset watermark position', function()
        library:SetWatermarkPosition(Vector2.new(10, 10))
    end)
    sortGui = panel:AddButton('Sort gui', function()
        library:SortGui()
    end)

    task.delay(1.25, function() -- delayed cause it doesn't work when you do it immediately
        watermark:SetValue(true)
        library:SetWatermarkVisibility(watermark.Value)
        library:SetWatermarkDraggable(watermarkDraggable.Value)
        library:SetWatermarkRounding(watermarkRounding.Value)
        library:SetWatermark(buildText())
    end)

    return panel
end

---------------------------------
-- player list

local defaultPriorities = {
    { Name = 'Ignore',   Color = Color3.fromRGB(130, 130, 135) },
    { Name = 'Normal',   Color = Color3.fromRGB(215, 215, 220) },
    { Name = 'Priority', Color = Color3.fromRGB(255, 80, 80) },
}

local friendColor = Color3.fromRGB(90, 220, 120)
local deadColor = Color3.fromRGB(255, 70, 70)

local function availHeight(ImGui)
    local avail = ImGui.GetContentRegionAvail()
    return typeof(avail) == 'Vector2' and avail.Y or 300
end

function ImGuiUI:CreatePlayerList(properties)
    properties = properties or {}
    local library = self
    local localPlayer = Players.LocalPlayer
    local panel = presetPanel(self, properties, 'player list', Vector2.new(580, 440))

    local priorities = properties.Priorities or defaultPriorities
    local rankOf, colorOf = {}, {}
    for index, entry in ipairs(priorities) do
        rankOf[entry.Name] = index
        colorOf[entry.Name] = entry.Color
    end
    local defaultPriority = properties.DefaultPriority
        or (properties.Priorities == nil and 'Normal' or priorities[1].Name)

    local refreshRate = properties.RefreshRate or 0.1
    local showAvatars = properties.Avatars ~= false
    local avatarSize = properties.AvatarSize or 32

    local query, selected = '', nil
    local entries, total, lastRefresh = {}, 0, 0
    local priorityOf, listeners = {}, {}
    local friendCache, friendPending = {}, {}
    local searchKeys, fitCache, fitCount = {}, {}, 0
    local imageBroken, lastError = false, nil

    local function userIdOf(player)
        return typeof(player) == 'Instance' and player.UserId or player
    end

    function panel:GetPriority(player)
        return priorityOf[userIdOf(player)] or defaultPriority
    end

    function panel:SetPriority(player, name)
        if not rankOf[name] then
            return false
        end
        local id = userIdOf(player)
        priorityOf[id] = name ~= defaultPriority and name or nil
        lastRefresh = 0

        local instance = typeof(player) == 'Instance' and player or Players:GetPlayerByUserId(id)
        for _, fn in ipairs(listeners) do
            safeCallback(fn, instance, name)
        end
        return true
    end

    function panel:OnPriorityChanged(fn)
        table.insert(listeners, fn)
    end

    function panel:GetSelected()
        return selected and Players:GetPlayerByUserId(selected) or nil
    end

    ---------------- friends (isfriendswith yields, so results are cached for 60s)

    local function friendState(player)
        if player == localPlayer then
            return 'self'
        end

        local id = player.UserId
        local entry = friendCache[id]
        if (not entry or os.clock() - entry.time > 60) and not friendPending[id] then
            friendPending[id] = true
            task.spawn(function()
                local ok, result = pcall(localPlayer.IsFriendsWith, localPlayer, id)
                friendCache[id] = {
                    value = ok and result == true or (not ok and entry and entry.value) or false,
                    time = os.clock(),
                }
                friendPending[id] = nil
            end)
        end

        if not entry then
            return 'pending'
        end
        return entry.value and 'friend' or 'none'
    end

    function panel:IsFriend(player)
        return friendState(player) == 'friend'
    end

    library:Clean(Players.PlayerRemoving:Connect(function(player)
        local id = player.UserId
        friendCache[id], friendPending[id] = nil, nil
        searchKeys[id], priorityOf[id] = nil, nil
        if selected == id then
            selected = nil
        end
        lastRefresh = 0
    end))

    ---------------- cached data (rebuilt every refreshrate or on change)

    local function searchKeyOf(player)
        local key = searchKeys[player.UserId]
        if not key then
            key = string.lower(player.Name .. ' ' .. player.DisplayName)
            searchKeys[player.UserId] = key
        end
        return key
    end

    local function refresh()
        local q = string.lower(query)
        local localCharacter = localPlayer.Character
        local localRoot = localCharacter
            and (localCharacter:FindFirstChild('HumanoidRootPart') or localCharacter.PrimaryPart)

        local list, count = {}, 0
        for _, player in ipairs(Players:GetPlayers()) do
            if properties.IncludeLocalPlayer or player ~= localPlayer then
                count += 1
                local priority = panel:GetPriority(player)

                local matches = q == ''
                if not matches then
                    local haystack = searchKeyOf(player) .. ' ' .. string.lower(priority)
                    if friendState(player) == 'friend' then
                        haystack ..= ' friend'
                    end
                    matches = string.find(haystack, q, 1, true) ~= nil
                end

                if matches then
                    local character = player.Character
                    local humanoid = character and character:FindFirstChildOfClass('Humanoid')
                    local root = character and (character:FindFirstChild('HumanoidRootPart') or character.PrimaryPart)

                    list[#list + 1] = {
                        Player = player,
                        Rank = rankOf[priority] or 0,
                        Hp = humanoid and humanoid.Health,
                        MaxHp = humanoid and humanoid.MaxHealth,
                        Dist = root and localRoot and (root.Position - localRoot.Position).Magnitude or nil,
                    }
                end
            end
        end

        table.sort(list, function(a, b)
            if a.Rank ~= b.Rank then
                return a.Rank > b.Rank
            end
            if properties.SortByDistance then
                local da, db = a.Dist or math.huge, b.Dist or math.huge
                if da ~= db then
                    return da < db
                end
            end
            return string.lower(a.Player.Name) < string.lower(b.Player.Name)
        end)

        entries, total, lastRefresh = list, count, os.clock()
    end

    local function fitText(ImGui, text, maxWidth)
        if maxWidth <= 0 then
            return ''
        end

        local cacheKey = text .. '\0' .. math.floor(maxWidth)
        local cached = fitCache[cacheKey]
        if cached then
            return cached
        end

        local result = text
        if textWidth(ImGui, result) > maxWidth then
            while #result > 1 and textWidth(ImGui, result .. '..') > maxWidth do
                result = string.sub(result, 1, (utf8.offset(result, -1) or #result) - 1)
            end
            result ..= '..'
        end

        if fitCount > 500 then
            table.clear(fitCache)
            fitCount = 0
        end
        fitCache[cacheKey] = result
        fitCount += 1
        return result
    end

    ---------------- avatar
    -- avatar cache: userId -> { state = 'pending' | 'ready' | 'failed', content = string }
    local avatarCache = {}

    local function placeholderAvatar(ImGui, player, size)
        local base = ImGui.GetCursorPos()
        local pos = ImGui.GetCursorScreenPos()
        local color = Color3.fromHSV((player.UserId % 360) / 360, 0.45, 0.55)

        ImGui.GetWindowDrawList():AddRectFilled(
            pos,
            pos + Vector2.new(size, size),
            rgba(ImGui, color.R, color.G, color.B, 1),
            size / 2
        )

        local name = player.DisplayName ~= '' and player.DisplayName or player.Name
        local letter = string.upper(string.sub(name, 1, (utf8.offset(name, 2) or (#name + 1)) - 1))
        ImGui.SetCursorPos(base + Vector2.new((size - textWidth(ImGui, letter)) / 2, (size - 14) / 2))
        ImGui.Text(letter)
    end

    local function loadAvatar(player)
        local id = player.UserId
        if avatarCache[id] then
            return avatarCache[id]
        end

        local entry = { state = 'pending' }
        avatarCache[id] = entry

        task.spawn(function()
            local ok, content, ready = pcall(
                Players.GetUserThumbnailAsync,
                Players,
                id,
                Enum.ThumbnailType.HeadShot,
                Enum.ThumbnailSize.Size48x48
            )
            print('[avatar]', player.Name, 'ok =', ok, 'content =', content, 'ready =', ready)
            if ok and type(content) == 'string' and content ~= '' then
                entry.content = content
                entry.state = 'ready'
            else
                entry.state = 'failed'
            end
        end)

        return entry
    end

    local function drawAvatar(ImGui, player, size)
        if properties.DrawAvatar then
            safeCallback(properties.DrawAvatar, ImGui, player, size)
            return
        end

        if showAvatars and not imageBroken and ImGui.Image then
            local entry = loadAvatar(player)
            if entry.state == 'ready' then
                local ok, err = pcall(ImGui.Image, entry.content, Vector2.new(size, size))
                print('[avatar] Image call:', ok, err)
                if ok then
                    return
                end
                imageBroken = true
                warn('[ImGuiUI] ImGui.Image failed, using placeholder avatars: ' .. tostring(err))
            end
        end

        placeholderAvatar(ImGui, player, size)
    end

    ---------------- rendering

    local function put(ImGui, x, y, text, color, dim)
        ImGui.SetCursorPos(Vector2.new(x, y))
        if color then
            ImGui.TextColored(color, text)
        elseif dim then
            ImGui.TextDisabled(text)
        else
            ImGui.Text(text)
        end
    end

    local function drawRow(ImGui, entry, layout)
        local player = entry.Player
        local start = ImGui.GetCursorPos()

        if ImGui.Selectable('##row', selected == player.UserId, 0, Vector2.new(0, layout.rowHeight)) then
            selected = player.UserId
        end

        local clickOk, rightClicked = pcall(ImGui.IsItemClicked, 1)
        if clickOk and rightClicked then
            selected = player.UserId
            ImGui.OpenPopup('##ctx')
        end

        local after = ImGui.GetCursorPos()
        local midY = start.Y + layout.rowHeight / 2
        local colY = midY - layout.textHeight / 2
        local cols = layout.cols

        ImGui.SetCursorPos(Vector2.new(start.X + layout.pad, start.Y + (layout.rowHeight - layout.avatar) / 2))
        drawAvatar(ImGui, player, layout.avatar)

        local nameX = start.X + layout.pad + layout.avatar + 8
        local maxWidth = cols.priority - nameX - 8
        if player.DisplayName ~= player.Name then
            put(ImGui, nameX, midY - layout.textHeight - 1, fitText(ImGui, player.DisplayName, maxWidth))
            put(ImGui, nameX, midY + 1, fitText(ImGui, '@' .. player.Name, maxWidth), nil, true)
        else
            put(ImGui, nameX, colY, fitText(ImGui, player.Name, maxWidth))
        end

        local priority = panel:GetPriority(player)
        put(ImGui, cols.priority, colY, priority, colorOf[priority] or Color3.new(1, 1, 1))

        local state = friendState(player)
        if state == 'self' then
            put(ImGui, cols.friend, colY, 'You', library.Accent)
        elseif state == 'friend' then
            put(ImGui, cols.friend, colY, 'Friend', friendColor)
        elseif state == 'pending' then
            put(ImGui, cols.friend, colY, '...', nil, true)
        else
            put(ImGui, cols.friend, colY, '-', nil, true)
        end

        if entry.Hp == nil then
            put(ImGui, cols.hp, colY, '-', nil, true)
        elseif entry.Hp <= 0 then
            put(ImGui, cols.hp, colY, 'Dead', deadColor)
        else
            local ratio = math.clamp(entry.Hp / math.max(entry.MaxHp, 1), 0, 1)
            put(
                ImGui, cols.hp, colY,
                string.format('%d/%d', math.ceil(entry.Hp), math.ceil(entry.MaxHp)),
                Color3.fromHSV(ratio * 0.33, 0.75, 1)
            )
        end

        if entry.Dist then
            put(ImGui, cols.dist, colY, string.format('%d studs', math.floor(entry.Dist + 0.5)))
        else
            put(ImGui, cols.dist, colY, '-', nil, true)
        end

        ImGui.SetCursorPos(after)

        if ImGui.BeginPopup('##ctx') then
            ImGui.TextDisabled(player.DisplayName)
            ImGui.Separator()
            for _, option in ipairs(priorities) do
                if ImGui.Selectable(option.Name .. '##prio_' .. option.Name, panel:GetPriority(player) == option.Name) then
                    panel:SetPriority(player, option.Name)
                end
            end

            ImGui.Separator()
            if ImGui.Selectable('Teleport##tpTo', true) and Players.LocalPlayer.Character and player.Character then
                Players.LocalPlayer.Character:PivotTo(player.Character:GetPivot())
            end

            if setclipboard and typeof(setclipboard) == 'function' then
                ImGui.Separator()
                if ImGui.Selectable('Copy name##copyName', false) then
                    setclipboard(player.Name)
                end
                if ImGui.Selectable('Copy userid##copyId', false) then
                    setclipboard(tostring(player.UserId))
                end
            end
            ImGui.EndPopup()
        end
    end

    panel.OnRender = function(ImGui)
        ImGui.SetNextItemWidth(availWidth(ImGui))
        local _, value
        if ImGui.InputTextWithHint then
            _, value = ImGui.InputTextWithHint('##plSearch', 'Search name, "friend", priority...', query, 64)
        else
            _, value = ImGui.InputText('##plSearch', query, 64)
        end
        if type(value) == 'string' and value ~= query then
            query = value
            lastRefresh = 0
        end

        if os.clock() - lastRefresh >= refreshRate then
            refresh()
        end

        local footerHeight = frameHeight(ImGui) * 2 + 18
        local listHeight = math.max(availHeight(ImGui) - footerHeight, 80)
        local borders = ImGui.ChildFlags and ImGui.ChildFlags.Borders or 1

        ImGui.BeginChild('##plList', Vector2.new(0, listHeight), borders)

        local textHeight = ImGui.GetTextLineHeight and ImGui.GetTextLineHeight() or 14
        local origin = ImGui.GetCursorPos()
        local right = origin.X + availWidth(ImGui) - 4

        local layout = {
            rowHeight = avatarSize + 8,
            pad = 6,
            avatar = avatarSize,
            textHeight = textHeight,
            cols = {},
        }
        local cols = layout.cols
        cols.dist = right - 80
        cols.hp = cols.dist - 90
        cols.friend = cols.hp - 70
        cols.priority = cols.friend - 90

        put(ImGui, origin.X + layout.pad + avatarSize + 8, origin.Y, 'Player', nil, true)
        put(ImGui, cols.priority, origin.Y, 'Priority', nil, true)
        put(ImGui, cols.friend, origin.Y, 'Friend', nil, true)
        put(ImGui, cols.hp, origin.Y, 'HP', nil, true)
        put(ImGui, cols.dist, origin.Y, 'Distance', nil, true)
        ImGui.SetCursorPos(Vector2.new(origin.X, origin.Y + textHeight + 4))
        ImGui.Separator()

        for _, entry in ipairs(entries) do
            ImGui.PushID(entry.Player.UserId)
            local ok, err = pcall(drawRow, ImGui, entry, layout)
            ImGui.PopID()
            if not ok and err ~= lastError then
                lastError = err
                warn('[ImGuiUI] Player list row error: ' .. tostring(err))
            end
        end

        if #entries == 0 then
            ImGui.TextDisabled(total == 0 and 'No other players in the server.' or 'No players match your search.')
        end

        ImGui.EndChild()

        ImGui.TextDisabled(string.format('%d / %d players', #entries, total))

        local current = panel:GetSelected()
        if current then
            ImGui.AlignTextToFramePadding()
            ImGui.Text(current.DisplayName .. ':')
            for index, option in ipairs(priorities) do
                ImGui.SameLine()
                local active = panel:GetPriority(current) == option.Name
                local pushed = active and pushColor(ImGui, 'Button', colorToArray(library.Accent)) or 0
                if ImGui.Button(option.Name .. '##setPrio' .. index) then
                    panel:SetPriority(current, option.Name)
                end
                if pushed > 0 then
                    ImGui.PopStyleColor(pushed)
                end
            end
        else
            ImGui.TextDisabled('Click a player to select, right click for options.')
        end
    end

    return panel
end

---------------------------------
-- default panel setup

function ImGuiUI:CreateDefaultPanels(options)
    options = options or {}

    local origin = options.Origin or Vector2.new(10, 44)
    local gap = options.Gap or 8
    local screen = screenSize(self.ImGui)

    local dockProperties = shallowCopy(type(options.Dock) == 'table' and options.Dock or {})
    local dockSize = dockProperties.Size or Vector2.new(330, 76)

    local cursorX, cursorY, rowHeight = origin.X, origin.Y, 0
    if options.Dock ~= false then
        cursorY += dockSize.Y + gap
    end

    local panels, order = {}, {}

    local function build(name, title, method, properties, defaultSize)
        properties = shallowCopy(properties)
        properties.Size = properties.Size or defaultSize

        -- a preset with its own position is left where it was put
        if properties.Position == nil then
            local size = properties.Size
            if cursorX > origin.X and cursorX + size.X > screen.X - origin.X then
                cursorX = origin.X
                cursorY += rowHeight + gap
                rowHeight = 0
            end
            properties.Position = Vector2.new(cursorX, cursorY)
            cursorX += size.X + gap
            rowHeight = math.max(rowHeight, size.Y)
        end

        local ok, result = pcall(method, self, properties)
        if ok then
            panels[name] = result
            table.insert(order, name)
        else
            warn('[ImGuiUI] Failed to create ' .. title .. ' panel: ' .. tostring(result))
        end
    end

    build('configs', 'Configs', self.CreateConfigPanel, options.Configs, Vector2.new(270, 310))
    build('appearance', 'Appearance', self.CreateAppearancePanel, options.Appearance, Vector2.new(300, 520))
    build('players', 'Player List', self.CreatePlayerList, options.Players, Vector2.new(560, 320))

    self.Panels = panels

    if options.Dock ~= false and #order > 0 then
        dockProperties.Title = dockProperties.Title or 'panels'
        dockProperties.Size = dockSize
        dockProperties.Position = dockProperties.Position or origin
        dockProperties.Open = true

        local dock = self:CreatePanel(dockProperties)

        local row
        for _, name in ipairs(order) do
            local panel = panels[name]
            local props = { Text = panel.Title, Func = function() panel:ToggleOpen() end }
            if not row then
                row = dock:AddButton(props)
            else
                row:AddButton(props)
            end
        end

        panels.dock = dock
    end

    return panels
end

function ImGuiUI:SortGui(mainWindow, options)
    if mainWindow == nil then
        for _, window in ipairs(self.Windows) do
            if not window.Tabless then
                mainWindow = window
                break
            end
        end
    end
    assert(mainWindow, 'SortGui: no main window found, call it as library:SortGui(Window)')

    options = options or {}

    local gap = options.Gap or 8
    local screen = screenSize(self.ImGui)
    local panels = self.Panels or {}

    -- reset sizes first so the layout below uses them
    for name, size in pairs(options.Sizes or {}) do
        if panels[name] then
            panels[name]:SetSize(size)
        end
    end

    local mainSize = mainWindow.Size
    local mainPosition = Vector2.new(
        math.floor((screen.X - mainSize.X) / 2),
        math.floor((screen.Y - mainSize.Y) / 2)
    )
    mainWindow:SetPosition(mainPosition)

    -- clamped so nothing ends up off-screen on small resolutions
    local function place(panel, position)
        if not panel then
            return
        end
        panel:SetPosition(Vector2.new(
            math.clamp(position.X, 0, math.max(screen.X - 80, 0)),
            math.clamp(position.Y, 0, math.max(screen.Y - 40, 0))
        ))
    end

    local dock, players = panels.dock, panels.players
    local appearance, configs = panels.appearance, panels.configs

    if dock then
        place(dock, Vector2.new(mainPosition.X, mainPosition.Y - dock.Size.Y - gap))
    end
    if players then
        place(players, Vector2.new(mainPosition.X - players.Size.X - gap, mainPosition.Y))
    end

    local rightX = mainPosition.X + mainSize.X + gap
    if appearance then
        place(appearance, Vector2.new(rightX, mainPosition.Y))
    end
    if configs then
        local beside = appearance and (appearance.Size.X + gap) or 0
        place(configs, Vector2.new(rightX + beside, mainPosition.Y))
    end
end

ImGuiUI.Version = VERSION
ImGuiUI.Window = Window
ImGuiUI.Tab = Tab
ImGuiUI.Section = Section

return ImGuiUI