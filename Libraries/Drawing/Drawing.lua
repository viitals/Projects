-- // Variables
local DrawingLib = {}

local Vec2 = Vector2.new
local FromOffset = UDim2.fromOffset
local Keypoint = NumberSequenceKeypoint.new

local Floor = math.floor
local Ceil = math.ceil
local Abs = math.abs
local Min = math.min
local Max = math.max
local Sqrt = math.sqrt
local Deg = math.deg
local Atan2 = math.atan2
local Clamp = math.clamp

local White = Color3.fromRGB(255, 255, 255)
local Black = Color3.fromRGB(0, 0, 0)
local Zero = Vec2(0, 0)
local Centered = Vec2(0.5, 0.5)

-- // Helpers
local function Create(Class, Name, Props)
    local Object = Instance.new(Class)
    Object.Name = Name
    for Key, Value in Props do
        Object[Key] = Value
    end
    return Object
end

local function Merge(Base, Extra)
    local Merged = table.clone(Base)
    for Key, Value in Extra do
        Merged[Key] = Value
    end
    return Merged
end

local function ToDim(Value)
    return typeof(Value) == 'Vector2' and FromOffset(Value.X, Value.Y) or Value
end

local function ToFont(Value)
    return typeof(Value) == 'EnumItem' and Font.fromEnum(Value) or Value
end

local function ToColors(Value)
    return typeof(Value) == 'Color3' and ColorSequence.new(Value) or Value
end

local function ToFade(Value)
    return type(Value) == 'number' and NumberSequence.new(Value) or Value
end

local function GetArea(Object)
    local Size = Object.AbsoluteSize
    return Size.X > 0 and Size.Y > 0 and Size or Vec2(1000, 1000)
end

-- // Setters
local function Direct(Property, Convert)
    return function(Self, Value)
        Self['Instance'][Property] = Convert and Convert(Value) or Value
    end
end

local function Queue(Refresh)
    return function(Self)
        if Self['Held'] then
            Self['Held'][Refresh] = true
        else
            Refresh(Self)
        end
    end
end

local function Release(Self)
    local Held = Self['Held']
    Self['Held'] = false
    for Refresh in Held do
        Refresh(Self)
    end
end

local function SetParent(Self, Parent)
    Self['Instance'].Parent = type(Parent) == 'table' and Parent['Instance'] or Parent
end

local Common = {
    ['Parent'] = SetParent,
    ['Visible'] = Direct('Visible'),
    ['ZIndex'] = Direct('ZIndex'),
}

local Placed = Merge(Common, {
    ['Position'] = Direct('Position', ToDim),
    ['Size'] = Direct('Size', ToDim),
    ['AnchorPoint'] = Direct('AnchorPoint'),
    ['Rotation'] = Direct('Rotation'),
})

local CommonDefaults = { ['Visible'] = true, ['ZIndex'] = 1 }
local PlacedDefaults = Merge(CommonDefaults, {
    ['Position'] = Zero,
    ['Size'] = Zero,
    ['AnchorPoint'] = Zero,
    ['Rotation'] = 0,
})

local PaintDefaults = {
    ['Color'] = White,
    ['Transparency'] = 0,
    ['Outline'] = false,
    ['OutlineColor'] = Black,
    ['OutlineThickness'] = 1,
}

-- // Strokes
local function GetStroke(Self, Key, Props)
    if not Self[Key] then
        Self[Key] = Create('UIStroke', Self['Canvas']['Name'] or Key, Props)
        Self[Key].LineJoinMode = Self['Kind']['Join']
        Self[Key].Transparency = Self['Values']['Transparency']
        Self[Key].Parent = Self['Instance']
    end
    return Self[Key]
end

local function Widen(Width)
    return Max(Width, Min(Width, 1) * 1.5)
end

local function RefreshShape(Self)
    local Values = Self['Values']
    local Filled, Thickness, Edge = Values['Filled'] ~= false, Values['Thickness'], Values['OutlineThickness']
    if Self['Kind']['Curved'] then
        Thickness = Widen(Thickness)
        Edge = Filled and Widen(Edge) or Edge
    end

    local Object, LineStroke = Self['Instance'], Self['LineStroke']

    Object.BackgroundTransparency = Filled and Values['Transparency'] or 1

    if not Filled then
        LineStroke = GetStroke(Self, 'LineStroke', {
            ['ApplyStrokeMode'] = Enum.ApplyStrokeMode.Border,
            ['BorderStrokePosition'] = Enum.BorderStrokePosition.Outer,
            ['Color'] = Values['Color'],
        })
        LineStroke.Thickness = Thickness
    end

    if LineStroke then
        LineStroke.Enabled = not Filled
        local Gradient = (Filled and LineStroke or Object):FindFirstChildOfClass('UIGradient')
        if Gradient then
            Gradient.Parent = Filled and Object or LineStroke
        end
    end

    if Values['Outline'] then
        local OutlineStroke = GetStroke(Self, 'OutlineStroke', {
            ['ApplyStrokeMode'] = Enum.ApplyStrokeMode.Border,
            ['BorderStrokePosition'] = Enum.BorderStrokePosition.Outer,
            ['Color'] = Values['OutlineColor'],
            ['ZIndex'] = 0,
        })
        OutlineStroke.BorderOffset = UDim.new(0, Filled and 0 or -Edge)
        OutlineStroke.Thickness = Filled and Edge or Thickness + Edge * 2
    end

    if Self['OutlineStroke'] then
        Self['OutlineStroke'].Enabled = Values['Outline']
    end
end

local function RefreshTextStroke(Self)
    local Values = Self['Values']
    if Values['Outline'] then
        GetStroke(Self, 'OutlineStroke', { ['Color'] = Values['OutlineColor'] }).Thickness = Values['OutlineThickness']
    end

    if Self['OutlineStroke'] then
        Self['OutlineStroke'].Enabled = Values['Outline']
    end
end

local function SetOutlineColor(Self, Color)
    if Self['OutlineStroke'] then
        Self['OutlineStroke'].Color = Color
    end
end

local function SetOutlineTransparency(Self, Transparency)
    if Self['OutlineStroke'] then
        Self['OutlineStroke'].Transparency = Transparency
    end
end

local Shape = {
    ['Color'] = function(Self, Color)
        Self['Instance'].BackgroundColor3 = Color
        if Self['LineStroke'] then
            Self['LineStroke'].Color = Color
        end
    end,
    ['Transparency'] = function(Self, Transparency)
        if Self['Values']['Filled'] ~= false then
            Self['Instance'].BackgroundTransparency = Transparency
        end
        if Self['LineStroke'] then
            Self['LineStroke'].Transparency = Transparency
        end
        SetOutlineTransparency(Self, Transparency)
    end,
    ['OutlineColor'] = SetOutlineColor,
    ['Outline'] = Queue(RefreshShape),
    ['OutlineThickness'] = Queue(RefreshShape),
}

local Fillable = Merge(Shape, {
    ['Filled'] = Queue(RefreshShape),
    ['Thickness'] = Queue(RefreshShape),
})

local FillableDefaults = Merge(PaintDefaults, { ['Filled'] = true, ['Thickness'] = 1 })

-- // Lines
local function RefreshLine(Self)
    local Values, Object = Self['Values'], Self['Instance']
    local From, To, Thickness = Values['From'], Values['To'], Values['Thickness']
    local DX, DY = To.X - From.X, To.Y - From.Y
    local CX, CY = (From.X + To.X) * 0.5 + 0.5, (From.Y + To.Y) * 0.5 + 0.5

    if Min(Abs(DX), Abs(DY)) <= 0.5 then
        local Half = Floor(Thickness / 2)
        local Long = Floor(Max(Abs(DX), Abs(DY)) + 0.5)
        local Steep = Abs(DY) >= Abs(DX)
        Object.AnchorPoint = Zero
        Object.Rotation = 0
        Object.Position = Steep and FromOffset(Floor(CX) - Half, Floor(CY - Long * 0.5) - Half)
            or FromOffset(Floor(CX - Long * 0.5) - Half, Floor(CY) - Half)
        Object.Size = Steep and FromOffset(Thickness, Long + 1 + Half * 2)
            or FromOffset(Long + 1 + Half * 2, Thickness)
        return
    end

    local Holder = Values['Parent'] ~= Self['Canvas'] and Object.Parent
    local Area = Holder and Holder:IsA('GuiBase2d') and GetArea(Holder) or Self['Canvas']['Area']
    local Extra = Values['Outline'] and 0 or 0.6
    local Length = Sqrt(DX * DX + DY * DY) + Thickness - Extra
    local High = Max(Thickness - Extra, 0)

    Object.AnchorPoint = Centered
    Object.Position = UDim2.new(CX % 1 / Area.X, Floor(CX), CY % 1 / Area.Y, Floor(CY))
    Object.Size = UDim2.new(Length % 1 / Area.X, Floor(Length), High % 1 / Area.Y, Floor(High))
    Object.Rotation = Deg(Atan2(DY, DX))
end

local function RefreshLineOutline(Self)
    RefreshShape(Self)
    RefreshLine(Self)
end

-- // Text
local function RefreshText(Self)
    local Values, Label = Self['Values'], Self['Instance']
    local Size, Anchor = Values['Size'], Values['AnchorPoint']

    if Size then
        Label.Size = ToDim(Size)
        Label.AnchorPoint = Anchor
        return
    end

    if not Self['Fitted'] then
        Self['Fitted'] = true
        Label:GetPropertyChangedSignal('TextBounds'):Connect(function()
            if not Self['Values']['Size'] then
                RefreshText(Self)
            end
        end)
    end

    local Bounds = Label.TextBounds
    local Wide, High = Floor(Bounds.X + 0.5), Floor(Bounds.Y + 0.5)
    Label.Size = FromOffset(Wide, High)
    Label.AnchorPoint =
        Vec2(Wide > 0 and Floor(Wide * Anchor.X) / Wide or 0, High > 0 and Floor(High * Anchor.Y) / High or 0)
end

local function Fitting(Property, Convert)
    local Set, Fit = Direct(Property, Convert), Queue(RefreshText)
    return function(Self, Value)
        Set(Self, Value)
        if not Self['Values']['Size'] then
            Fit(Self)
        end
    end
end

-- // Triangles
local function BuildTriangle(Self)
    local Name, Halves = Self['Canvas']['Name'], {}
    for Index = 1, 2 do
        local Frame = Create('Frame', Name or 'Half', {
            ['BackgroundColor3'] = White,
            ['BorderSizePixel'] = 0,
            ['Parent'] = Self['Instance'],
        })
        Halves[Index] = { ['Frame'] = Frame, ['Cut'] = Create('UIGradient', Name or 'Cut', { ['Parent'] = Frame }) }
    end
    rawset(Self, 'Halves', Halves)
end

local function EachHalf(Property)
    return function(Self, Value)
        for _, Half in Self['Halves'] do
            Half['Frame'][Property] = Value
        end
    end
end

local function RefreshHalf(Half, Start, Along, Left, Wide, High, Corner, NormalX, NormalY)
    local Frame = Half['Frame']
    Frame.Visible = Abs(NormalX) > 0.01 and NormalY > 0.01
    if not Frame.Visible then
        return
    end

    local Center = Left + Wide * 0.5
    local Span = Abs(NormalX) * Wide + Abs(NormalY) * High
    local Edge = 0.5 + ((Corner - Center) * NormalX - High * 0.5 * NormalY) / Span
    local Soft = 0.5 * Sqrt(NormalX * NormalX + NormalY * NormalY) / Span
    local From = Clamp(Edge - Soft, 0.001, 0.997)
    local To = Clamp(Edge + Soft, From + 0.001, 0.999)

    local Middle = Start + Along * Center + Vec2(Along.Y, -Along.X) * (High * 0.5)
    local PX, PY = Floor(Middle.X), Floor(Middle.Y)
    Frame.Position = FromOffset(PX, PY)
    Frame.Size = FromOffset(Wide, High)
    Frame.AnchorPoint = Vec2(0.5 - (Middle.X - PX) / Wide, 0.5 - (Middle.Y - PY) / High)
    Frame.Rotation = Deg(Atan2(Along.Y, Along.X))
    Half['Cut'].Rotation = Deg(Atan2(-NormalY, NormalX))
    Half['Cut'].Transparency =
        NumberSequence.new({ Keypoint(0, 0), Keypoint(From, 0), Keypoint(To, 1), Keypoint(1, 1) })
end

local function RefreshTriangle(Self)
    local Values, Halves = Self['Values'], Self['Halves']
    local PointA, PointB, PointC = Values['PointA'], Values['PointB'], Values['PointC']
    local SideA, SideB, SideC = (PointB - PointA).Magnitude, (PointC - PointB).Magnitude, (PointA - PointC).Magnitude

    if SideB >= SideA and SideB >= SideC then
        PointA, PointB, PointC = PointB, PointC, PointA
    elseif SideC >= SideA then
        PointA, PointB, PointC = PointC, PointA, PointB
    end

    if (PointB - PointA):Cross(PointC - PointA) > 0 then
        PointA, PointB = PointB, PointA
    end

    local Length = Max((PointB - PointA).Magnitude, 0.001)
    local Along = (PointB - PointA) / Length
    local Apex = (PointC - PointA):Dot(Along)
    local High = (PointC - PointA):Dot(Vec2(Along.Y, -Along.X))
    local Tall, Rest = Ceil(High), Ceil(Length - Apex)
    RefreshHalf(Halves[1], PointA, Along, 0, Ceil(Min(Apex + 1, Length)), Tall, 0, -High, Apex)
    RefreshHalf(Halves[2], PointA, Along, Length - Rest, Rest, Tall, Length, High, Length - Apex)
end

-- // Kinds
local Kinds = {
    ['Line'] = {
        ['Class'] = 'Frame',
        ['Join'] = Enum.LineJoinMode.Miter,
        ['Base'] = { ['BackgroundColor3'] = White, ['BorderSizePixel'] = 0 },
        ['Refresh'] = { [RefreshLine] = true, [RefreshShape] = true },
        ['Defaults'] = Merge(Merge(CommonDefaults, PaintDefaults), {
            ['From'] = Zero,
            ['To'] = Zero,
            ['Thickness'] = 1,
        }),
        ['Setters'] = Merge(Merge(Common, Shape), {
            ['From'] = Queue(RefreshLine),
            ['To'] = Queue(RefreshLine),
            ['Thickness'] = Queue(RefreshLine),
            ['Outline'] = Queue(RefreshLineOutline),
        }),
    },
    ['Square'] = {
        ['Class'] = 'Frame',
        ['Join'] = Enum.LineJoinMode.Miter,
        ['Base'] = { ['BackgroundColor3'] = White, ['BorderSizePixel'] = 0, ['Size'] = FromOffset(0, 0) },
        ['Refresh'] = { [RefreshShape] = true },
        ['Defaults'] = Merge(PlacedDefaults, FillableDefaults),
        ['Setters'] = Merge(Placed, Fillable),
    },
    ['Circle'] = {
        ['Class'] = 'Frame',
        ['Curved'] = true,
        ['Join'] = Enum.LineJoinMode.Round,
        ['Base'] = { ['AnchorPoint'] = Vec2(0.5, 0.5), ['BackgroundColor3'] = White, ['BorderSizePixel'] = 0 },
        ['Build'] = function(Self)
            Create('UICorner', Self['Canvas']['Name'] or 'Corner', {
                ['CornerRadius'] = UDim.new(1, 0),
                ['Parent'] = Self['Instance'],
            })
        end,
        ['Refresh'] = { [RefreshShape] = true },
        ['Defaults'] = Merge(Merge(CommonDefaults, FillableDefaults), { ['Position'] = Zero, ['Radius'] = 0 }),
        ['Setters'] = Merge(Merge(Common, Fillable), {
            ['Position'] = Placed['Position'],
            ['Radius'] = Direct('Size', function(Radius)
                return FromOffset(Radius * 2, Radius * 2)
            end),
        }),
    },
    ['Triangle'] = {
        ['Class'] = 'Frame',
        ['Base'] = { ['BackgroundTransparency'] = 1, ['BorderSizePixel'] = 0, ['Size'] = UDim2.fromScale(1, 1) },
        ['Build'] = BuildTriangle,
        ['Refresh'] = { [RefreshTriangle] = true },
        ['Defaults'] = Merge(CommonDefaults, {
            ['PointA'] = Zero,
            ['PointB'] = Zero,
            ['PointC'] = Zero,
            ['Color'] = White,
            ['Transparency'] = 0,
        }),
        ['Setters'] = Merge(Common, {
            ['PointA'] = Queue(RefreshTriangle),
            ['PointB'] = Queue(RefreshTriangle),
            ['PointC'] = Queue(RefreshTriangle),
            ['Color'] = EachHalf('BackgroundColor3'),
            ['Transparency'] = EachHalf('BackgroundTransparency'),
        }),
    },
    ['Text'] = {
        ['Class'] = 'TextLabel',
        ['Join'] = Enum.LineJoinMode.Miter,
        ['Base'] = {
            ['BackgroundTransparency'] = 1,
            ['FontFace'] = Font.fromEnum(Enum.Font.SourceSans),
            ['Text'] = '',
            ['TextColor3'] = White,
            ['TextSize'] = 14,
            ['TextXAlignment'] = Enum.TextXAlignment.Left,
        },
        ['Refresh'] = { [RefreshText] = true, [RefreshTextStroke] = true },
        ['Defaults'] = Merge(Merge(CommonDefaults, PaintDefaults), {
            ['Position'] = Zero,
            ['AnchorPoint'] = Zero,
            ['Rotation'] = 0,
            ['Text'] = '',
            ['TextSize'] = 14,
            ['Font'] = Font.fromEnum(Enum.Font.SourceSans),
            ['Alignment'] = 'Left',
        }),
        ['Setters'] = Merge(Placed, {
            ['Size'] = Queue(RefreshText),
            ['AnchorPoint'] = Queue(RefreshText),
            ['Text'] = Fitting('Text'),
            ['TextSize'] = Fitting('TextSize'),
            ['Font'] = Fitting('FontFace', ToFont),
            ['Alignment'] = Direct('TextXAlignment'),
            ['Color'] = Direct('TextColor3'),
            ['Transparency'] = function(Self, Transparency)
                Self['Instance'].TextTransparency = Transparency
                SetOutlineTransparency(Self, Transparency)
            end,
            ['OutlineColor'] = SetOutlineColor,
            ['Outline'] = Queue(RefreshTextStroke),
            ['OutlineThickness'] = Queue(RefreshTextStroke),
        }),
    },
    ['Image'] = {
        ['Class'] = 'ImageLabel',
        ['Base'] = { ['BackgroundTransparency'] = 1, ['Size'] = FromOffset(0, 0) },
        ['Refresh'] = {},
        ['Defaults'] = Merge(PlacedDefaults, { ['Image'] = '', ['Color'] = White, ['Transparency'] = 0 }),
        ['Setters'] = Merge(Placed, {
            ['Image'] = Direct('Image'),
            ['Color'] = Direct('ImageColor3'),
            ['Transparency'] = Direct('ImageTransparency'),
        }),
    },
    ['Gradient'] = {
        ['Class'] = 'UIGradient',
        ['Base'] = {},
        ['Refresh'] = {},
        ['Defaults'] = {
            ['Visible'] = true,
            ['Color'] = White,
            ['Transparency'] = 0,
            ['Rotation'] = 0,
            ['Offset'] = Zero,
        },
        ['Setters'] = {
            ['Parent'] = function(Self, Parent)
                local Unfilled = type(Parent) == 'table' and Parent['Filled'] == false
                SetParent(Self, Unfilled and Parent['LineStroke'] or Parent)
            end,
            ['Visible'] = Direct('Enabled'),
            ['Color'] = Direct('Color', ToColors),
            ['Transparency'] = Direct('Transparency', ToFade),
            ['Rotation'] = Direct('Rotation'),
            ['Offset'] = Direct('Offset'),
        },
    },
    ['Group'] = {
        ['Class'] = 'Frame',
        ['Base'] = { ['BackgroundTransparency'] = 1, ['BorderSizePixel'] = 0, ['Size'] = UDim2.fromScale(1, 1) },
        ['Refresh'] = {},
        ['Defaults'] = Merge(PlacedDefaults, { ['Size'] = UDim2.fromScale(1, 1) }),
        ['Setters'] = Placed,
    },
}

-- // Objects
local Methods = {}

function Methods:Set(Props)
    self['Held'] = {}
    for Key, Value in Props do
        self[Key] = Value
    end
    Release(self)
end

function Methods:Destroy()
    self['Instance']:Destroy()
end

Methods.Remove = Methods.Destroy

for Name, Kind in Kinds do
    local Setters = Kind['Setters']
    Kind['Name'] = Name
    Kind['Defaults'] = { ['__index'] = Kind['Defaults'] }
    Kind['Meta'] = {
        ['__index'] = function(Self, Key)
            local Value = Self['Values'][Key]
            if Value == nil then
                return Methods[Key]
            end
            return Value
        end,
        ['__newindex'] = function(Self, Key, Value)
            local Values, Setter = Self['Values'], Setters[Key]
            if not Setter then
                error(`{Key} is not a property of {Name}`, 2)
            end

            if Values[Key] ~= Value then
                Values[Key] = Value
                Setter(Self, Value)
            end
        end,
    }
end

-- // Canvas
local Canvas = {}
Canvas.__index = Canvas

for Name, Kind in Kinds do
    Canvas[Name] = function(self, Props)
        local Parent = Props['Parent'] or self
        local Object = setmetatable({
            ['Kind'] = Kind,
            ['Canvas'] = self,
            ['Instance'] = Create(Kind['Class'], self['Name'] or Name, Kind['Base']),
            ['Values'] = setmetatable({ ['Parent'] = Parent }, Kind['Defaults']),
            ['Held'] = table.clone(Kind['Refresh']),
            ['LineStroke'] = false,
            ['OutlineStroke'] = false,
            ['Fitted'] = false,
        }, Kind['Meta'])

        if Kind['Build'] then
            Kind['Build'](Object)
        end

        for Key, Value in Props do
            Object[Key] = Value
        end

        Kind['Setters']['Parent'](Object, Parent)
        Release(Object)
        return Object
    end
end

function Canvas:Clear()
    self['Instance']:ClearAllChildren()
end

function Canvas:Destroy()
    self['Instance']:Destroy()
end

-- // Core
function DrawingLib.new(Options)
    Options = Options or {}
    local Parent = Options['Parent'] or gethui and gethui() or game:GetService('CoreGui')
    local Name = Options['Name']
    local Object

    if Parent:IsA('GuiObject') then
        Object = Create('Frame', Name or 'Drawing', {
            ['BackgroundTransparency'] = 1,
            ['BorderSizePixel'] = 0,
            ['ClipsDescendants'] = true,
            ['Size'] = UDim2.fromScale(1, 1),
        })
    else
        Object = Create('ScreenGui', Name or 'Drawing', {
            ['DisplayOrder'] = Options['DisplayOrder'] or 0,
            ['IgnoreGuiInset'] = Options['IgnoreGuiInset'] ~= false,
            ['ResetOnSpawn'] = false,
            ['ZIndexBehavior'] = Enum.ZIndexBehavior.Sibling,
        })
    end

    Object.Parent = Parent
    local Self = setmetatable({ ['Name'] = Name, ['Instance'] = Object, ['Area'] = GetArea(Object) }, Canvas)
    Object:GetPropertyChangedSignal('AbsoluteSize'):Connect(function()
        Self['Area'] = GetArea(Object)
    end)
    return Self
end

-- // Return
return DrawingLib
