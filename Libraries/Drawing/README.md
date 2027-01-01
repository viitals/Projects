# Drawing

Draw lines, boxes, circles, triangles, text and images on screen with normal Roblox GUI objects. You make a canvas, draw on it, and destroying the canvas removes all of it. The ESP is built on this.

### Loading

```lua
local DrawingLib = loadstring(game:HttpGet('https://raw.githubusercontent.com/viitals/Projects/refs/heads/main/Libraries/Drawing/Drawing.lua'))()
```

Don't name the local `Drawing`. That hides the executor's own `Drawing` for the rest of your script.

### Usage

```lua
local Canvas = DrawingLib.new()

local Box = Canvas:Square({
    Position = Vector2.new(200, 200),
    Size = Vector2.new(120, 180),
    Color = Color3.fromRGB(255, 255, 255),
    Filled = false,
    Outline = true,
})

local Name = Canvas:Text({
    Text = 'Player',
    Position = Vector2.new(260, 194),
    AnchorPoint = Vector2.new(0.5, 1),
    Outline = true,
})

Box.Color = Color3.fromRGB(255, 80, 80)
Name.Text = 'Someone else'

Canvas:Destroy()
```

Every constructor takes one table of properties. Leave a property out and it uses the default from the tables below. After that you set and read properties straight on the object. Setting one to the value it already has does nothing, so it's fine to write the same thing every frame.

### Canvas

`DrawingLib.new(Options)` makes a canvas with its own container. Every call makes a separate one, so two scripts never share a ScreenGui or clear each other's drawings.

| Option | Default | What it does |
| --- | --- | --- |
| `Parent` | `gethui()`, or `CoreGui` without it | Where the container goes. Pass a Frame, ViewportFrame or other GUI object to draw inside it, clipped to its edges |
| `DisplayOrder` | `0` | Which ScreenGui draws on top. Higher is in front |
| `IgnoreGuiInset` | `true` | `true` puts `(0, 0)` in the real corner of the screen, which matches `WorldToViewportPoint`. `false` starts under the top bar |
| `Name` | each object's kind | One name for the container and everything in it |

`DisplayOrder` and `IgnoreGuiInset` only apply when the canvas makes a ScreenGui. Inside a GUI object it makes a Frame that fills it.

### Objects

| Constructor | Draws | Instances |
| --- | --- | --- |
| `:Line(Props)` | A line between two points | 1 |
| `:Square(Props)` | A rectangle, filled or just the edge | 1, or 2 unfilled |
| `:Circle(Props)` | A circle, filled or just the edge | 2, or 3 unfilled |
| `:Triangle(Props)` | A filled triangle between any three points | 5 |
| `:Text(Props)` | A line of text | 1 |
| `:Image(Props)` | An image | 1 |
| `:Gradient(Props)` | A gradient over another object | 1 |
| `:Group(Props)` | Nothing. It holds other objects so they move, hide and rotate together | 1 |

An outline adds one more instance.

### Shared properties

| Property | Default | What it does |
| --- | --- | --- |
| `Parent` | the canvas | What the object sits in: another drawing object, a canvas, or any Instance. Set it to `nil` later to take the object off screen without destroying it |
| `Visible` | `true` | |
| `ZIndex` | `1` | Order between objects with the same parent. Objects with the same `ZIndex` draw in the order they were made |

A gradient has no `ZIndex`. These next ones mean the same thing on every object that lists them:

| Property | Default | What it does |
| --- | --- | --- |
| `Position` | `(0, 0)` | A `Vector2` in pixels, or a `UDim2` |
| `Size` | `(0, 0)` | A `Vector2` in pixels, or a `UDim2` |
| `AnchorPoint` | `(0, 0)` | The point of the object that sits on `Position`. `(0.5, 0.5)` centers it |
| `Rotation` | `0` | In degrees, around the middle |
| `Color` | white | |
| `Transparency` | `0` | `0` is solid, `1` is invisible |
| `Outline` | `false` | |
| `OutlineColor` | black | |
| `OutlineThickness` | `1` | |

### Line

Takes `Color`, `Transparency` and the outline properties.

| Property | Default | What it does |
| --- | --- | --- |
| `From` / `To` | `(0, 0)` | The two ends, as `Vector2` |
| `Thickness` | `1` | |

### Square

Takes `Position`, `Size`, `AnchorPoint`, `Rotation`, `Color`, `Transparency` and the outline properties.

| Property | Default | What it does |
| --- | --- | --- |
| `Filled` | `true` | `false` draws only the edge |
| `Thickness` | `1` | How thick the edge is when it isn't filled |

`Size` is the inside of the box. The edge goes around it, and the outline goes around the edge, on both sides when the box isn't filled.

### Circle

Takes `Color`, `Transparency`, `Filled`, `Thickness` and the outline properties, which work like they do on a square. `Position` is the center.

| Property | Default | What it does |
| --- | --- | --- |
| `Radius` | `0` | In pixels, up to the inside of the edge |

### Triangle

Takes `Color` and `Transparency`. It's always filled and has no outline. For just the edges, draw three lines.

| Property | Default | What it does |
| --- | --- | --- |
| `PointA` / `PointB` / `PointC` | `(0, 0)` | The corners, as `Vector2`, in any order |

### Text

Takes `Position`, `AnchorPoint`, `Rotation`, `Color`, `Transparency` and the outline properties.

| Property | Default | What it does |
| --- | --- | --- |
| `Text` | `''` | |
| `TextSize` | `14` | |
| `Font` | Source Sans | A `Font`, or an `Enum.Font` |
| `Size` | none | Without it the object fits the text and refits when the text changes. Set it for a fixed area |
| `Alignment` | `'Left'` | `'Left'`, `'Center'` or `'Right'`. Only shows when `Size` is wider than the text |

To center text on a point, set `AnchorPoint` and leave `Size` out. It stays on whole pixels that way, so small pixel fonts don't blur.

### Image

Takes `Position`, `Size`, `AnchorPoint`, `Rotation`, `Color` and `Transparency`. `Color` tints the image, and white leaves it alone.

| Property | Default | What it does |
| --- | --- | --- |
| `Image` | `''` | An asset like `'rbxassetid://123'`, or a file from `getcustomasset` |

### Gradient

Set `Parent` to the object it should shade. On an unfilled square or circle it shades the edge, and it moves over by itself if you change `Filled`.

| Property | Default | What it does |
| --- | --- | --- |
| `Color` | white | A `Color3` or a `ColorSequence`. It multiplies with the object's own color |
| `Transparency` | `0` | A number or a `NumberSequence` |
| `Rotation` | `0` | In degrees. `90` runs top to bottom |
| `Offset` | `(0, 0)` | Moves the gradient, as a fraction of the object's size |

### Group

Takes `Position`, `Size`, `AnchorPoint` and `Rotation`. `Size` fills the parent by default. Objects inside are placed from the group's top left corner.

### Moving something every frame

`:Set` changes several properties at once. A line works out its shape each time a point changes, so set both ends together and it only does that once:

```lua
local RunService = game:GetService('RunService')
local UserInputService = game:GetService('UserInputService')

local Canvas = DrawingLib.new()
local Tracer = Canvas:Line({ Thickness = 2, Outline = true })

local Connection = RunService.RenderStepped:Connect(function()
    local View = workspace.CurrentCamera.ViewportSize
    Tracer:Set({
        From = Vector2.new(View.X / 2, View.Y),
        To = UserInputService:GetMouseLocation(),
    })
end)
```

For something that comes and goes, make it once and switch `Visible`. Creating objects costs far more than changing them.

Give lots of moving objects their own canvas. The ESP's step with 40 players went from 26ms to 9.4ms when its lines moved off the canvas the boxes are on.

### Health bar

A group keeps the parts together, so moving or hiding the bar is one property:

```lua
local Canvas = DrawingLib.new()

local Bar = Canvas:Group({
    Position = Vector2.new(300, 300),
    Size = Vector2.new(104, 6),
})

Canvas:Square({
    Parent = Bar,
    Size = UDim2.fromScale(1, 1),
    Color = Color3.fromRGB(0, 0, 0),
})

local Fill = Canvas:Square({
    Parent = Bar,
    Position = Vector2.new(1, 1),
    Size = Vector2.new(102, 4),
    ZIndex = 2,
})

Canvas:Gradient({
    Parent = Fill,
    Color = ColorSequence.new(Color3.fromRGB(255, 60, 60), Color3.fromRGB(60, 255, 90)),
})

Fill.Size = Vector2.new(102 * 0.4, 4)
Bar.Position = Vector2.new(300, 340)
Bar.Visible = false
```

### Cleanup

| Call | What it removes |
| --- | --- |
| `Object:Destroy()` | That object and anything parented to it |
| `Canvas:Clear()` | Everything on the canvas. The canvas still works after |
| `Canvas:Destroy()` | The canvas and everything on it |

Drop your references once they're gone. A destroyed object can't be put back.

A maid takes a canvas or an object as it is, and destroys it on `:Clean()`:

```lua
local Feature = Maid.new()
local Canvas = Feature:Give(DrawingLib.new())

Canvas:Circle({ Position = Vector2.new(400, 300), Radius = 80, Filled = false })

Feature:Clean()
```

The library runs no loops. The only connection it makes is one per text object that fits itself, and that goes away with the object.

### API

| Method | Returns | What it does |
| --- | --- | --- |
| `DrawingLib.new(Options?)` | `Canvas` | Makes a canvas |
| `Canvas:Line(Props)` and the rest | object | Draws an object. Pass `{}` for all defaults |
| `Canvas:Clear()` | nothing | Removes everything on the canvas |
| `Canvas:Destroy()` | nothing | Removes the canvas |
| `Object:Set(Props)` | nothing | Changes several properties at once |
| `Object:Destroy()` | nothing | Removes the object. `Object:Remove()` does the same |

`Canvas.Instance` and `Object.Instance` are the real GUI objects, for when you want to add a `UIListLayout` or read `AbsoluteSize`. Change the look through the library's own properties, because it doesn't see what you change on the instance.

A property the object doesn't have throws an error with its name, like `Colour is not a property of Square`.

### Limits

- `Transparency` runs the other way from the executor's `Drawing`, where `1` is solid.
- On a canvas inside a GUI object, anything with a `ZIndex` of `0` or lower draws behind its parent's fill. Keep it at `1` or higher there.
- `Vector2` positions and sizes drop to whole pixels on everything but lines and triangles.
- A line within half a pixel of straight up or straight across is drawn straight, on whole pixels, so it stays sharp.
- Roblox draws a rotated square about 1px bigger than its size. Lines make up for that, so they look equally thick at any angle, but squares don't.
- A 1px curve looks jagged, so a circle's edge draws at 1.5px when `Thickness` is `1`. The outline of a filled circle does the same.
- With an outline on an unfilled shape, the outline runs behind the edge too. Once the shape is see-through, you see it through the edge.
- A see-through triangle shows a faint line where its two halves overlap.
- Everything here is a GUI and sorts with other ScreenGuis. The executor's `Drawing` is separate, so `ZIndex` doesn't order one against the other.
