if not game:IsLoaded() then
    repeat
        task['wait']()
    until game:IsLoaded()
end

local Env = getgenv()

if Env['SaveInstancer'] and type(Env['SaveInstancer']['Unload']) == 'function' then
    pcall(Env['SaveInstancer']['Unload'])
end

Env['SaveInstancer'] = {
    ['Enabled'] = true,
    ['Workers'] = 3,
    ['PollInterval'] = 1,
    ['RetryDelay'] = 30,
    ['Modules'] = true,
    ['ClientScripts'] = true,
    ['Core'] = false,

    ['State'] = {
        ['Running'] = true,
        ['Queue'] = {},
        ['Head'] = 1,
        ['Tail'] = 0,
        ['Queued'] = setmetatable({}, { ['__mode'] = 'k' }),
        ['Busy'] = setmetatable({}, { ['__mode'] = 'k' }),
        ['Saved'] = setmetatable({}, { ['__mode'] = 'k' }),
        ['Retry'] = setmetatable({}, { ['__mode'] = 'k' }),
        ['PathById'] = {},
        ['PathOf'] = {},
        ['UsedPaths'] = {},
        ['Connection'] = nil,
    },
}

local Config = Env['SaveInstancer']
local State = Config['State']

Config['Workers'] = math['clamp'](math['floor'](tonumber(Config['Workers']) or 3), 1, 8)
Config['PollInterval'] = math['clamp'](tonumber(Config['PollInterval']) or 1, 0.25, 30)
Config['RetryDelay'] = math['max'](1, tonumber(Config['RetryDelay']) or 30)

local Reserved = { ['CON'] = true, ['PRN'] = true, ['AUX'] = true, ['NUL'] = true }
for _, Prefix in { 'COM', 'LPT' } do
    for Index = 1, 9 do
        Reserved[Prefix .. Index] = true
    end
end

-- // Names
local function SafeName(Value)
    local Clean = tostring(Value or ''):gsub('[%z\1-\31<>:"/\\|%?%*]', '_'):gsub('[%. ]+$', '')
    if Clean == '' then
        Clean = '_unnamed'
    end
    if Reserved[Clean:upper()] then
        Clean = '_' .. Clean
    end
    if #Clean > 80 then
        Clean = Clean:sub(1, 80)
    end
    return Clean
end

local function InstancePath(Item)
    if typeof(Item) ~= 'Instance' then
        return nil
    end
    if Item == game then
        return 'game'
    end
    local Parts = {}
    local Current = Item
    local Rooted = false
    while Current do
        if Current == game then
            Rooted = true
            break
        end
        local Ok, Name = pcall(function()
            return Current['Name']
        end)
        local Piece = Ok and tostring(Name) or '?'
        Piece = Piece:gsub('[%c]', '?')
        table['insert'](Parts, 1, Piece)
        Current = Current['Parent']
    end
    if Rooted then
        return 'game.' .. table['concat'](Parts, '.')
    end
    return '[nil].' .. table['concat'](Parts, '.')
end

local function FullName(Item)
    local Ok, Value = pcall(Item['GetFullName'], Item)
    if Ok then
        return Value
    end
    return '[nil]/' .. tostring(Item)
end

-- // Folders
local function MakeFolders(Path)
    local Current = ''
    for Part in Path:gmatch('[^/]+') do
        Current = Current == '' and Part or Current .. '/' .. Part
        if not isfolder(Current) then
            makefolder(Current)
        end
    end
end

-- // Root
local function GetGameName()
    local Name = game['Name']
    pcall(function()
        Name = game:GetService('MarketplaceService'):GetProductInfo(game['PlaceId'])['Name'] or Name
    end)
    return Name
end

local function GameFolder()
    local Ok, Name = pcall(GetGameName)
    if not Ok or type(Name) ~= 'string' or Name == '' or Name == 'Game' then
        return tostring(game['PlaceId']) .. '_Decompiled'
    end
    return SafeName(Name) .. '_' .. tostring(game['PlaceId']) .. '_Decompiled'
end

local Root = tostring(game['PlaceId']) .. '_Decompiled'
local Scripts = Root .. '/Scripts'

-- // Filters
local function IsCollectable(Item)
    if typeof(Item) ~= 'Instance' then
        return false
    end
    if Item:IsA('LocalScript') then
        return true
    end
    if Config['Modules'] and Item:IsA('ModuleScript') then
        return true
    end
    if Config['ClientScripts'] and Item:IsA('Script') then
        local Ok, Context = pcall(function()
            return Item['RunContext']
        end)
        return Ok and Context == Enum['RunContext']['Client']
    end
    return false
end

local function IsCore(Item)
    if Config['Core'] then
        return false
    end
    local Path = FullName(Item)
    return Path:match('^CoreGui%.') ~= nil
        or Path:match('^CorePackages%.') ~= nil
        or Path:match('^RobloxReplicatedStorage%.') ~= nil
end

-- // Hash
local function Fingerprint(Item)
    if type(getscripthash) == 'function' then
        local Ok, Value = pcall(getscripthash, Item)
        if Ok and type(Value) == 'string' and Value ~= '' then
            return Value
        end
    end
    return nil
end

-- // Output path
local function Target(Item)
    local Ok, Id = pcall(Item['GetDebugId'], Item, 16)
    Id = (Ok and type(Id) == 'string' and Id ~= '') and Id or nil

    if Id and State['PathById'][Id] then
        return State['PathById'][Id]
    end
    if State['PathOf'][Item] then
        return State['PathOf'][Item]
    end

    local Parts = {}
    local Parent = Item['Parent']
    local Rooted = false

    while Parent do
        if Parent == game then
            Rooted = true
            break
        end
        table['insert'](Parts, 1, SafeName(Parent['Name']))
        Parent = Parent['Parent']
    end

    if not Rooted then
        table['insert'](Parts, 1, '_nil')
    end
    if #Parts == 0 then
        Parts[1] = '_root'
    end

    local Folder = Scripts .. '/' .. table['concat'](Parts, '/')
    MakeFolders(Folder)

    local Base = Folder .. '/' .. SafeName(Item['Name'])
    local Path = Base .. '.lua'
    local Count = 1
    while State['UsedPaths'][Path:lower()] do
        Count = Count + 1
        Path = Base .. ' (' .. Count .. ').lua'
    end

    State['UsedPaths'][Path:lower()] = true
    if Id then
        State['PathById'][Id] = Path
    else
        State['PathOf'][Item] = Path
    end
    return Path
end

-- // Header
local function Header(Item, Hash)
    local Lines = {
        '-- ' .. FullName(Item),
        '-- ClassName: ' .. tostring(Item['ClassName']),
        '-- ScriptHash: ' .. (Hash or 'unavailable'),
        '-- PlaceVersion: ' .. tostring(game['PlaceVersion']),
    }
    return table['concat'](Lines, '\n') .. '\n\n'
end

-- // Queue
local function Enqueue(Item)
    if not State['Running'] or not Config['Enabled'] then
        return
    end
    if not IsCollectable(Item) then
        return
    end
    if State['Saved'][Item] or State['Queued'][Item] or State['Busy'][Item] then
        return
    end
    if State['Retry'][Item] and os['clock']() < State['Retry'][Item] then
        return
    end
    if IsCore(Item) then
        return
    end

    State['Tail'] = State['Tail'] + 1
    State['Queue'][State['Tail']] = { ['Item'] = Item, ['Hash'] = Fingerprint(Item) }
    State['Queued'][Item] = true
end

local function AddList(List)
    if type(List) ~= 'table' then
        return
    end
    for _, Item in List do
        Enqueue(Item)
    end
end

local function Scan(Callback)
    local Ok, Value = pcall(Callback)
    if Ok then
        AddList(Value)
    end
end

-- // Live sources
local function Rescan()
    if type(getnilinstances) == 'function' then
        Scan(getnilinstances)
    end
    if type(getscripts) == 'function' then
        Scan(getscripts)
    end
    if type(getrunningscripts) == 'function' then
        Scan(getrunningscripts)
    end
    if type(getloadedmodules) == 'function' then
        Scan(getloadedmodules)
    end
    if type(getactorthreads) == 'function' and type(getscriptfromthread) == 'function' then
        Scan(function()
            local Found = {}
            for _, Thread in getactorthreads() do
                local Ok, Item = pcall(getscriptfromthread, Thread)
                if Ok and Item then
                    Found[#Found + 1] = Item
                end
            end
            return Found
        end)
    end
end

-- // Full snapshot
local function Snapshot()
    Scan(function()
        return game:GetDescendants()
    end)
    if type(getinstances) == 'function' then
        Scan(getinstances)
    end
    Rescan()
end

-- // Queue pop
local function Pop()
    if State['Head'] > State['Tail'] then
        return nil
    end
    local Entry = State['Queue'][State['Head']]
    State['Queue'][State['Head']] = nil
    State['Head'] = State['Head'] + 1
    if State['Head'] > State['Tail'] then
        State['Queue'] = {}
        State['Head'] = 1
        State['Tail'] = 0
    end
    return Entry
end

-- // Save
local function Save(Entry)
    local Item = Entry['Item']
    State['Busy'][Item] = true
    State['Queued'][Item] = nil

    if not State['Running'] or not IsCollectable(Item) then
        State['Busy'][Item] = nil
        return
    end

    local Path = Target(Item)
    local Ok, Source = pcall(decompile, Item)

    if Ok and type(Source) == 'string' and Source ~= '' then
        local Wrote = pcall(writefile, Path, Header(Item, Entry['Hash']) .. Source)
        if Wrote then
            State['Saved'][Item] = true
            State['Retry'][Item] = nil
            State['Busy'][Item] = nil
            return
        end
    end

    State['Retry'][Item] = os['clock']() + Config['RetryDelay']
    State['Busy'][Item] = nil
end

local function Worker()
    while State['Running'] do
        local Entry = Pop()
        if not Entry then
            task['wait'](0.05)
            continue
        end

        local Ok = pcall(Save, Entry)
        if not Ok then
            State['Queued'][Entry['Item']] = nil
            State['Busy'][Entry['Item']] = nil
            State['Retry'][Entry['Item']] = os['clock']() + Config['RetryDelay']
        end
    end
end

-- // Summary formatting
local function FormatNumber(Number)
    if Number ~= Number then
        return 'nan'
    end
    if Number == math['huge'] then
        return 'inf'
    end
    if Number == -math['huge'] then
        return '-inf'
    end
    if Number == math['floor'](Number) and math['abs'](Number) < 1e15 then
        return tostring(math['floor'](Number))
    end
    return string['format']('%.4g', Number)
end

local function FormatValue(Value)
    local Type = typeof(Value)
    if Type == 'Instance' then
        return InstancePath(Value) or '[detached]'
    end
    if Type == 'string' then
        local Text = Value:gsub('[\r\n\t]', ' ')
        if #Text > 200 then
            Text = Text:sub(1, 200) .. '...'
        end
        return Text
    end
    if Type == 'number' then
        return FormatNumber(Value)
    end
    if Type == 'boolean' then
        return tostring(Value)
    end
    if Type == 'nil' then
        return 'nil'
    end
    if Type == 'Vector3' then
        return string['format']('(%.3g, %.3g, %.3g)', Value['X'], Value['Y'], Value['Z'])
    end
    if Type == 'Vector2' then
        return string['format']('(%.3g, %.3g)', Value['X'], Value['Y'])
    end
    if Type == 'CFrame' then
        local Position = Value['Position']
        return string['format']('pos(%.3g, %.3g, %.3g)', Position['X'], Position['Y'], Position['Z'])
    end
    if Type == 'Color3' then
        return string['format'](
            'rgb(%d, %d, %d)',
            math['floor'](Value['R'] * 255 + 0.5),
            math['floor'](Value['G'] * 255 + 0.5),
            math['floor'](Value['B'] * 255 + 0.5)
        )
    end
    if Type == 'UDim' then
        return string['format']('%.3g, %d', Value['Scale'], Value['Offset'])
    end
    if Type == 'UDim2' then
        return string['format'](
            '{%.3g, %d}, {%.3g, %d}',
            Value['X']['Scale'],
            Value['X']['Offset'],
            Value['Y']['Scale'],
            Value['Y']['Offset']
        )
    end
    if Type == 'BrickColor' then
        return Value['Name']
    end
    if Type == 'EnumItem' then
        return tostring(Value)
    end
    if Type == 'NumberRange' then
        return string['format']('%.3g..%.3g', Value['Min'], Value['Max'])
    end
    if Type == 'Rect' then
        return string['format'](
            '(%.3g,%.3g)-(%.3g,%.3g)',
            Value['Min']['X'],
            Value['Min']['Y'],
            Value['Max']['X'],
            Value['Max']['Y']
        )
    end
    return tostring(Value)
end

-- // Class property map
local ClassProperties = {
    ['Model'] = { 'PrimaryPart' },
    ['BasePart'] = { 'Size', 'Anchored', 'CanCollide', 'Massless', 'Material', 'Transparency' },
    ['Humanoid'] = {
        'WalkSpeed',
        'JumpPower',
        'JumpHeight',
        'MaxHealth',
        'Health',
        'HipHeight',
        'MaxSlopeAngle',
        'RigType',
        'DisplayName',
        'AutoRotate',
    },
    ['Tool'] = { 'RequiresHandle', 'CanBeDropped', 'ManualActivationOnly', 'ToolTip', 'Enabled' },
    ['Animation'] = { 'AnimationId' },
    ['Sound'] = { 'SoundId', 'Volume', 'Looped', 'PlaybackSpeed' },
    ['Attachment'] = { 'Position', 'Orientation', 'Visible' },
    ['Motor6D'] = { 'Part0', 'Part1' },
    ['Weld'] = { 'Part0', 'Part1' },
    ['WeldConstraint'] = { 'Part0', 'Part1' },
    ['ClickDetector'] = { 'MaxActivationDistance', 'CursorIcon' },
    ['ProximityPrompt'] = {
        'ActionText',
        'ObjectText',
        'HoldDuration',
        'MaxActivationDistance',
        'RequiresLineOfSight',
        'KeyboardKeyCode',
    },
    ['ParticleEmitter'] = { 'Rate', 'Enabled', 'Lifetime', 'Speed', 'Texture' },
    ['Beam'] = { 'Attachment0', 'Attachment1', 'Width0', 'Width1', 'Enabled' },
    ['Trail'] = { 'Attachment0', 'Attachment1', 'Lifetime', 'Enabled' },
    ['Fire'] = { 'Size', 'Heat', 'Enabled' },
    ['Constraint'] = { 'Attachment0', 'Attachment1', 'Enabled' },
    ['HumanoidDescription'] = { 'HeadColor', 'Face', 'Shirt', 'Pants', 'GraphicTShirt' },
    ['Team'] = { 'TeamColor', 'AutoAssignable' },
    ['Player'] = { 'UserId', 'DisplayName', 'TeamColor', 'AccountAge' },
    ['Accessory'] = { 'AccessoryType' },
    ['Decal'] = { 'Texture', 'Face' },
    ['Texture'] = { 'Texture', 'Face', 'StudsPerTileU', 'StudsPerTileV' },
    ['SurfaceAppearance'] = { 'ColorMap', 'NormalMap', 'RoughnessMap', 'MetalnessMap' },
    ['SpecialMesh'] = { 'MeshId', 'TextureId', 'MeshType', 'Scale' },
    ['MeshPart'] = { 'MeshId', 'TextureID' },
    ['IntValue'] = { 'Value' },
    ['NumberValue'] = { 'Value' },
    ['StringValue'] = { 'Value' },
    ['BoolValue'] = { 'Value' },
    ['ObjectValue'] = { 'Value' },
    ['CFrameValue'] = { 'Value' },
    ['Vector3Value'] = { 'Value' },
    ['Color3Value'] = { 'Value' },
    ['BrickColorValue'] = { 'Value' },
    ['RayValue'] = { 'Value' },
}

local Include = {
    'Humanoid',
    'HumanoidDescription',
    'Tool',
    'Animation',
    'Sound',
    'Attachment',
    'Motor6D',
    'Weld',
    'WeldConstraint',
    'ProximityPrompt',
    'ClickDetector',
    'RemoteEvent',
    'RemoteFunction',
    'UnreliableRemoteEvent',
    'BindableEvent',
    'BindableFunction',
    'ParticleEmitter',
    'Beam',
    'Trail',
    'Fire',
    'Constraint',
    'ValueBase',
    'Team',
    'Player',
    'Accessory',
    'SurfaceAppearance',
    'SpecialMesh',
}

local function InCharacter(Item)
    local Parent = Item['Parent']
    while Parent and Parent ~= game do
        local Ok, Humanoid = pcall(Parent['FindFirstChildOfClass'], Parent, 'Humanoid')
        if Ok and Humanoid then
            return true
        end
        local IsToolOk, IsTool = pcall(Parent['IsA'], Parent, 'Tool')
        if IsToolOk and IsTool then
            return true
        end
        Parent = Parent['Parent']
    end
    return false
end

local function ShouldSummarize(Item)
    if typeof(Item) ~= 'Instance' then
        return false
    end

    local AttributesOk, Attributes = pcall(Item['GetAttributes'], Item)
    if AttributesOk and type(Attributes) == 'table' and next(Attributes) then
        return true
    end

    for _, ClassName in Include do
        local Ok, IsClass = pcall(Item['IsA'], Item, ClassName)
        if Ok and IsClass then
            return true
        end
    end

    local PartOk, IsPart = pcall(Item['IsA'], Item, 'BasePart')
    if PartOk and IsPart and InCharacter(Item) then
        return true
    end

    local ModelOk, IsModel = pcall(Item['IsA'], Item, 'Model')
    if ModelOk and IsModel then
        local HumanoidOk, Humanoid = pcall(Item['FindFirstChildOfClass'], Item, 'Humanoid')
        if HumanoidOk and Humanoid then
            return true
        end
    end

    return false
end

local function GetProperties(Item)
    local Properties = {}
    for ClassName, PropList in ClassProperties do
        local Ok, IsClass = pcall(Item['IsA'], Item, ClassName)
        if Ok and IsClass then
            for _, PropName in PropList do
                if Properties[PropName] == nil then
                    local ReadOk, Value = pcall(function()
                        return Item[PropName]
                    end)
                    if ReadOk and Value ~= nil then
                        Properties[PropName] = Value
                    end
                end
            end
        end
    end
    return Properties
end

local function BuildEntry(Item)
    local Ok, Result = pcall(function()
        local Path = InstancePath(Item) or '[detached]'
        local Class = Item['ClassName']

        local Properties = GetProperties(Item)
        local Attributes = {}
        local AttributesOk, GameAttributes = pcall(Item['GetAttributes'], Item)
        if AttributesOk and type(GameAttributes) == 'table' then
            for Key, Value in GameAttributes do
                Attributes[Key] = Value
            end
        end

        local Lines = {}
        Lines[#Lines + 1] = '-- ' .. Path
        Lines[#Lines + 1] = '--   ClassName: ' .. Class

        for Key, Value in Properties do
            Lines[#Lines + 1] = '--   ' .. Key .. ': ' .. FormatValue(Value)
        end

        for Key, Value in Attributes do
            Lines[#Lines + 1] = '--   @' .. tostring(Key):gsub('[%c]', '?') .. ': ' .. FormatValue(Value)
        end

        return table['concat'](Lines, '\n')
    end)

    if Ok then
        return Result
    end
    return nil
end

local function Summarize()
    local Items = {}
    local Seen = {}

    local function Try(Callback)
        local Ok, List = pcall(Callback)
        if not Ok or type(List) ~= 'table' then
            return
        end
        for _, Item in List do
            if typeof(Item) == 'Instance' and not Seen[Item] then
                Seen[Item] = true
                local WantOk, Want = pcall(ShouldSummarize, Item)
                if WantOk and Want then
                    Items[#Items + 1] = Item
                end
            end
        end
    end

    Try(function()
        return game:GetDescendants()
    end)
    if type(getnilinstances) == 'function' then
        Try(getnilinstances)
    end

    local Lines = {
        '-- SaveInstancer Summary',
        '-- Game: ' .. tostring(game['Name']),
        '-- PlaceId: ' .. tostring(game['PlaceId']),
        '-- PlaceVersion: ' .. tostring(game['PlaceVersion']),
        '-- Generated: ' .. os['date']('%Y-%m-%d %H:%M:%S'),
        '-- Instances: ' .. tostring(#Items),
        '--',
    }

    for _, Item in Items do
        local Entry = BuildEntry(Item)
        if Entry then
            Lines[#Lines + 1] = Entry
            Lines[#Lines + 1] = '--'
        end
    end

    pcall(writefile, Root .. '/Summary.lua', table['concat'](Lines, '\n') .. '\n')
end

Config['Summarize'] = Summarize

-- // Unload
local Unloaded = false

local function Unload()
    if Unloaded then
        return
    end
    Unloaded = true
    State['Running'] = false

    if State['Connection'] then
        State['Connection']:Disconnect()
        State['Connection'] = nil
    end
end

Config['Unload'] = Unload

-- // Startup
State['Connection'] = game['DescendantAdded']:Connect(Enqueue)

task['spawn'](function()
    while State['Running'] and not game:IsLoaded() do
        Rescan()
        task['wait'](0.1)
    end

    if not State['Running'] then
        return
    end

    Root = GameFolder()
    Scripts = Root .. '/Scripts'
    MakeFolders(Scripts)

    for _ = 1, Config['Workers'] do
        task['spawn'](Worker)
    end

    Snapshot()
    Summarize()

    while State['Running'] do
        task['wait'](Config['PollInterval'])
        Rescan()
    end
end)
