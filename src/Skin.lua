--!strict
local assets=game:GetService("AssetService")
local encoding=game:GetService("EncodingService")
local tweens=game:GetService("TweenService")
local Skin={}

-- Both textures are shared by all HUD and menu instances.
local function texture(size: Vector2, pixels: buffer)
 local image=assert(assets:CreateEditableImage({Size=size}))
 image:WritePixelsBuffer(Vector2.zero,size,pixels)
 return Content.fromObject(image)
end
local ok,atlas,stud=pcall(function()
 local bytes=encoding:Base64Decode(buffer.fromstring(require(script.Parent:WaitForChild("HudAtlas"))))
 local icons=texture(Vector2.new(384,384),encoding:DecompressBuffer(bytes,Enum.CompressionAlgorithm.Zstd))
 local pixels=buffer.create(32*32*4)
 for y=0,31 do
  for x=0,31 do
   local function inside(cx: number,cy: number)
    return (x-cx)^2+(y-cy)^2<=103
   end
   local color=0
   if inside(15,14) then
    color=if inside(16,16) then 0x19ffffff else 0x51ffffff
   elseif inside(16,17) then color=0x500e001c end
   buffer.writeu32(pixels,4*(32*y+x),color)
  end
 end
 return icons,texture(Vector2.new(32,32),pixels)
end)
local names={"Cash","Range","Found","Hats","Index","Pen","Settings","Daily","Music","Sound","Motion","Quick","Bag","Gift","Dice","Energy"}
local fallback={"$","◎","★","H","i","P","⚙","7","M","S","R","Q","B","+","?","+"}
function Skin.icon(parent: GuiObject,name: string,x: number,y: number,scale: number)
 local i=assert(table.find(names,name))
 local icon: GuiObject
 if ok then
  local img=Instance.new("ImageLabel")
  img.ImageContent=atlas
  img.ImageRectSize=Vector2.new(96,96)
  img.ImageRectOffset=Vector2.new((i-1)%4*96,math.floor((i-1)/4)*96)
  icon=img
 else
  local label=Instance.new("TextLabel")
  label.Text=fallback[i] label.Font=Enum.Font.FredokaOne label.TextScaled=true
  label.TextColor3=Color3.new(1,1,1)
  icon=label
 end
 icon.Name=name.."Icon" icon.BackgroundTransparency=1
 icon.AnchorPoint=Vector2.new(.5,.5) icon.Position=UDim2.fromScale(x,y)
 icon.Size=UDim2.fromScale(1,scale)
 Instance.new("UIAspectRatioConstraint",icon).AspectRatio=1
 icon.Parent=parent
 return icon
end
function Skin.finish(o: GuiObject,top: number,bottom: number)
 local g=o:FindFirstChildOfClass("UIGradient") or Instance.new("UIGradient",o)
 local function rgb(n: number)
  return Color3.fromRGB(bit32.rshift(n,16),bit32.extract(n,8,8),n%256)
 end
 o.BackgroundColor3=Color3.new(1,1,1)
 g.Rotation=90 g.Color=ColorSequence.new(rgb(top),rgb(bottom))
 if o:IsA("TextButton") and not o:FindFirstChild("ButtonLabel") then
  local label=Instance.new("TextLabel")
  label.Name="ButtonLabel" label.Size=UDim2.fromScale(.94,.89)
  label.Position=UDim2.fromScale(.03,.055) label.BackgroundTransparency=1
  label.Font=Enum.Font.FredokaOne label.TextScaled=true label.TextWrapped=true
  label.TextColor3=Color3.new(1,1,1) label.Text=o.Text
  local limit=Instance.new("UITextSizeConstraint",label)
  limit.MaxTextSize=if o.Name=="Close" or o.Name=="Next" or o.Name=="Previous" then 50 else 30
  local stroke=Instance.new("UIStroke",label)
  stroke.Color=Color3.fromRGB(20,16,31) stroke.Thickness=2
  o.TextTransparency=1 o.TextStrokeTransparency=1
  o:GetPropertyChangedSignal("Text"):Connect(function() label.Text=o.Text end)
  label.Parent=o
 end
 if ok and not o:FindFirstChild("Studs") then
  local overlay=Instance.new("ImageLabel")
  overlay.Name="Studs" overlay.BackgroundTransparency=1 overlay.ImageContent=stud
  overlay.Size=UDim2.fromScale(1,1) overlay.ScaleType=Enum.ScaleType.Tile
  overlay.TileSize=UDim2.fromOffset(27,27) overlay.ImageTransparency=.44
  overlay.ZIndex=0
  local corner=o:FindFirstChildOfClass("UICorner")
  if corner then corner:Clone().Parent=overlay end
  overlay.Parent=o
 end
end
function Skin.press(b: TextButton)
 b.AutoButtonColor=false
 local scale=Instance.new("UIScale",b) scale.Name="PressScale"
 local hover=false
 local function animate(value: number)
  tweens:Create(scale,TweenInfo.new(.15,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=value}):Play()
 end
 b.MouseEnter:Connect(function() hover=true animate(1.035) end)
 b.MouseLeave:Connect(function() hover=false animate(1) end)
 b.InputBegan:Connect(function(input)
  if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch or input.KeyCode==Enum.KeyCode.ButtonA then
   animate(.9)
  end
 end)
 b.InputEnded:Connect(function() animate(hover and 1.035 or 1) end)
end
-- Two six-stud checks per tile, with the square bevels of Stud Simulator.
function Skin.course(world: Model)
 local success,tile=pcall(function()
  local pixels=buffer.create(192*192*4)
  for y=0,191 do
   for x=0,191 do
    local a,b=x%16,y%16
    local dark=(x<96)==(y<96)
    local color=if dark then 0x1C190C05 else 0x05FFFFFF
    if a>=3 and a<=12 and b>=3 and b<=12 then
     if a==12 or b==12 then color=0x6E1C0C07
     elseif a==3 or b==3 then color=0x46FFFFFF
     else color=if dark then 0x14190C05 else 0x11FFFFFF end
    end
    buffer.writeu32(pixels,(y*192+x)*4,color)
   end
  end
  return texture(Vector2.new(192,192),pixels)
 end)
 if not success then return end
 local function dress(p: Instance)
  local face=p:GetAttribute("StudFace")
  if not face or not p:IsA("BasePart") or p:FindFirstChild("CourseChecks") then return end
  local stamp=Instance.new("Texture")
  stamp.Name="CourseChecks" stamp.Face=Enum.NormalId[face]
  stamp.StudsPerTileU=12 stamp.StudsPerTileV=12
  stamp.ColorMapContent=tile
  stamp.Parent=p
 end
 world.DescendantAdded:Connect(dress)
 for _,p in world:GetDescendants() do dress(p) end
end
return Skin
