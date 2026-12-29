-- // Samet's cloneref service cacher | https://github.com/sametexe001
local Cache = {}
local Services = getgenv()['Services']

if not Services then
    Services = setmetatable({}, {
        ['__index'] = function(_, Name)
            if not Cache[Name] then
                Cache[Name] = cloneref(game:GetService(Name))
            end
            return Cache[Name]
        end,
    })
    getgenv()['Services'] = Services
end

-- // Services
local Players = Services['Players']
local CoreGui = Services['CoreGui']
local Workspace = Services['Workspace']
local RunService = Services['RunService']
local HttpService = Services['HttpService']
local UserInputService = Services['UserInputService']

-- // Variables
local GuiParent = CoreGui
if gethui then
    local Ok, Result = pcall(gethui)
    if Ok and Result then
        GuiParent = cloneref(Result)
    end
end

local LocalPlayer = Players['LocalPlayer']
local Camera = Workspace['CurrentCamera']

local Rgb = Color3['fromRGB']
local Dim2 = UDim2['new']
local FromOffset = UDim2['fromOffset']
local Vec2 = Vector2['new']
local Vec3 = Vector3['new']
local BarTime = 0.2

local Clock = os['clock']
local Floor = math['floor']
local Ceil = math['ceil']
local Max = math['max']
local Min = math['min']
local Abs = math['abs']
local Clamp = math['clamp']
local Tan = math['tan']
local Rad = math['rad']
local Huge = math['huge']

local White = Rgb(255, 255, 255)
local Black = Rgb(0, 0, 0)
local Miter = Enum['LineJoinMode']['Miter']
local BorderMode = Enum['ApplyStrokeMode']['Border']
local InnerStroke = Enum['BorderStrokePosition']['Inner']

local StateType = Enum['HumanoidStateType']
local Ragdolled = {
    [StateType['Ragdoll']] = true,
    [StateType['Physics']] = true,
    [StateType['GettingUp']] = true,
    [StateType['FallingDown']] = true,
}

-- // Library
local ESP = {
    ['Objects'] = {},
    ['Connections'] = {},
    ['Values'] = {},
    ['Saved'] = {},
    ['Font'] = Font['new']('rbxasset://fonts/families/fs Tahoma Bold 8px.json'),

    ['Flags'] = {
        ['Enabled'] = false,
        ['TeamCheck'] = false,
        ['MaxDistance'] = 0,
        ['Names'] = false,
        ['NameType'] = 'Both',
        ['NameColor'] = White,
        ['Boxes'] = false,
        ['BoxType'] = '2D',
        ['BoxDynamic'] = false,
        ['BoxColor'] = White,
        ['BoxOutlineColor'] = Black,
        ['Fill'] = false,
        ['FillColor'] = White,
        ['FillType'] = 'Full',
        ['FillHalf'] = 'Top',
        ['FillStatic'] = false,
        ['FillRotation'] = false,
        ['FillTransparency'] = 0.5,
        ['FillSpin'] = false,
        ['FillSpinSpeed'] = 60,
        ['Head'] = false,
        ['HeadColor'] = White,
        ['HeadFill'] = false,
        ['HeadFillColor'] = Rgb(255, 0, 75),
        ['HeadFillType'] = 'Full',
        ['HeadFillStatic'] = false,
        ['HeadFillTransparency'] = 0.5,
        ['HeadSpin'] = false,
        ['HeadSpinSpeed'] = 60,
        ['HeadOutline'] = true,
        ['HeadOutlineColor'] = Black,
        ['Healthbar'] = false,
        ['HealthText'] = false,
        ['HealthTextDynamic'] = false,
        ['HealthTextColor'] = Rgb(0, 255, 80),
        ['HealthHigh'] = Rgb(0, 255, 80),
        ['HealthMid'] = Rgb(255, 230, 0),
        ['HealthLow'] = Rgb(255, 40, 40),
        ['Armorbar'] = false,
        ['ArmorText'] = false,
        ['ArmorColor'] = Rgb(0, 85, 255),
        ['Distance'] = false,
        ['DistanceColor'] = White,
        ['Weapon'] = false,
        ['WeaponColor'] = White,
        ['EspFlags'] = false,
        ['FlagColor'] = White,
        ['Skeletons'] = false,
        ['SkeletonColor'] = White,
        ['SkeletonOutline'] = true,
        ['SkeletonOutlineColor'] = Black,
        ['Highlights'] = false,
        ['HighlightFill'] = White,
        ['HighlightFillTransparency'] = 0.5,
        ['HighlightOutline'] = true,
        ['HighlightOutlineColor'] = White,
        ['HighlightOutlineTransparency'] = 0,
        ['HighlightDepth'] = 'AlwaysOnTop',
        ['Tracers'] = false,
        ['TracerColor'] = White,
        ['TracerOrigin'] = 'Bottom',
        ['TracerThickness'] = 1,
        ['TracerOutline'] = true,
        ['TracerOutlineColor'] = Black,
        ['Look'] = false,
        ['LookColor'] = White,
        ['LookOutline'] = true,
        ['LookOutlineColor'] = Black,
        ['LookLength'] = 3,
        ['LookThickness'] = 1,
    },
}

-- // Lookups
local FillTrans = {
    ['Full'] = NumberSequence['new']({
        NumberSequenceKeypoint['new'](0, 0),
        NumberSequenceKeypoint['new'](0.445355, 0.725),
        NumberSequenceKeypoint['new'](1, 1),
    }),
    ['Half'] = NumberSequence['new']({
        NumberSequenceKeypoint['new'](0, 0),
        NumberSequenceKeypoint['new'](0.5, 1),
        NumberSequenceKeypoint['new'](1, 1),
    }),
}

local FillRot = { ['Top'] = 90, ['Bottom'] = -90 }
local FlagOrder = { 'Ragdoll', 'Falling', 'Jumping', 'Climbing', 'Swimming', 'Seated', 'Flying', 'Running' }
local FlagHold = 0.1
local DepthMode = {
    ['AlwaysOnTop'] = Enum['HighlightDepthMode']['AlwaysOnTop'],
    ['Occluded'] = Enum['HighlightDepthMode']['Occluded'],
}

local BodyPart = {}
for _, Name in
    {
        'Head',
        'Torso',
        'UpperTorso',
        'LowerTorso',
        'LeftArm',
        'RightArm',
        'Left Arm',
        'Right Arm',
        'LeftLeg',
        'RightLeg',
        'Left Leg',
        'Right Leg',
        'LeftUpperArm',
        'RightUpperArm',
        'LeftLowerArm',
        'RightLowerArm',
        'LeftHand',
        'RightHand',
        'LeftUpperLeg',
        'RightUpperLeg',
        'LeftLowerLeg',
        'RightLowerLeg',
        'LeftFoot',
        'RightFoot',
    }
do
    BodyPart[Name] = true
end

local BoxVerts = {
    Vec3(-1, -1, -1),
    Vec3(-1, 1, -1),
    Vec3(-1, 1, 1),
    Vec3(-1, -1, 1),
    Vec3(1, -1, -1),
    Vec3(1, 1, -1),
    Vec3(1, 1, 1),
    Vec3(1, -1, 1),
}

-- // Finobe's skeleton system | https://github.com/i77lhm
local Centre = Vec3(0, 0, 0)
local Shoulder = Vec3(0.5, 1, 0.5)
local Toe = Vec3(0, -0.25, -0.45)

local Rigs = {
    ['R15'] = {
        ['Nodes'] = {
            { 'Head', Centre },
            { 'Head', 'Neck' },
            { 'UpperTorso', 'Waist' },
            { 'LowerTorso', Centre },
            { 'LeftUpperArm', 'LeftShoulder', Shoulder },
            { 'LeftLowerArm', 'LeftElbow' },
            { 'LeftHand', Centre },
            { 'RightUpperArm', 'RightShoulder', Shoulder },
            { 'RightLowerArm', 'RightElbow' },
            { 'RightHand', Centre },
            { 'LeftUpperLeg', 'LeftHip' },
            { 'LeftLowerLeg', 'LeftKnee' },
            { 'LeftFoot', 'LeftAnkle' },
            { 'LeftFoot', Toe },
            { 'RightUpperLeg', 'RightHip' },
            { 'RightLowerLeg', 'RightKnee' },
            { 'RightFoot', 'RightAnkle' },
            { 'RightFoot', Toe },
        },
        ['Bones'] = {
            { 1, 2 },
            { 2, 3 },
            { 3, 4 },
            { 2, 5 },
            { 5, 6 },
            { 6, 7 },
            { 2, 8 },
            { 8, 9 },
            { 9, 10 },
            { 4, 11 },
            { 11, 12 },
            { 12, 13 },
            { 13, 14 },
            { 4, 15 },
            { 15, 16 },
            { 16, 17 },
            { 17, 18 },
        },
    },
    ['R6'] = {
        ['Nodes'] = {
            { 'Head', Centre },
            { 'Torso', Vec3(0, 0.4, 0) },
            { 'Torso', Vec3(0, -0.35, 0) },
            { 'Left Arm', Vec3(0.25, 0.25, 0) },
            { 'Left Arm', Vec3(0, -0.45, 0) },
            { 'Right Arm', Vec3(-0.25, 0.25, 0) },
            { 'Right Arm', Vec3(0, -0.45, 0) },
            { 'Left Leg', Vec3(0, 0.5, 0) },
            { 'Left Leg', Vec3(0, -0.5, 0) },
            { 'Right Leg', Vec3(0, 0.5, 0) },
            { 'Right Leg', Vec3(0, -0.5, 0) },
        },
        ['Bones'] = {
            { 1, 2 },
            { 2, 3 },
            { 2, 4 },
            { 4, 5 },
            { 2, 6 },
            { 6, 7 },
            { 3, 8 },
            { 8, 9 },
            { 3, 10 },
            { 10, 11 },
        },
    },
}

local BoneMax = Max(#Rigs['R15']['Bones'], #Rigs['R6']['Bones'])

local function IsJoint(Object)
    return Object:IsA('JointInstance') or Object:IsA('AnimationConstraint')
end

local function NodeOffset(Part, Node)
    local Anchor, Scale = Node[2], Node[3]
    if type(Anchor) ~= 'string' then
        return Part['Size'] * Anchor
    end

    local Joint = Part:FindFirstChild(Anchor)
    local Attachment = Part:FindFirstChild(Anchor .. 'RigAttachment')
    local Offset
    if Joint and IsJoint(Joint) then
        Offset = Joint['C1']['Position']
    elseif Attachment then
        Offset = Attachment['Position']
    end

    return Offset and Scale and Offset * Scale or Offset
end

-- // Box fitting
local function RestPose(Root, Parts)
    local Rest, Links = { [Root] = CFrame['identity'] }, {}
    for I = 1, #Parts + 1 do
        for _, Joint in (Parts[I] or Root):GetChildren() do
            if IsJoint(Joint) and Joint['Part0'] and Joint['Part1'] then
                Links[#Links + 1] = Joint
            end
        end
    end

    local Linked = true
    while Linked do
        Linked = false
        for _, Joint in Links do
            local PartA, PartB = Joint['Part0'], Joint['Part1']
            if Rest[PartA] and not Rest[PartB] then
                Rest[PartB] = Rest[PartA] * Joint['C0'] * Joint['C1']:Inverse()
                Linked = true
            elseif Rest[PartB] and not Rest[PartA] then
                Rest[PartA] = Rest[PartB] * Joint['C1'] * Joint['C0']:Inverse()
                Linked = true
            end
        end
    end

    local Inverse = Root['CFrame']:Inverse()
    for _, Part in Parts do
        Rest[Part] = Rest[Part] or Inverse * Part['CFrame']
    end
    return Rest
end

local function Extent(Relative, Size)
    local Px, Py, Pz, R00, R01, R02, R10, R11, R12, R20, R21, R22 = Relative:GetComponents()
    local Hx, Hy, Hz = Size['X'] * 0.5, Size['Y'] * 0.5, Size['Z'] * 0.5

    return Px,
        Py,
        Pz,
        Abs(R00) * Hx + Abs(R01) * Hy + Abs(R02) * Hz,
        Abs(R10) * Hx + Abs(R11) * Hy + Abs(R12) * Hz,
        Abs(R20) * Hx + Abs(R21) * Hy + Abs(R22) * Hz
end

local function Fit(Parts, Rest, Inverse)
    local X0, Y0, Z0, X1, Y1, Z1 = Huge, Huge, Huge, -Huge, -Huge, -Huge

    for I = 1, #Parts do
        local Part = Parts[I]
        local Px, Py, Pz, Ex, Ey, Ez = Extent(Rest and Rest[Part] or Inverse * Part['CFrame'], Part['Size'])

        X0, X1 = Min(X0, Px - Ex), Max(X1, Px + Ex)
        Y0, Y1 = Min(Y0, Py - Ey), Max(Y1, Py + Ey)
        Z0, Z1 = Min(Z0, Pz - Ez), Max(Z1, Pz + Ez)
    end

    return Vec3(X0, Y0, Z0), Vec3(X1, Y1, Z1)
end

local function Shape(Parts, Rest)
    local Lower, Upper = Fit(Parts, Rest)
    local Top, Bottom = Upper['Y'], Lower['Y']
    local Band = (Top - Bottom) * 0.15
    local Wide, TopRing, BottomRing = 0, 0, 0

    for _, Part in Parts do
        local Px, Py, Pz, Ex, Ey, Ez = Extent(Rest[Part], Part['Size'])
        local Radius = math['sqrt']((Abs(Px) + Ex) ^ 2 + (Abs(Pz) + Ez) ^ 2)
        Wide = Max(Wide, Radius)
        if Py + Ey > Top - Band then
            TopRing = Max(TopRing, Radius)
        end
        if Py - Ey < Bottom + Band then
            BottomRing = Max(BottomRing, Radius)
        end
    end

    return {
        Vec3(-Wide, Top, -TopRing),
        Vec3(Wide, Top, -TopRing),
        Vec3(-Wide, Top, TopRing),
        Vec3(Wide, Top, TopRing),
        Vec3(-Wide, Bottom, -BottomRing),
        Vec3(Wide, Bottom, -BottomRing),
        Vec3(-Wide, Bottom, BottomRing),
        Vec3(Wide, Bottom, BottomRing),
    }
end

-- // Font
local function SnapAdvances(Data)
    local function ReadU16(At)
        local High, Low = string['byte'](Data, At + 1, At + 2)
        return High * 256 + Low
    end

    if #Data < 12 or string['sub'](Data, 1, 4) ~= '\0\1\0\0' then
        return Data
    end

    local Tables = {}
    for Index = 0, ReadU16(4) - 1 do
        local Entry = 12 + Index * 16
        Tables[string['sub'](Data, Entry + 1, Entry + 4)] = ReadU16(Entry + 8) * 65536 + ReadU16(Entry + 10)
    end

    local Hhea, Hmtx = Tables['hhea'], Tables['hmtx']
    if not Hhea or not Hmtx then
        return Data
    end

    local Pieces, Copied = {}, 0
    for Glyph = 0, ReadU16(Hhea + 34) - 1 do
        local At = Hmtx + Glyph * 4
        local Advance = ReadU16(At)
        local Snapped = Floor(Advance / 64 + 0.5) * 64

        if Snapped ~= Advance then
            table['insert'](Pieces, string['sub'](Data, Copied + 1, At))
            table['insert'](Pieces, string['char'](Floor(Snapped / 256), Snapped % 256))
            Copied = At + 2
        end
    end
    table['insert'](Pieces, string['sub'](Data, Copied + 1))

    return table['concat'](Pieces)
end

local function LoadFont()
    local Shared = getgenv()['CustomFontUrl']
    if Shared then
        return Font['new'](Shared)
    end

    local Folder = 'Esp/Fonts'
    local SourcePath = Folder .. '/fs Tahoma Bold 8px.ttf'
    local TtfPath = Folder .. '/fs Tahoma Bold 8px Snapped.ttf'
    local JsonPath = Folder .. '/fs Tahoma Bold 8px Snapped.json'

    for _, Path in { 'Esp', Folder } do
        if not isfolder(Path) then
            makefolder(Path)
        end
    end

    if not isfile(TtfPath) then
        local Source = isfile(SourcePath) and readfile(SourcePath)
            or game:HttpGet('https://raw.githubusercontent.com/viitals/Fonts/main/fs%20Tahoma%208px%20Regular.ttf')
        writefile(SourcePath, Source)
        writefile(TtfPath, SnapAdvances(Source))
    end

    writefile(
        JsonPath,
        HttpService:JSONEncode({
            ['name'] = 'fs Tahoma Bold 8px',
            ['faces'] = {
                { ['name'] = 'Regular', ['weight'] = 400, ['style'] = 'normal', ['assetId'] = getcustomasset(TtfPath) },
            },
        })
    )

    local Url = getcustomasset(JsonPath)
    getgenv()['CustomFontUrl'] = Url
    return Font['new'](Url)
end

local Ok, TahomaFont = pcall(LoadFont)
if Ok then
    ESP['Font'] = TahomaFont
end

-- // Helpers
local function SampleGrad(Colors, Stops, T)
    T = Clamp(T, 0, 1)
    local Last = #Colors
    if Last == 0 then
        return White
    end
    if Last == 1 then
        return Colors[1]
    end

    for I = 1, Last - 1 do
        local T0 = Stops and Stops[I] or ((I - 1) / (Last - 1))
        local T1 = Stops and Stops[I + 1] or (I / (Last - 1))

        if T >= T0 and T <= T1 then
            local Blend = T1 > T0 and (T - T0) / (T1 - T0) or 0
            return Colors[I]:Lerp(Colors[I + 1], Blend)
        end
    end

    return Colors[Last]
end

local function Create(Class, Props, Defaults)
    local Object = Instance['new'](Class)
    if Defaults then
        for Key, Value in Defaults do
            if Props[Key] == nil then
                Object[Key] = Value
            end
        end
    end
    for Key, Value in Props do
        Object[Key] = Value
    end
    Object['Name'] = '\0'
    return Object
end

local function CloneTree(Original)
    local Copy = Original:Clone()
    local Lookup = { [Original] = Copy }
    local From, To = Original:GetDescendants(), Copy:GetDescendants()

    for I, Object in From do
        Lookup[Object] = To[I]
    end

    return Copy, Lookup
end

local function Set(Object, Key, Value)
    if Object[Key] ~= Value then
        Object[Key] = Value
    end
end

local function Update(Store, Key, Object, Prop, Value)
    if Store[Key] ~= Value then
        Store[Key] = Value
        Object[Prop] = Value
    end
end

local function FitCentered(Label, Width, Store)
    local Odd = (Width - Floor(Label['TextBounds']['X'] + 0.5)) % 2 == 1
    if Store[Label] ~= Odd then
        Store[Label] = Odd
        local Size = Label['Size']
        Label['Size'] = Dim2(Size['X']['Scale'], Odd and -1 or 0, Size['Y']['Scale'], Size['Y']['Offset'])
    end
end

local function FitAnchored(Label, Store)
    local Odd = Floor(Label['TextBounds']['X'] + 0.5) % 2 == 1
    if Store[Label] ~= Odd then
        Store[Label] = Odd
        Label['AnchorPoint'] = Vec2(Odd and 0 or 0.5, 0.5)
        Label['Size'] = Dim2(0, Odd and 1 or 0, 0, 12)
    end
end

local function Unwrap(Value)
    if type(Value) == 'table' then
        if Value['Get'] then
            Value = Value:Get()
        end
        if type(Value) == 'table' then
            Value = Value['Color'] or Value[1]
        end
    end
    return Value
end

local function Paint(Frame, Gradient, On, Config, State)
    if not On then
        Update(State, 'Trans', Frame, 'BackgroundTransparency', 1)
        Update(State, 'GradOn', Gradient, 'Enabled', false)
        return
    end

    local Color = Config['Col']
    Update(State, 'Col', Frame, 'BackgroundColor3', Color)
    Update(State, 'Trans', Frame, 'BackgroundTransparency', Config['Trans'])
    Update(State, 'GradOn', Gradient, 'Enabled', not Config['Static'])

    if Config['Static'] then
        return
    end

    if State['Last'] ~= Color then
        State['Last'] = Color
        Gradient['Color'] = ColorSequence['new'](Color)
    end

    Update(
        State,
        'Sequence',
        Gradient,
        'Transparency',
        Config['Type'] == 'Half' and FillTrans['Half'] or FillTrans['Full']
    )
    Update(State, 'Rot', Gradient, 'Rotation', Config['Rot'])
end

local function Stroke(Parent, Border)
    return Create('UIStroke', {
        ['Parent'] = Parent,
        ['ApplyStrokeMode'] = Border and BorderMode or nil,
        ['Color'] = Black,
        ['Thickness'] = 1,
        ['LineJoinMode'] = Miter,
    })
end

local function BoxStrokes(Frame, InlineColor, OutlineColor)
    local Inline = Create('UIStroke', {
        ['Parent'] = Frame,
        ['ApplyStrokeMode'] = BorderMode,
        ['BorderOffset'] = UDim['new'](0, -1),
        ['BorderStrokePosition'] = InnerStroke,
        ['Color'] = InlineColor,
        ['LineJoinMode'] = Miter,
        ['Thickness'] = 1,
    })

    local Outline = Create('UIStroke', {
        ['Parent'] = Frame,
        ['ApplyStrokeMode'] = BorderMode,
        ['BorderStrokePosition'] = InnerStroke,
        ['Color'] = OutlineColor,
        ['LineJoinMode'] = Miter,
        ['Thickness'] = 3,
        ['ZIndex'] = 0,
    })

    return Inline, Outline
end

-- // Drawing lines
local function GuiLine(Parent, Z)
    local Frame = Create('Frame', {
        ['Parent'] = Parent,
        ['BorderSizePixel'] = 0,
        ['Visible'] = false,
        ['ZIndex'] = 10 + Z,
    })
    local Points = { ['From'] = Vec2(0, 0), ['To'] = Vec2(0, 0), ['Thickness'] = 1 }

    return setmetatable({}, {
        ['__index'] = {
            ['Remove'] = function()
                Frame:Destroy()
            end,
        },
        ['__newindex'] = function(_, Key, Value)
            if Key == 'Color' then
                Frame['BackgroundColor3'] = Value
            elseif Key == 'Visible' then
                Frame['Visible'] = Value
            elseif Points[Key] ~= nil then
                Points[Key] = Value
                if Key == 'From' then
                    return
                end

                local StartPoint, EndPoint, Thickness = Points['From'], Points['To'], Points['Thickness']
                local X1, Y1, X2, Y2 =
                    Floor(StartPoint['X']), Floor(StartPoint['Y']), Floor(EndPoint['X']), Floor(EndPoint['Y'])
                local DX, DY = X2 - X1, Y2 - Y1

                if Abs(DX) <= 1 or Abs(DY) <= 1 then
                    local Half = Floor(Thickness / 2)
                    local Steep = Abs(DY) >= Abs(DX)
                    Frame['AnchorPoint'] = Vec2(0, 0)
                    Frame['Rotation'] = 0
                    Frame['Position'] = Steep and FromOffset(X1 - Half, Min(Y1, Y2) - Half)
                        or FromOffset(Min(X1, X2) - Half, Y1 - Half)
                    Frame['Size'] = Steep and FromOffset(Thickness, Abs(DY) + 1 + Half * 2)
                        or FromOffset(Abs(DX) + 1 + Half * 2, Thickness)
                    return
                end

                local Length = Floor(math['sqrt'](DX * DX + DY * DY) + 0.5) + Thickness
                local CX, CY = (X1 + X2) * 0.5 + 0.5, (Y1 + Y2) * 0.5 + 0.5
                local PX, PY = Floor(CX), Floor(CY)

                Frame['Position'] = FromOffset(PX, PY)
                Frame['Size'] = FromOffset(Length, Thickness)
                Frame['AnchorPoint'] = Vec2(0.5 - (CX - PX) / Length, 0.5 - (CY - PY) / Thickness)
                Frame['Rotation'] = math['deg'](math['atan2'](DY, DX))
            end
        end,
    })
end

local function Line(Thickness, Z, Parent)
    local Object = Parent and GuiLine(Parent, Z) or Drawing['new']('Line')
    Object['Thickness'] = Thickness
    Object['Transparency'] = 0
    Object['ZIndex'] = Z
    Object['Visible'] = false

    return {
        ['Drawing'] = Object,
        ['IsVisible'] = false,
        ['Thick'] = Thickness,
        ['X1'] = -1,
        ['Y1'] = -1,
        ['X2'] = -1,
        ['Y2'] = -1,
    }
end

local function HideLine(Item)
    if Item and Item['IsVisible'] then
        Item['IsVisible'] = false
        Item['Drawing']['Visible'] = false
    end
end

local function StrokeLine(Item, X1, Y1, X2, Y2, Color, Thickness)
    local Object = Item['Drawing']

    local Moved = Item['X1'] ~= X1 or Item['Y1'] ~= Y1
    if Moved then
        Item['X1'] = X1
        Item['Y1'] = Y1
        Object['From'] = Vec2(X1, Y1)
    end

    if Moved or Item['X2'] ~= X2 or Item['Y2'] ~= Y2 then
        Item['X2'] = X2
        Item['Y2'] = Y2
        Object['To'] = Vec2(X2, Y2)
    end

    Update(Item, 'Col', Object, 'Color', Color)
    Update(Item, 'Thick', Object, 'Thickness', Thickness)
    Update(Item, 'IsVisible', Object, 'Visible', true)
end

local function NewPair(Parent)
    return { ['Back'] = Line(3, 1, Parent), ['Front'] = Line(1, 2, Parent) }
end

local function HidePair(Pair)
    if Pair then
        HideLine(Pair['Front'])
        HideLine(Pair['Back'])
    end
end

local function KillPair(Pair)
    Pair['Front']['Drawing']:Remove()
    Pair['Back']['Drawing']:Remove()
end

local function DrawPair(Pair, X1, Y1, X2, Y2, Color, Thickness, Outline, OutlineColor)
    if Outline then
        StrokeLine(Pair['Back'], X1, Y1, X2, Y2, OutlineColor, Thickness + 2)
    else
        HideLine(Pair['Back'])
    end
    StrokeLine(Pair['Front'], X1, Y1, X2, Y2, Color, Thickness)
end

-- // Flags + projection
function ESP:Source(Key)
    local External = self['ExtFlags']
    local Value = External and External[Key]
    if Value == nil then
        return self['Flags'][Key]
    end
    return Value
end

function ESP:Get(Key)
    local Value = self['Values'][Key]
    if Value ~= nil then
        return Value
    end
    return Unwrap(self:Source(Key))
end

function ESP:Color(Key, Fallback)
    local Value = self:Get(Key)
    return Value ~= nil and Value or Fallback
end

function ESP:Raw(Key)
    local Value = self:Source(Key)
    if type(Value) == 'table' and Value['Get'] then
        Value = Value:Get()
    end
    return Value
end

function ESP:ShownName(Data)
    local Mode = self['Values']['NameType']
    if Mode == 'Display' then
        return Data['Display']
    elseif Mode == 'Username' then
        return Data['Name']
    end
    return Data['Both']
end

function ESP:Wts(World)
    local X, Y, On, Depth = self:Project(World)
    return Vec2(X, Y), On, Depth
end

function ESP:View()
    return Camera['CFrame'], Camera['ViewportSize'], Camera['FieldOfView']
end

function ESP:Mouse()
    return UserInputService:GetMouseLocation()
end

function ESP:Project(World)
    local Point, On = Camera:WorldToViewportPoint(World)
    return Point['X'], Point['Y'], On, Point['Z']
end

function ESP:IsRagdolled(Humanoid, Char)
    if not Humanoid or not Ragdolled[Humanoid:GetState()] or Humanoid['Sit'] or Humanoid['SeatPart'] then
        return false
    end

    Char = Char or Humanoid['Parent']
    local Root = Char and Char:FindFirstChild('HumanoidRootPart')
    if (Char and Char:FindFirstChild('SeatWeld')) or (Root and Root:FindFirstChild('SeatWeld')) then
        return false
    end

    if Root then
        for _, Joint in Root:GetChildren() do
            if Joint:IsA('Weld') or Joint:IsA('WeldConstraint') or Joint:IsA('Motor6D') then
                local Other = (Joint['Part0'] == Root and Joint['Part1']) or (Joint['Part1'] == Root and Joint['Part0'])
                if Other and (Other:IsA('Seat') or Other:IsA('VehicleSeat')) then
                    return false
                end
            end
        end
    end

    return true
end

function ESP:Bounds(Object, Char, Root, Live)
    local RootPosition = Root['Position']
    local Look = self['CameraPosition'] - RootPosition
    if Look:Dot(self['CameraLook']) >= 0 then
        return
    end

    local Parts = Object:Limbs(Char, Root, self['Now'])
    if not Parts[1] then
        return
    end

    local BoxFrame = CFrame['new'](RootPosition) * CFrame['Angles'](0, math['atan2'](Look['X'], Look['Z']), 0)
    local Points = Object['Shape']
    if Live then
        local Lower, Upper = Fit(Parts, nil, BoxFrame:Inverse())
        local Mid, Half = (Lower + Upper) * 0.5, (Upper - Lower) * 0.5
        Points = Object['Live']
        for I = 1, 8 do
            Points[I] = Mid + Half * BoxVerts[I]
        end
    end

    local MinX, MinY, MaxX, MaxY = Huge, Huge, -Huge, -Huge
    for I = 1, 8 do
        local ScreenX, ScreenY, _, Depth = self:Project(BoxFrame * Points[I])
        if Depth <= 0.15 then
            return
        end
        MinX, MaxX = Min(MinX, ScreenX), Max(MaxX, ScreenX)
        MinY, MaxY = Min(MinY, ScreenY), Max(MaxY, ScreenY)
    end

    local ViewSize = self['ViewSize']
    local X, Y = Floor(MinX) - 3, Floor(MinY) - 3
    local W, H = Ceil(MaxX) + 3 - X, Ceil(MaxY) + 3 - Y
    if
        MaxX < 0
        or MaxY < 0
        or MinX > ViewSize['X']
        or MinY > ViewSize['Y']
        or W > ViewSize['X']
        or H > ViewSize['Y']
    then
        return
    end

    return X, Y, W, H
end

-- // Template
function ESP:Build()
    local Clear = { ['BackgroundTransparency'] = 1 }
    local TextBase = {
        ['BackgroundTransparency'] = 1,
        ['FontFace'] = self['Font'],
        ['Text'] = '',
        ['TextColor3'] = White,
        ['TextSize'] = 12,
    }

    local function Group(Props)
        return Create('Frame', Props, Clear)
    end

    local function Label(Props)
        local Object = Create('TextLabel', Props, TextBase)
        Stroke(Object)
        return Object
    end

    local function List(Parent, Props)
        Props['Parent'] = Parent
        Props['SortOrder'] = Enum['SortOrder']['LayoutOrder']
        return Create('UIListLayout', Props)
    end

    local Holder = Create('Frame', {
        ['BackgroundColor3'] = White,
        ['BackgroundTransparency'] = 0.6,
        ['BorderSizePixel'] = 0,
        ['Size'] = FromOffset(250, 250),
    })

    -- // Left (health)
    local Left = Group({
        ['Parent'] = Holder,
        ['AnchorPoint'] = Vec2(1, 0),
        ['AutomaticSize'] = Enum['AutomaticSize']['X'],
        ['Position'] = Dim2(0, -2, 0, 0),
        ['Size'] = Dim2(0, 1, 1, 0),
    })

    List(Left, {
        ['FillDirection'] = Enum['FillDirection']['Horizontal'],
        ['Padding'] = UDim['new'](0, 2),
        ['VerticalAlignment'] = Enum['VerticalAlignment']['Bottom'],
        ['VerticalFlex'] = Enum['UIFlexAlignment']['Fill'],
    })

    Create(
        'UIPadding',
        { ['Parent'] = Left, ['PaddingBottom'] = UDim['new'](0, 1), ['PaddingTop'] = UDim['new'](0, 1) }
    )

    local BarHolder =
        Group({ ['Parent'] = Left, ['AutomaticSize'] = Enum['AutomaticSize']['X'], ['Size'] = Dim2(0, 5, 1, 0) })
    List(BarHolder, { ['FillDirection'] = Enum['FillDirection']['Horizontal'], ['Padding'] = UDim['new'](0, -10) })

    local HealthBack = Create(
        'Frame',
        { ['Parent'] = BarHolder, ['BackgroundColor3'] = Black, ['BorderSizePixel'] = 0, ['Size'] = Dim2(0, 4, 1, 0) }
    )

    local HealthBar = Create('Frame', {
        ['Parent'] = HealthBack,
        ['BackgroundColor3'] = White,
        ['BorderSizePixel'] = 0,
        ['LayoutOrder'] = 1,
        ['Position'] = Dim2(0, 1, 0.25, 0),
        ['Size'] = Dim2(1, -2, 0.75, 0),
    })
    Stroke(HealthBar, true)

    Create('UIGradient', {
        ['Parent'] = HealthBar,
        ['Rotation'] = 90,
        ['Color'] = ColorSequence['new']({
            ColorSequenceKeypoint['new'](0, Rgb(0, 255, 80)),
            ColorSequenceKeypoint['new'](0.4, Rgb(255, 230, 0)),
            ColorSequenceKeypoint['new'](0.7, Rgb(255, 120, 0)),
            ColorSequenceKeypoint['new'](1, Rgb(255, 40, 40)),
        }),
    })

    local HealthText = Label({
        ['Parent'] = HealthBar,
        ['AnchorPoint'] = Vec2(0.5, 0.5),
        ['Position'] = Dim2(0.5, 0, 0, -1),
        ['Size'] = Dim2(0, 0, 0, 12),
        ['TextColor3'] = Rgb(0, 255, 80),
    })

    -- // Up (name)
    local Up = Group({
        ['Parent'] = Holder,
        ['AnchorPoint'] = Vec2(0, 1),
        ['AutomaticSize'] = Enum['AutomaticSize']['Y'],
        ['Position'] = Dim2(0, 0, 0, -3),
        ['Size'] = Dim2(1, 0, 0, 1),
    })
    List(Up, {})

    local TitleHolder = Group({
        ['Parent'] = Up,
        ['AutomaticSize'] = Enum['AutomaticSize']['XY'],
        ['Position'] = Dim2(0, 1, 0, -5),
        ['Size'] = Dim2(1, -2, 0, 0),
    })

    local NameText =
        Label({ ['Parent'] = TitleHolder, ['AutomaticSize'] = Enum['AutomaticSize']['Y'], ['Size'] = Dim2(1, 0, 1, 0) })

    -- // Down (distance, weapon, armor)
    local Down = Group({
        ['Parent'] = Holder,
        ['AutomaticSize'] = Enum['AutomaticSize']['Y'],
        ['Position'] = Dim2(0, -1, 1, 1),
        ['Size'] = Dim2(1, 2, 0, 0),
    })

    local BottomList = Group({
        ['Parent'] = Down,
        ['AutomaticSize'] = Enum['AutomaticSize']['Y'],
        ['Position'] = Dim2(0, 2, 0, 0),
        ['Size'] = Dim2(1, -4, 0, 0),
    })
    List(BottomList, { ['Padding'] = UDim['new'](0, 3) })

    local function InfoLine(Order)
        return Label({
            ['Parent'] = BottomList,
            ['LayoutOrder'] = Order,
            ['Size'] = Dim2(1, 0, 0, 12),
            ['TextYAlignment'] = Enum['TextYAlignment']['Top'],
        })
    end

    local DistanceText, WeaponText = InfoLine(1), InfoLine(2)

    local ArmorHolder = Group({
        ['Parent'] = BottomList,
        ['AutomaticSize'] = Enum['AutomaticSize']['Y'],
        ['LayoutOrder'] = 100,
        ['Size'] = Dim2(1, 0, 0, 0),
    })
    Create('UIPadding', { ['Parent'] = ArmorHolder, ['PaddingTop'] = UDim['new'](0, 3) })

    local ArmorBack = Create(
        'Frame',
        { ['Parent'] = ArmorHolder, ['BackgroundColor3'] = Black, ['BorderSizePixel'] = 0, ['Size'] = Dim2(1, 0, 0, 2) }
    )
    Stroke(ArmorBack, true)

    local ArmorBar = Create('Frame', {
        ['Parent'] = ArmorBack,
        ['AutomaticSize'] = Enum['AutomaticSize']['X'],
        ['BackgroundColor3'] = White,
        ['BorderSizePixel'] = 0,
        ['Size'] = Dim2(0.5, 0, 1, 0),
    })
    Stroke(ArmorBar, true)

    Create(
        'UIGradient',
        { ['Parent'] = ArmorBar, ['Rotation'] = 90, ['Color'] = ColorSequence['new'](Rgb(0, 85, 255)) }
    )

    local ArmorText = Label({
        ['Parent'] = ArmorBar,
        ['AnchorPoint'] = Vec2(0.5, 0.5),
        ['Position'] = Dim2(1, 0, 0, 1),
        ['Size'] = Dim2(0, 0, 0, 12),
        ['TextColor3'] = Rgb(0, 85, 255),
        ['TextYAlignment'] = Enum['TextYAlignment']['Top'],
    })

    -- // Box strokes
    local Inline, Outline = BoxStrokes(Holder, Rgb(212, 213, 255), Black)

    Create('UIGradient', {
        ['Parent'] = Inline,
        ['Color'] = ColorSequence['new']({
            ColorSequenceKeypoint['new'](0, White),
            ColorSequenceKeypoint['new'](1, Rgb(199, 199, 199)),
        }),
    })

    -- // Right (flags)
    local Right = Group({
        ['Parent'] = Holder,
        ['AutomaticSize'] = Enum['AutomaticSize']['X'],
        ['Position'] = Dim2(1, 2, 0, 0),
        ['Size'] = Dim2(0, 1, 1, 0),
    })

    Create('UIPadding', { ['Parent'] = Right, ['PaddingTop'] = UDim['new'](0, -3) })

    local FlagsHolder = Group({
        ['Parent'] = Right,
        ['AutomaticSize'] = Enum['AutomaticSize']['X'],
        ['Position'] = Dim2(0, 2, 0, 1),
        ['Size'] = Dim2(0, 0, 1, -2),
    })
    List(FlagsHolder, {})

    local FlagText = Label({
        ['Parent'] = FlagsHolder,
        ['AutomaticSize'] = Enum['AutomaticSize']['XY'],
        ['Size'] = Dim2(1, 0, 0, 0),
        ['TextXAlignment'] = Enum['TextXAlignment']['Left'],
        ['TextYAlignment'] = Enum['TextYAlignment']['Top'],
    })

    -- // Fill + corners
    local HolderGrad = Create('UIGradient', {
        ['Parent'] = Holder,
        ['Rotation'] = -90,
        ['Color'] = ColorSequence['new'](Rgb(212, 213, 255)),
        ['Transparency'] = FillTrans['Full'],
    })

    local Corners = Create('Frame', {
        ['Parent'] = Holder,
        ['BackgroundTransparency'] = 1,
        ['BorderSizePixel'] = 0,
        ['Size'] = Dim2(1, 0, 1, 0),
        ['Visible'] = false,
        ['ZIndex'] = 3,
    })

    local Layout = {
        { Dim2(0, -1, 0, -1), Dim2(0.3, 0, 0, 1), Vec2(0, 0), 0 },
        { Dim2(0, -1, 0, 0), Dim2(0, 1, 0.3, 0), Vec2(0, 0), 180 },
        { Dim2(1, 1, 0, -1), Dim2(0.3, 0, 0, 1), Vec2(1, 0), 0 },
        { Dim2(1, 1, 0, 0), Dim2(0, 1, 0.3, 0), Vec2(1, 0), 180 },
        { Dim2(0, -1, 1, 1), Dim2(0.3, 0, 0, 1), Vec2(0, 1), 0 },
        { Dim2(0, -1, 1, 1), Dim2(0, 1, 0.3, 0), Vec2(0, 1), -180 },
        { Dim2(1, 1, 1, 1), Dim2(0.3, 0, 0, 1), Vec2(1, 1), 0 },
        { Dim2(1, 1, 1, 1), Dim2(0, 1, 0.3, 0), Vec2(1, 1), -180 },
    }

    local Edges, EdgeStrokes = {}, {}
    for I, Data in Layout do
        Edges[I] = Create('Frame', {
            ['Parent'] = Corners,
            ['BorderSizePixel'] = 0,
            ['BackgroundColor3'] = White,
            ['Position'] = Data[1],
            ['Size'] = Data[2],
            ['AnchorPoint'] = Data[3],
            ['Rotation'] = Data[4],
        })
        EdgeStrokes[I] = Stroke(Edges[I])
    end

    return Holder,
        {
            ['Inline'] = Inline,
            ['Outline'] = Outline,
            ['Corners'] = Corners,
            ['Edges'] = Edges,
            ['EdgeStrokes'] = EdgeStrokes,
            ['Holder'] = Holder,
            ['HolderGrad'] = HolderGrad,
            ['NameText'] = NameText,
            ['DistanceText'] = DistanceText,
            ['WeaponText'] = WeaponText,
            ['FlagsHolder'] = FlagsHolder,
            ['FlagText'] = FlagText,
            ['HealthBack'] = HealthBack,
            ['HealthBar'] = HealthBar,
            ['HealthText'] = HealthText,
            ['ArmorBack'] = ArmorBack,
            ['ArmorBar'] = ArmorBar,
            ['ArmorText'] = ArmorText,
        }
end

function ESP:BuildBox(Parent, InlineColor, OutlineColor)
    local Frame = Create('Frame', { ['Parent'] = Parent, ['BackgroundTransparency'] = 1, ['BorderSizePixel'] = 0 })
    local Inline, Outline = BoxStrokes(Frame, InlineColor or White, OutlineColor or Black)
    return Frame, Inline, Outline
end

-- // Components
local Base = {}
Base['__index'] = Base

local function Class(Parent)
    local Object = setmetatable({}, { ['__index'] = Parent or Base })
    Object['__index'] = Object
    return Object
end

function Base:New(Refs)
    return setmetatable({ ['Items'] = {}, ['Refs'] = Refs }, self)
end

function Base:Kill()
    for _, Item in self['Items'] do
        if typeof(Item) == 'Instance' then
            Item:Destroy()
        end
    end
    table['clear'](self['Items'])
end

local BoxComponent = Class()
ESP['Box'] = BoxComponent

function BoxComponent:Draw(Esp, On, Data)
    local Refs, Values = self['Refs'], Esp['Values']
    local Is2D = On and Values['BoxType'] == '2D'

    Set(Refs['Inline'], 'Enabled', Is2D)
    Set(Refs['Outline'], 'Enabled', Is2D)
    Set(Refs['Corners'], 'Visible', On and not Is2D)

    if On and not Is2D then
        local Across, Down = Floor(Data['W'] * 0.3 + 0.5), Floor(Data['H'] * 0.3 + 0.5)
        if self['Across'] ~= Across or self['Down'] ~= Down then
            self['Across'], self['Down'] = Across, Down
            for Index, Edge in Refs['Edges'] do
                Edge['Size'] = Index % 2 == 1 and FromOffset(Across, 1) or FromOffset(1, Down)
            end
        end
    end

    if not On then
        return
    end

    local Color, OutlineColor = Values['BoxColor'], Values['BoxOutlineColor']
    if self['Col'] ~= Color then
        self['Col'] = Color
        Refs['Inline']['Color'] = Color
        for _, Edge in Refs['Edges'] do
            Edge['BackgroundColor3'] = Color
        end
    end

    if self['OutCol'] ~= OutlineColor then
        self['OutCol'] = OutlineColor
        Refs['Outline']['Color'] = OutlineColor
        for _, Edge in Refs['EdgeStrokes'] do
            Edge['Color'] = OutlineColor
        end
    end
end

local FillComponent = Class()
ESP['Fill'] = FillComponent

function FillComponent:Draw(Esp, On)
    Paint(self['Refs']['Holder'], self['Refs']['HolderGrad'], On, Esp['FillConfig'], self)
end

local TextComponent = Class()
ESP['Text'] = TextComponent

local Centered = { 'NameText', 'DistanceText', 'WeaponText' }

function TextComponent:New(Refs)
    local Self = Base['New'](self, Refs)
    for _, Key in Centered do
        local Label = Refs[Key]
        Label:GetPropertyChangedSignal('TextBounds'):Connect(function()
            FitCentered(Label, Self['Width'] or 0, Self)
        end)
    end
    return Self
end

function TextComponent:Draw(Esp, Data)
    local Values, Refs = Esp['Values'], self['Refs']

    local Width = Data['W'] - 2
    if self['Width'] ~= Width then
        self['Width'] = Width
        for _, Key in Centered do
            FitCentered(Refs[Key], Width, self)
        end
    end

    local NameLabel = Refs['NameText']
    Set(NameLabel, 'Visible', Values['Names'])
    if Values['Names'] then
        Update(self, 'NameCol', NameLabel, 'TextColor3', Values['NameColor'])
        Update(self, 'ShownName', NameLabel, 'Text', Esp:ShownName(Data))
    end

    local DistanceLabel = Refs['DistanceText']
    Set(DistanceLabel, 'Visible', Values['Distance'])
    if Values['Distance'] then
        Update(self, 'DistCol', DistanceLabel, 'TextColor3', Values['DistanceColor'])
        if self['Studs'] ~= Data['Studs'] then
            self['Studs'] = Data['Studs']
            DistanceLabel['Text'] = Data['Studs'] .. ' st'
        end
    end

    local Tool = Data['Weapon']
    local WeaponOn = Values['Weapon'] and Tool ~= ''
    local WeaponLabel = Refs['WeaponText']
    Set(WeaponLabel, 'Visible', WeaponOn)
    if WeaponOn then
        Update(self, 'WeaponCol', WeaponLabel, 'TextColor3', Values['WeaponColor'])
        Update(self, 'Tool', WeaponLabel, 'Text', Tool)
    end
end

local HeadComponent = Class()
ESP['Head'] = HeadComponent

local RingSides = 16
local RingPoints = {}
for I = 1, RingSides do
    local Angle = (I - 0.5) / RingSides * math['pi'] * 2
    RingPoints[I] = Vec2(math['sin'](Angle), math['cos'](Angle))
end

local function HeadScale(Part)
    local Mesh = Part:FindFirstChildOfClass('SpecialMesh')
    return Mesh and Mesh['MeshType'] == Enum['MeshType']['Head'] and Mesh['Scale']['Y'] or 1
end

function HeadComponent:Boot(Gui, LineParent)
    if self['Root'] then
        return
    end

    self['Ring'] = table['create'](RingSides)
    for I = 1, RingSides do
        self['Ring'][I] = NewPair(LineParent)
    end

    local Root = Create('Frame', {
        ['Parent'] = Gui,
        ['AnchorPoint'] = Vec2(0.5, 0.5),
        ['BackgroundTransparency'] = 1,
        ['BorderSizePixel'] = 0,
        ['Size'] = FromOffset(50, 50),
        ['Visible'] = false,
    })

    self['Inner'] = Create(
        'Frame',
        { ['Parent'] = Root, ['BackgroundColor3'] = White, ['BorderSizePixel'] = 0, ['Size'] = Dim2(1, 0, 1, 0) }
    )
    Create('UICorner', { ['Parent'] = self['Inner'], ['CornerRadius'] = UDim['new'](1, 0) })

    self['Grad'] = Create('UIGradient', {
        ['Parent'] = self['Inner'],
        ['Rotation'] = -90,
        ['Color'] = ColorSequence['new'](Rgb(255, 0, 75)),
        ['Transparency'] = FillTrans['Full'],
    })

    self['Root'] = Root
    self['IsVisible'] = false
    table['insert'](self['Items'], Root)
end

function HeadComponent:Hide()
    if self['IsVisible'] then
        self['IsVisible'] = false
        self['Root']['Visible'] = false
        self:HideRing()
    end
end

function HeadComponent:HideRing()
    for _, Pair in self['Ring'] do
        HidePair(Pair)
    end
end

function HeadComponent:DrawRing(X, Y, Radius, Color, Config)
    for I, Pair in self['Ring'] do
        local From, To = RingPoints[I], RingPoints[I % RingSides + 1]
        if Abs(To['Y']) > Abs(From['Y']) then
            From, To = To, From
        end

        DrawPair(
            Pair,
            X + Floor(From['X'] * Radius + 0.5),
            Y + Floor(From['Y'] * Radius + 0.5),
            X + Floor(To['X'] * Radius + 0.5),
            Y + Floor(To['Y'] * Radius + 0.5),
            Color,
            1,
            Config['Outline'],
            Config['OutlineColor']
        )
    end
end

function HeadComponent:Kill()
    for _, Pair in self['Ring'] or {} do
        KillPair(Pair)
    end
    Base['Kill'](self)
    table['clear'](self)
    self['Items'] = {}
end

function HeadComponent:Draw(Esp, On, Data)
    Data['Ring'] = nil

    local Part = Data['Head']
    if not On or not Part then
        self:Hide()
        return
    end

    local X, Y, Visible, Z = Esp:Project(Part['Position'])
    if not Visible or Z <= 0 then
        self:Hide()
        return
    end

    self:Boot(Esp['Gui'], Esp['LineParent'])

    if self['Part'] ~= Part then
        self['Part'] = Part
        self['Scale'] = HeadScale(Part)
    end

    local Config, Root, Size = Esp['HeadConfig'], self['Root'], Part['Size']
    local Width = Min(Size['X'], Size['Y']) * self['Scale']
    local Radius = Max(Floor(Width * 0.5 / Z * Esp['PixelScale'] + 0.5), 2)
    local Diameter = Radius * 2
    X, Y = Floor(X + 0.5), Floor(Y + 0.5)

    Update(self, 'IsVisible', Root, 'Visible', true)

    if self['X'] ~= X or self['Y'] ~= Y then
        self['X'] = X
        self['Y'] = Y
        Root['Position'] = FromOffset(X, Y)
    end

    if self['Diameter'] ~= Diameter then
        self['Diameter'] = Diameter
        Root['Size'] = FromOffset(Diameter, Diameter)
    end

    if Config['Stroke'] then
        Data['Ring'] = Radius
        self:DrawRing(X, Y, Radius, Config['Stroke'], Config)
    else
        self:HideRing()
    end

    Paint(self['Inner'], self['Grad'], Config['Fill'], Config, self)
end

local BarComponent = Class()
ESP['Bar'] = BarComponent

function BarComponent:New(Back, Fill, Text, Vertical)
    local Self = Base['New'](self)
    Self['Back'] = Back
    Self['Fill'] = Fill
    Self['Text'] = Text
    Self['Grad'] = Fill:FindFirstChildOfClass('UIGradient')
    Self['Vertical'] = Vertical

    if Text then
        Text:GetPropertyChangedSignal('TextBounds'):Connect(function()
            FitAnchored(Text, Self)
        end)
    end

    return Self
end

function BarComponent:SetGrad(Config, From, To, Steps)
    local Gradient = self['Grad']
    if not Gradient then
        return
    end

    From = Clamp(From or 0, 0, 1)
    To = Clamp(To or 1, 0, 1)
    if To <= From then
        To = Min(From + 0.001, 1)
    end

    Steps = Steps or 40
    local StepFrom = Floor(From * Steps + 0.5)
    local StepTo = Floor(To * Steps + 0.5)
    local Stamp = Config['Stamp']

    if self['StepFrom'] == StepFrom and self['StepTo'] == StepTo and self['Stamp'] == Stamp then
        return
    end

    self['StepFrom'] = StepFrom
    self['StepTo'] = StepTo
    self['Stamp'] = Stamp

    local Colors, Stops = Config['Colors'], Config['Stops']
    local Span = To - From
    local Points = { ColorSequenceKeypoint['new'](0, SampleGrad(Colors, Stops, From)) }

    for I = 1, #Colors do
        local T = Stops and Stops[I] or ((I - 1) / Max(#Colors - 1, 1))
        if T > From + 0.001 and T < To - 0.001 then
            Points[#Points + 1] = ColorSequenceKeypoint['new']((T - From) / Span, Colors[I])
        end
    end

    Points[#Points + 1] = ColorSequenceKeypoint['new'](1, SampleGrad(Colors, Stops, To))
    Gradient['Color'] = ColorSequence['new'](Points)
end

function BarComponent:Draw(On, Percent, Value, Config, Span, Direct)
    Set(self['Back'], 'Visible', On)
    Set(self['Back']['Parent'], 'Visible', On)

    if not On then
        return
    end

    Percent = Clamp(Percent or 0, 0, 1)
    local Vertical = self['Vertical']

    local Now = Clock()
    if self['To'] == nil or Direct then
        self['From'], self['To'], self['Start'] = Percent, Percent, Now
    elseif Abs(self['To'] - Percent) >= 0.01 then
        self['From'], self['To'], self['Start'] = self['Shown'], Percent, Now
    end

    local Alpha = Min((Now - self['Start']) / BarTime, 1)
    local Shown = self['From'] + (self['To'] - self['From']) * (1 - (1 - Alpha) ^ 2)
    local Filled = Floor(Span * Shown + 0.5)
    self['Shown'] = Shown
    self:SetGrad(Config, Vertical and Span > 0 and 1 - Filled / Span or 0, 1, Max(Span, 1))

    if self['Filled'] ~= Filled or self['Span'] ~= Span then
        self['Filled'], self['Span'] = Filled, Span
        if Vertical then
            self['Fill']['Size'] = Dim2(1, -2, 0, Filled)
            self['Fill']['Position'] = Dim2(0, 1, 0, Span - Filled)
        else
            self['Fill']['Size'] = Dim2(0, Filled, 1, 0)
        end
    end

    local Label = self['Text']
    if not Label then
        return
    end

    Value = Value or Floor(Percent * 100 + 0.5)
    Set(Label, 'Visible', Config['Text'] and Value > 0 and Percent < 1)

    local Color = Config['TextCol']
    if Config['Dynamic'] and Config['Stops'] then
        Color = SampleGrad(Config['Colors'], Config['Stops'], Vertical and Span > 0 and 1 - Filled / Span or 0)
    end
    Update(self, 'Col', Label, 'TextColor3', Color)

    if self['Value'] ~= Value then
        self['Value'] = Value
        Label['Text'] = tostring(Value)
        FitAnchored(Label, self)
    end
end

local FlagComponent = Class()
ESP['Flag'] = FlagComponent

function FlagComponent:New(Refs)
    local Self = Base['New'](self, Refs)
    Refs['FlagText']['Visible'] = false
    Self['Labels'] = {}
    Self['Hold'] = {}
    return Self
end

function FlagComponent:Label(Name, Order, Color)
    local Entry = self['Labels'][Name]
    if not Entry then
        local FlagLabel = self['Refs']['FlagText']:Clone()
        FlagLabel['Name'] = '\0'
        FlagLabel['Text'] = Name
        FlagLabel['Parent'] = self['Refs']['FlagsHolder']
        Entry = { ['FlagLabel'] = FlagLabel, ['IsVisible'] = false }
        self['Labels'][Name] = Entry
        table['insert'](self['Items'], FlagLabel)
    end

    local FlagLabel = Entry['FlagLabel']
    Update(Entry, 'Order', FlagLabel, 'LayoutOrder', Order)
    Update(Entry, 'Col', FlagLabel, 'TextColor3', Color)
    Update(Entry, 'IsVisible', FlagLabel, 'Visible', true)
end

function FlagComponent:Draw(Esp, On, Data)
    Set(self['Refs']['FlagsHolder'], 'Visible', On)
    local Flags = Data['Flags']
    if not On or not Flags then
        return
    end

    local Color = Esp['Values']['FlagColor']
    local Now = Esp['Now']
    local Hold = self['Hold']
    local Order = 0

    for _, Name in FlagOrder do
        local Active = Flags[Name]
        if Active then
            Hold[Name] = Now
        end

        local Stamp = Hold[Name]
        if Active or (Stamp and Now - Stamp < FlagHold) then
            Order += 1
            self:Label(Name, Order, Color)
        elseif self['Labels'][Name] then
            local Entry = self['Labels'][Name]
            Update(Entry, 'IsVisible', Entry['FlagLabel'], 'Visible', false)
        end
    end
end

-- // Finobe's r15 skeleton mapping system | https://github.com/i77lhm
local SkeletonComponent = Class()
ESP['Skeleton'] = SkeletonComponent

function SkeletonComponent:New()
    local Self = Base['New'](self)
    Self['Map'] = {}
    Self['X'] = {}
    Self['Y'] = {}
    Self['Seen'] = {}
    Self['Stamp'] = 0
    return Self
end

function SkeletonComponent:Hide()
    local Pairs = self['Pairs']
    if Pairs then
        for I = 1, BoneMax do
            HidePair(Pairs[I])
        end
    end
end

function SkeletonComponent:Build(Char, Now)
    if self['Char'] == Char and Now - self['Stamp'] < 0.5 then
        return
    end

    self['Char'] = Char
    self['Stamp'] = Now
    self['Rig'] = Char:FindFirstChild('UpperTorso') and Rigs['R15'] or Rigs['R6']

    local Map = self['Map']
    table['clear'](Map)

    for I, Node in self['Rig']['Nodes'] do
        local Part = Char:FindFirstChild(Node[1])
        local Offset = Part and NodeOffset(Part, Node)
        Map[I] = Offset and { Part, Offset } or false
    end
end

function SkeletonComponent:Draw(Esp, On, Data)
    if not On then
        self:Hide()
        return
    end

    if not self['Pairs'] then
        self['Pairs'] = table['create'](BoneMax)
        for I = 1, BoneMax do
            self['Pairs'][I] = NewPair(Esp['LineParent'])
        end
    end

    self:Build(Data['Char'], Esp['Now'])

    local Values, Pairs, Bones = Esp['Values'], self['Pairs'], self['Rig']['Bones']
    local X, Y, Seen = self['X'], self['Y'], self['Seen']

    for I, Node in self['Map'] do
        if Node then
            X[I], Y[I], Seen[I] = Esp:Project(Node[1]['CFrame'] * Node[2])
        else
            Seen[I] = false
        end
    end

    local Ring = Data['Ring']
    if Ring and Seen[1] and Seen[2] then
        local DX, DY = X[2] - X[1], Y[2] - Y[1]
        local Cut = Min(Ring / Max(math['sqrt'](DX * DX + DY * DY), 1), 1)
        X[1] += DX * Cut
        Y[1] += DY * Cut
    end

    for I = 1, BoneMax do
        local Bone = Bones[I]
        local From, To
        if Bone then
            From, To = Bone[1], Bone[2]
        end

        if Bone and Seen[From] and Seen[To] then
            DrawPair(
                Pairs[I],
                X[From],
                Y[From],
                X[To],
                Y[To],
                Values['SkeletonColor'],
                1,
                Values['SkeletonOutline'],
                Values['SkeletonOutlineColor']
            )
        else
            HidePair(Pairs[I])
        end
    end
end

function SkeletonComponent:Kill()
    if self['Pairs'] then
        for _, Pair in self['Pairs'] do
            KillPair(Pair)
        end
        self['Pairs'] = nil
    end
    table['clear'](self['Map'])
end

local HighlightComponent = Class()
ESP['Highlighter'] = HighlightComponent

function HighlightComponent:Hide()
    local Object = self['Inst']
    if not Object or not self['On'] then
        return
    end

    self['On'] = false
    self['Char'] = nil
    Object['Enabled'] = false
    Object['Adornee'] = nil
end

function HighlightComponent:Draw(Esp, On, Char, Humanoid)
    if not On or not Char or not Humanoid or Humanoid['Health'] <= 0 then
        self:Hide()
        return
    end

    if not self['Inst'] then
        self['Inst'] = Create('Highlight', {
            ['Parent'] = GuiParent,
            ['Enabled'] = false,
            ['FillColor'] = White,
            ['FillTransparency'] = 0.5,
            ['OutlineColor'] = Black,
            ['OutlineTransparency'] = 0,
            ['DepthMode'] = Enum['HighlightDepthMode']['AlwaysOnTop'],
        })
        table['insert'](self['Items'], self['Inst'])
    end

    local Values, Object = Esp['Values'], self['Inst']
    local OutlineTransparency = Values['HighlightOutline'] and Values['HighlightOutlineTransparency'] or 1

    Update(self, 'Char', Object, 'Adornee', Char)
    Update(self, 'Fill', Object, 'FillColor', Values['HighlightFill'])
    Update(self, 'Trans', Object, 'FillTransparency', Values['HighlightFillTransparency'])
    Update(self, 'OutCol', Object, 'OutlineColor', Values['HighlightOutlineColor'])
    Update(self, 'OutTrans', Object, 'OutlineTransparency', OutlineTransparency)
    Update(self, 'Depth', Object, 'DepthMode', DepthMode[Values['HighlightDepth']] or DepthMode['AlwaysOnTop'])
    Update(self, 'On', Object, 'Enabled', true)
end

local SingleLine = Class()

function SingleLine:Hide()
    HidePair(self['Pair'])
end

function SingleLine:Kill()
    if self['Pair'] then
        KillPair(self['Pair'])
        self['Pair'] = nil
    end
end

local TracerComponent = Class(SingleLine)
ESP['Trace'] = TracerComponent

function TracerComponent:Draw(Esp, On, Data)
    if not On then
        self:Hide()
        return
    end

    self['Pair'] = self['Pair'] or NewPair(Esp['LineParent'])

    local Values = Esp['Values']
    local X2 = Data['X'] + Data['W'] * 0.5
    local Y2 = Data['Y'] + Data['H'] * 0.5
    DrawPair(
        self['Pair'],
        Esp['FromX'],
        Esp['FromY'],
        X2,
        Y2,
        Values['TracerColor'],
        Values['TracerThickness'],
        Values['TracerOutline'],
        Values['TracerOutlineColor']
    )
end

local LookComponent = Class(SingleLine)
ESP['Look'] = LookComponent

function LookComponent:Draw(Esp, On, Data)
    local Head = Data['Head']
    if not On or not Head then
        self:Hide()
        return
    end

    local Values, HeadFrame = Esp['Values'], Head['CFrame']
    local X1, Y1, OnA = Esp:Project(HeadFrame['Position'])
    local X2, Y2, OnB = Esp:Project(HeadFrame['Position'] + HeadFrame['LookVector'] * Values['LookLength'])

    if not OnA and not OnB then
        self:Hide()
        return
    end

    self['Pair'] = self['Pair'] or NewPair(Esp['LineParent'])
    DrawPair(
        self['Pair'],
        X1,
        Y1,
        X2,
        Y2,
        Values['LookColor'],
        Values['LookThickness'],
        Values['LookOutline'],
        Values['LookOutlineColor']
    )
end

-- // Player object
local Lazy = { 'Skeleton', 'Highlighter', 'Head', 'Trace', 'Look' }
local Templated = { 'Box', 'Fill', 'Text', 'Health', 'Armor', 'Flag' }

local PlayerObject = {}
PlayerObject['__index'] = PlayerObject
ESP['Object'] = PlayerObject

function PlayerObject:New(Player, Esp)
    local Self = setmetatable({
        ['Player'] = Player,
        ['Name'] = Player['Name'],
        ['Display'] = Player['DisplayName'],
        ['Both'] = Player['DisplayName'] .. ' (@' .. Player['Name'] .. ')',
        ['Limb'] = {},
        ['Spare'] = {},
        ['Live'] = {},
        ['Stamp'] = 0,
        ['Data'] = { ['Flags'] = {} },
        ['Ready'] = false,
    }, PlayerObject)

    for _, Key in Lazy do
        Self[Key] = (Esp or ESP)[Key]:New()
    end

    return Self
end

function PlayerObject:Boot(Esp)
    if self['Ready'] then
        return
    end

    local Root, Lookup = CloneTree(Esp['Template'])
    Root['Visible'] = false
    Root['Parent'] = Esp['Gui']
    self['Root'] = Root

    local Refs = {}
    for Key, Object in Esp['TemplateRefs'] do
        if type(Object) == 'table' then
            Refs[Key] = {}
            for I, Item in Object do
                Refs[Key][I] = Lookup[Item]
            end
        else
            Refs[Key] = Lookup[Object]
        end
    end

    self['Box'] = BoxComponent:New(Refs)
    self['Fill'] = FillComponent:New(Refs)
    self['Text'] = TextComponent:New(Refs)
    self['Health'] = BarComponent:New(Refs['HealthBack'], Refs['HealthBar'], Refs['HealthText'], true)
    self['Armor'] = BarComponent:New(Refs['ArmorBack'], Refs['ArmorBar'], Refs['ArmorText'], false)
    self['Flag'] = FlagComponent:New(Refs)
    self['Ready'] = true
end

function PlayerObject:Refresh()
    local Char = self['Player']['Character']
    if Char ~= self['Char'] then
        self['Char'] = Char
        self['Hum'] = nil
        self['Part'] = nil
        self['HeadPart'] = nil
        self['Tool'] = nil
        self['ToolName'] = ''
        self['Base'] = nil
        self['Skeleton']['Char'] = nil
    end

    if not Char then
        return
    end

    local Humanoid = self['Hum']
    if not Humanoid or Humanoid['Parent'] ~= Char then
        Humanoid = Char:FindFirstChildOfClass('Humanoid')
        self['Hum'] = Humanoid
    end

    local Part = self['Part']
    if not Part or Part['Parent'] ~= Char then
        self['Part'] = Char:FindFirstChild('HumanoidRootPart')
            or Char:FindFirstChild('UpperTorso')
            or Char:FindFirstChild('Torso')
            or Char:FindFirstChild('LowerTorso')
            or Char:FindFirstChild('Head')
    end

    local HeadPart = self['HeadPart']
    if not HeadPart or HeadPart['Parent'] ~= Char then
        self['HeadPart'] = Char:FindFirstChild('Head')
    end

    return Char, Humanoid, self['Part']
end

function PlayerObject:Limbs(Char, Root, Now)
    if self['Base'] == Root and Now - self['Stamp'] < 0.5 then
        return self['Limb']
    end

    self['Stamp'] = Now
    local Old, Limb, Head = self['Limb'], self['Spare'], self['HeadPart']
    table['clear'](Limb)

    for _, Part in Char:GetChildren() do
        if BodyPart[Part['Name']] and Part:IsA('BasePart') then
            Limb[#Limb + 1] = Part
        elseif Head and Part:IsA('Accessory') then
            local Handle = Part:FindFirstChild('Handle')
            local Weld = Handle and Handle:FindFirstChildWhichIsA('JointInstance')
            if Weld and (Weld['Part0'] == Head or Weld['Part1'] == Head) then
                Limb[#Limb + 1] = Handle
            end
        end
    end

    self['Limb'], self['Spare'] = Limb, Old

    local Same = self['Base'] == Root and #Old == #Limb
    for I = 1, Same and #Limb or 0 do
        if Old[I] ~= Limb[I] then
            Same = false
            break
        end
    end

    if not Same and Limb[1] then
        self['Base'] = Root
        self['Shape'] = Shape(Limb, RestPose(Root, Limb))
    end

    return Limb
end

function PlayerObject:Weapon(Char)
    local Tool = Char:FindFirstChildOfClass('Tool')
    if Tool == self['Tool'] then
        return self['ToolName']
    end

    self['Tool'] = Tool
    if not Tool then
        self['ToolName'] = ''
    elseif Tool['Name']:sub(1, 1) == '[' and Tool['Name']:sub(-1) == ']' then
        self['ToolName'] = Tool['Name']
    else
        self['ToolName'] = '[' .. Tool['Name'] .. ']'
    end

    return self['ToolName']
end

function PlayerObject:Hide(KeepHighlight)
    if self['Ready'] and self['IsVisible'] then
        self['IsVisible'] = false
        self['Root']['Visible'] = false
    end

    for _, Key in Lazy do
        if Key ~= 'Highlighter' or not KeepHighlight then
            self[Key]:Hide()
        end
    end
end

function PlayerObject:Render(Esp, Data, MenuOpen)
    self:Boot(Esp)

    local Values, Root = Esp['Values'], self['Root']
    local X, Y = Data['X'], Data['Y']
    local W, H = Data['W'], Data['H']

    Update(self, 'IsVisible', Root, 'Visible', true)

    if self['X'] ~= X or self['Y'] ~= Y then
        self['X'] = X
        self['Y'] = Y
        Root['Position'] = FromOffset(X, Y)
    end

    if self['W'] ~= W or self['H'] ~= H then
        self['W'] = W
        self['H'] = H
        Root['Size'] = FromOffset(W, H)
    end

    self['Box']:Draw(Esp, Values['Boxes'], Data)
    self['Fill']:Draw(Esp, Values['Fill'])
    self['Text']:Draw(Esp, Data)
    self['Health']:Draw(
        Values['Healthbar'],
        Data['Health'],
        Data['HealthValue'],
        Esp['HealthConfig'],
        H - 2,
        Data['HealthDirect']
    )
    self['Armor']:Draw(Values['Armorbar'], 1, 100, Esp['ArmorConfig'], W - 2)
    self['Flag']:Draw(Esp, Values['EspFlags'], Data)
    self['Head']:Draw(Esp, Values['Head'] and not MenuOpen, Data)
    self['Skeleton']:Draw(Esp, Values['Skeletons'] and not MenuOpen, Data)
    self['Highlighter']:Draw(Esp, Values['Highlights'], Data['Char'], self['Hum'])
    self['Trace']:Draw(Esp, Values['Tracers'] and not MenuOpen, Data)
    self['Look']:Draw(Esp, Values['Look'] and not MenuOpen, Data)
end

function PlayerObject:Kill()
    for _, Key in Lazy do
        self[Key]:Kill()
    end

    if self['Ready'] then
        for _, Key in Templated do
            self[Key]:Kill()
        end
        self['Root']:Destroy()
        self['Ready'] = false
    end
end

-- // Per-frame data
function ESP:Data(Object)
    local Char, Humanoid, Part = Object:Refresh()
    if not Char or not Humanoid or not Part or Humanoid['Health'] <= 0 then
        return
    end

    local Values = self['Values']
    local Where = Part['Position']
    local Distance = (Where - self['CameraPosition'])['Magnitude']

    local MaxDistance = Values['MaxDistance'] or 0
    if MaxDistance > 0 and Distance > MaxDistance then
        return
    end

    local Ragdoll = self:IsRagdolled(Humanoid, Char)
    local BoxX, BoxY, BoxW, BoxH = self:Bounds(Object, Char, Part, Values['BoxDynamic'] or Ragdoll)
    if not BoxX then
        return
    end

    local Data = Object['Data']
    Data['X'], Data['Y'], Data['W'], Data['H'] = BoxX, BoxY, BoxW, BoxH
    Data['Char'] = Char
    Data['Head'] = Object['HeadPart']
    Data['Name'] = Object['Name']
    Data['Display'] = Object['Display']
    Data['Both'] = Object['Both']
    Data['Studs'] = Floor(Distance + 0.5)
    Data['Weapon'] = Values['Weapon'] and Object:Weapon(Char) or ''

    if Values['Healthbar'] then
        local MaxHealth, Health = Humanoid['MaxHealth'], Humanoid['Health']
        Data['Health'] = MaxHealth > 0 and Health / MaxHealth or 0
        Data['HealthValue'] = Floor(Health)
    else
        Data['Health'] = 0
        Data['HealthValue'] = 0
    end

    if Values['EspFlags'] then
        local State = Humanoid:GetState()
        local Falling = State == StateType['Freefall'] or State == StateType['FallingDown']
        local Jumping = State == StateType['Jumping']
        local Climbing = State == StateType['Climbing']
        local Swimming = State == StateType['Swimming']
        local Seated = State == StateType['Seated'] or Humanoid['Sit'] or Humanoid['SeatPart'] ~= nil
        local Flying = State == StateType['Flying']
        local Busy = Falling or Jumping or Climbing or Swimming or Seated or Ragdoll or Flying

        local Flags = Data['Flags']
        Flags['Ragdoll'] = Ragdoll
        Flags['Falling'] = Falling
        Flags['Jumping'] = Jumping
        Flags['Climbing'] = Climbing
        Flags['Swimming'] = Swimming
        Flags['Seated'] = Seated
        Flags['Flying'] = Flying
        Flags['Running'] = Humanoid['MoveDirection']['Magnitude'] > 0.05 and not Busy
    end

    return Data
end

function ESP:Pack()
    local Values = self['Values']
    for Key, Value in self['Flags'] do
        Values[Key] = Value
    end

    if self['ExtFlags'] then
        for Key, Value in self['ExtFlags'] do
            local Unwrapped = Unwrap(Value)
            if Unwrapped ~= nil then
                Values[Key] = Unwrapped
            end
        end
    end

    local CameraCFrame, ViewSize, FieldOfView = self:View()
    self['CameraCFrame'] = CameraCFrame
    self['CameraPosition'] = CameraCFrame['Position']
    self['CameraLook'] = CameraCFrame['LookVector']
    self['Now'] = Clock()
    self['ViewSize'] = ViewSize
    self['PixelScale'] = ViewSize['Y'] / (2 * Tan(Rad(FieldOfView) * 0.5))

    local Origin = Values['TracerOrigin']
    if Origin == 'Mouse' then
        local Mouse = self:Mouse()
        self['FromX'], self['FromY'] = Mouse['X'], Mouse['Y']
    else
        self['FromX'] = ViewSize['X'] * 0.5
        self['FromY'] = Origin == 'Top' and 0 or Origin == 'Center' and ViewSize['Y'] * 0.5 or ViewSize['Y']
    end

    local Fill = self['FillConfig']
    local Type = Values['FillType']
    local Rotation = Values['FillRotation']
    if not Rotation and Type ~= 'Full' then
        Rotation = FillRot[Values['FillHalf']] or FillRot['Top']
    end

    Fill['Trans'] = Values['FillTransparency']
    Fill['Static'] = Values['FillStatic']
    Fill['Type'] = Type
    Fill['Spin'] = Values['FillSpin']
    Fill['Rot'] = Fill['Spin'] and Floor(self['Now'] * Values['FillSpinSpeed']) % 360 or Rotation or FillRot['Bottom']

    local Head = self['HeadConfig']
    Head['Trans'] = Values['HeadFillTransparency']
    Head['Static'] = Values['HeadFillStatic']
    Head['Type'] = Values['HeadFillType']
    Head['Fill'] = Values['HeadFill']
    Head['Outline'] = Values['HeadOutline']
    Head['OutlineColor'] = Values['HeadOutlineColor']
    Head['Rot'] = Values['HeadSpin'] and Floor(self['Now'] * Values['HeadSpinSpeed']) % 360 or FillRot['Bottom']

    local Health = self['HealthConfig']
    local High, Mid, Low = Values['HealthHigh'], Values['HealthMid'], Values['HealthLow']
    local Colors = Health['Colors']

    if Colors[1] ~= High or Colors[2] ~= Mid or Colors[4] ~= Low then
        Colors[1], Colors[2], Colors[3], Colors[4] = High, Mid, Rgb(255, 120, 0), Low
        Health['Stamp'] += 1
    end

    Health['Text'] = Values['HealthText']
    Health['Dynamic'] = Values['HealthTextDynamic']

    local Armor = self['ArmorConfig']
    local ArmorCol = Values['ArmorColor']
    if Armor['Colors'][1] ~= ArmorCol then
        Armor['Colors'][1], Armor['Colors'][2] = ArmorCol, ArmorCol
        Armor['Stamp'] += 1
    end

    Armor['Text'] = Values['ArmorText']
    Armor['TextCol'] = ArmorCol

    self:UpdateColors()
end

function ESP:UpdateColors()
    local Values, Head = self['Values'], self['HeadConfig']
    self['FillConfig']['Col'] = Values['FillColor']
    Head['Col'] = Values['HeadFillColor']
    Head['Stroke'] = Values['HeadColor']
    self['HealthConfig']['TextCol'] = Values['HealthTextColor']
end

function ESP:Recolor(Color)
    local Values, Saved = self['Values'], self['Saved']
    for _, Key in self['TintKeys'] do
        if Color then
            Saved[Key], Values[Key] = Values[Key], Color
        else
            Values[Key], Saved[Key] = Saved[Key], nil
        end
    end
    self:UpdateColors()
end

-- // Loop
function ESP:Step()
    Camera = Workspace['CurrentCamera']
    if not Camera then
        return
    end

    if not self:Raw('Enabled') then
        if not self['Idle'] then
            self['Idle'] = true
            for _, Object in self['Objects'] do
                Object:Hide()
            end
        end
        return
    end

    self['Idle'] = false
    self:Boot()
    self:Pack()

    local Values = self['Values']
    local HighlightsOn = Values['Highlights']
    local Team = Values['TeamCheck'] and LocalPlayer['Team']
    local Menu = getgenv()['Library']
    local MenuOpen = Menu and Menu['Window'] and Menu['Window']['Open']
    local Tint = self['Tint']
    local Keys = self['TintKeys']

    for Player, Object in self['Objects'] do
        if Team and Player['Team'] == Team then
            Object:Hide()
            continue
        end

        local Color = Tint and Tint(Player)
        if Color == false then
            Object:Hide()
            continue
        end

        Color = Keys and Color
        if Color then
            self:Recolor(Color)
        end

        local Data = self:Data(Object)
        if Data then
            Object:Render(self, Data, MenuOpen)
        else
            Object:Hide(true)
            Object['Highlighter']:Draw(self, HighlightsOn, Object['Char'], Object['Hum'])
        end

        if Color then
            self:Recolor()
        end
    end
end

function ESP:AddPlayer(Player)
    if Player ~= LocalPlayer and not self['Objects'][Player] then
        self['Objects'][Player] = PlayerObject:New(Player)
    end
end

function ESP:RemovePlayer(Player)
    local Object = self['Objects'][Player]
    if Object then
        Object:Kill()
        self['Objects'][Player] = nil
    end
end

function ESP:Boot()
    if self['Gui'] then
        return
    end

    self['Gui'] = Create('ScreenGui', {
        ['ResetOnSpawn'] = false,
        ['IgnoreGuiInset'] = true,
        ['ZIndexBehavior'] = Enum['ZIndexBehavior']['Sibling'],
        ['DisplayOrder'] = 1,
        ['Parent'] = GuiParent,
    })

    self['Template'], self['TemplateRefs'] = self:Build()
    self['Template']['Visible'] = false
    self['Template']['Parent'] = self['Gui']
end

function ESP:Configs()
    self['FillConfig'] = {}
    self['HeadConfig'] = {}
    self['HealthConfig'] = { ['Colors'] = {}, ['Stops'] = { 0, 0.4, 0.7, 1 }, ['Stamp'] = 0 }
    self['ArmorConfig'] = { ['Colors'] = {}, ['Stamp'] = 0 }
end

function ESP:Init(ExtFlags)
    if ExtFlags then
        self['ExtFlags'] = ExtFlags
    end

    if self['Active'] then
        return self
    end

    self['Active'] = true
    self:Configs()

    for _, Player in Players:GetPlayers() do
        self:AddPlayer(Player)
    end

    local Connections = self['Connections']
    table['insert'](
        Connections,
        Players['PlayerAdded']:Connect(function(Player)
            self:AddPlayer(Player)
        end)
    )
    table['insert'](
        Connections,
        Players['PlayerRemoving']:Connect(function(Player)
            self:RemovePlayer(Player)
        end)
    )
    table['insert'](
        Connections,
        RunService['Heartbeat']:Connect(function()
            self:Step()
        end)
    )

    return self
end

function ESP:Unload()
    for I = #self['Connections'], 1, -1 do
        self['Connections'][I]:Disconnect()
        self['Connections'][I] = nil
    end

    for Player in self['Objects'] do
        self:RemovePlayer(Player)
    end

    if self['Gui'] then
        self['Gui']:Destroy()
        self['Gui'] = nil
        self['Template'] = nil
        self['TemplateRefs'] = nil
    end

    table['clear'](self['Values'])
    table['clear'](self['Saved'])
    self['Tint'] = nil
    self['TintKeys'] = nil
    self['Active'] = false
end

-- // Menu preview
local FakeHighlight = Class()

function FakeHighlight:Hide()
    local Tinted = self['Tinted']
    if not Tinted then
        return
    end

    for Part, Original in Tinted do
        Part['Color'] = Original
    end

    self['Tinted'] = nil
    self['Char'] = nil
end

FakeHighlight['Kill'] = FakeHighlight['Hide']

function FakeHighlight:Draw(Esp, On, Char)
    if not On or not Char then
        self:Hide()
        return
    end

    local Values = Esp['Values']
    local Fill = Values['HighlightFill']
    local Mix = 1 - Values['HighlightFillTransparency']
    if self['Char'] == Char and self['Fill'] == Fill and self['Mix'] == Mix then
        return
    end

    self:Hide()
    self['Char'], self['Fill'], self['Mix'] = Char, Fill, Mix
    self['Tinted'] = {}

    for _, Part in Char:GetDescendants() do
        if Part:IsA('BasePart') then
            self['Tinted'][Part] = Part['Color']
            Part['Color'] = Part['Color']:Lerp(Fill, Mix)
        end
    end
end

local Preview = setmetatable({ ['Highlighter'] = FakeHighlight }, { ['__index'] = ESP })
Preview['__index'] = Preview

function ESP:CreatePreview(Viewport)
    local Overlay = Create('Frame', {
        ['Parent'] = Viewport,
        ['BackgroundTransparency'] = 1,
        ['BorderSizePixel'] = 0,
        ['ClipsDescendants'] = true,
        ['Size'] = Dim2(1, 0, 1, 0),
    })

    local Self = setmetatable(
        { ['Viewport'] = Viewport, ['Gui'] = Overlay, ['LineParent'] = Overlay, ['Values'] = {}, ['Saved'] = {} },
        Preview
    )
    Self:Configs()
    Self['Template'], Self['TemplateRefs'] = Self:Build()
    return Self
end

function Preview:View()
    local Camera = self['Camera']
    return Camera['CFrame'], self['Viewport']['AbsoluteSize'], Camera['FieldOfView']
end

function Preview:Mouse()
    local Mouse = UserInputService:GetMouseLocation() - self['Viewport']['AbsolutePosition']
    local Gui = self['Viewport']:FindFirstAncestorOfClass('ScreenGui')
    if Gui and not Gui['IgnoreGuiInset'] then
        local Inset = Services['GuiService']:GetGuiInset()
        Mouse -= Inset
    end
    return Mouse
end

function Preview:Project(World)
    local Relative = self['CameraCFrame']:PointToObjectSpace(World)
    local Depth = -Relative['Z']
    local ViewSize = self['ViewSize']
    local X = ViewSize['X'] * 0.5 + Relative['X'] / Depth * self['PixelScale']
    local Y = ViewSize['Y'] * 0.5 - Relative['Y'] / Depth * self['PixelScale']
    return X, Y, Depth > 0 and X >= 0 and Y >= 0 and X <= ViewSize['X'] and Y <= ViewSize['Y'], Depth
end

function Preview:Data(Object)
    local Data = ESP['Data'](self, Object)
    if not Data then
        return Data
    end

    local Animated = self['Values']['Healthbar'] and self['Values']['HealthText']
    Data['HealthDirect'] = Animated
    if Animated then
        local Percent = Abs(self['Now'] % 2 - 1)
        Data['Health'] = Percent
        Data['HealthValue'] = Floor(Percent * 100)
    end

    if not self['Values']['EspFlags'] then
        return Data
    end

    for _, Name in FlagOrder do
        if Data['Flags'][Name] then
            return Data
        end
    end

    Data['Flags']['Running'] = true
    return Data
end

function Preview:SetModel(Model, Camera)
    if self['Target'] then
        self['Target']:Kill()
        self['Target'] = nil
    end

    self['Camera'] = Camera
    if Model and Camera then
        self['Target'] = PlayerObject:New(
            { ['Name'] = LocalPlayer['Name'], ['DisplayName'] = LocalPlayer['DisplayName'], ['Character'] = Model },
            self
        )
    end
end

function Preview:Step()
    local Target = self['Target']
    if not Target then
        return
    end

    self:Pack()

    local Data = self:Data(Target)
    if Data then
        Target:Render(self, Data)
    else
        Target:Hide()
    end
end

function Preview:Destroy()
    self:SetModel(nil)
    self['Template']:Destroy()
    self['Gui']:Destroy()
end

ESP:Init()

return ESP
