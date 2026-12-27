local A=require(script.Parent.Art)
local R=require(script.Parent.Rules)
local U={}
local dark,white,yellow,lime,cyan,red=0x192D51,0xFFFFFF,0xFFCB30,0x70FF84,0x62EEFF,0xFF485A
local gui=Instance.new("ScreenGui")
gui.Name="HatThrowUI" gui.ResetOnSpawn=false gui.DisplayOrder=5
gui.Parent=game.Players.LocalPlayer:WaitForChild("PlayerGui")
U.gui=gui
local function box(parent,name,x,y,w,h,bg,button)
 local l=Instance.new(button and "TextButton" or "TextLabel")
 l.Name=name l.AnchorPoint=Vector2.new(.5,.5) l.Position=UDim2.fromScale(x,y)
 l.Size=UDim2.fromScale(w,h) l.BackgroundTransparency=bg and .04 or 1
 l.BackgroundColor3=A.color(bg or dark) l.TextColor3=A.color(white)
 l.Text="" l.Font=Enum.Font.FredokaOne l.TextScaled=true l.TextWrapped=true
 l.TextStrokeColor3=A.color(dark) l.TextStrokeTransparency=.08
 local t=Instance.new("UITextSizeConstraint",l) t.MaxTextSize=button and 23 or 32
 if bg then
  Instance.new("UICorner",l).CornerRadius=UDim.new(.21,0)
  local stroke=Instance.new("UIStroke",l) stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
  stroke.Color=A.color(dark) stroke.Thickness=2.6
 end
 if button then
  local s=Instance.new("UIScale",l)
  l.InputBegan:Connect(function(input)
   if input.UserInputType.Name=="MouseButton1" or input.UserInputType.Name=="Touch" then s.Scale=.92 end
  end)
  l.InputEnded:Connect(function() game.TweenService:Create(s,TweenInfo.new(.2,Enum.EasingStyle.Back),{Scale=1}):Play() end)
  l.Activated:Connect(function() U.action(name) end)
 end
 l.Parent=parent
 return l
end
local function group(name)
 local f=Instance.new("Frame",gui) f.Name=name f.Size=UDim2.fromScale(1,1) f.BackgroundTransparency=1 f.Visible=false
 return f
end
U.hud=group("HUD")
U.cash=box(U.hud,"Money",.112,.087,.21,.142,dark)
U.cash.TextColor3=A.color(lime)
U.range=box(U.hud,"Range",.112,.209,.21,.08,0x236699)
U.goal=box(U.hud,"Objective",.5,.086,.54,.12)
for i,name in ipairs({"Hats","Index","Pen","Settings"}) do
 local l=box(U.hud,name,.923,.145+i*.123,.135,.101,({0xFA8742,0x499AE9,0x3DCA87,0x706AC9})[i],true)
 l.Text=name
end
U.arrow=box(U.hud,"Guide",.5,.32,.11,.1)
U.arrow.TextColor3=A.color(yellow) U.arrow.Text="▼"
U.prompt=box(U.hud,"Interact",.5,.823,.42,.117,yellow,true)
U.picker=group("TargetPicker")
U.aim=box(U.picker,"Aim",.5,.08,.71,.1)
U.limit=box(U.picker,"Limit",.5,.167,.65,.06)
U.limit.TextColor3=A.color(cyan)
U.focus=box(U.picker,"Focus",.5,.5,.31,.112)
U.back=box(U.picker,"Back",.232,.89,.18,.115,red,true)
U.confirm=box(U.picker,"Throw",.76,.87,.217,.14,yellow,true)
U.hint=box(U.picker,"Help",.49,.928,.32,.066)
U.training=group("Training")
U.power=box(U.training,"Power",.5,.11,.45,.113,dark)
U.power.TextColor3=A.color(cyan)
local track=box(U.training,"Track",.5,.19,.4,.029,dark)
U.bar=Instance.new("Frame",track) U.bar.BackgroundColor3=A.color(cyan) U.bar.BorderSizePixel=0
U.boost=box(U.training,"Boost",.5,.716,.48,.09,0x1799BA,true)
U.stop=box(U.training,"Stop",.5,.856,.33,.136,red,true)
U.stop.Text="STOP"
U.cinema=group("Cinema")
U.shade=box(U.cinema,"Dim",.5,.5,1,1)
U.shade.BackgroundTransparency=.45
local palette={0x5AF99B,0x4EEAFF,0x5B9CFF,0xBD79FF,0xFF64B8,0xFFD435}
U.die=box(U.cinema,"LuckRoll",.5,.49,1,.87)
local heading=box(U.die,"LuckTitle",.5,.12,.76,.24)
heading.UITextSizeConstraint.MaxTextSize=126
local strip=box(U.die,"Reel",.5,.61,1,.56)
strip.ClipsDescendants=true
local patches={}
for i=1,18 do
 local card=box(strip,"Patch"..i,.5,.5,.128,.77,0x182449)
 local thread=box(card,"Seam",.5,.5,.87,.9)
 local outline=Instance.new("UIStroke",thread)
 outline.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
 outline.Thickness=3
 Instance.new("UICorner",thread).CornerRadius=UDim.new(.15,0)
 local badge=box(card,"Star",.5,.21,.7,.28)
 badge.Text="★"
 local value=box(card,"Multiplier",.5,.62,.86,.46)
 value.UITextSizeConstraint.MaxTextSize=93
 patches[i]={card,badge,value,outline}
end
local pointer=box(U.die,"Selector",.5,.305,.11,.16)
pointer.Text="▼" pointer.TextColor3=A.color(yellow)
function U.roll(v,u,reduced)
 local stop=reduced or u>=1
 local shift=stop and 0 or 10*(1-u)^2
 local n=math.floor(shift+.5)
 heading.Text=v.first and "★  FIRST CATCH  ★" or stop and "☘  LUCK ×"..v.luck.."  ☘" or "☘  ROLLING LUCK  ☘"
 heading.TextColor3=A.color(stop and yellow or lime)
 for i,row in ipairs(patches) do
  local offset=i-14
  local k=(offset+v.luck-1)%6+1
  local selected=offset==-n
  local color=A.color(palette[k])
  local card,star,value,line=unpack(row)
  card.Visible=not v.first or offset==0
  card.Position=UDim2.fromScale(.5+(offset+shift)*.148,.5)
  card.Size=UDim2.fromScale(v.first and .31 or .128,selected and .95 or .76)
  card.BackgroundColor3=A.color(selected and 0x623994 or 0x182449)
  card.UIStroke.Thickness=selected and 6 or 3 card.UIStroke.Color=color line.Color=color star.TextColor3=color value.TextColor3=color
  value.Text=v.first and "BIG!" or "×"..k
 end
 return n
end
U.chip=box(U.cinema,"Luck",.5,.066,.55,.088)
U.chip.UITextSizeConstraint.MaxTextSize=90
U.chip.TextColor3=A.color(lime)
U.word=box(U.cinema,"Callout",.5,.807,.68,.146)
U.word.UITextSizeConstraint.MaxTextSize=106 U.word.Rotation=-5
U.name=box(U.cinema,"Name",.5,.735,.93,.09)
U.name.UITextSizeConstraint.MaxTextSize=83
U.size=box(U.cinema,"Size",.5,.12,.78,.094)
U.pay=box(U.cinema,"Income",.5,.829,.48,.079)
U.pay.TextColor3=A.color(lime)
U.odds=box(U.cinema,"Odds",.5,.206,.64,.062)
U.size.UITextSizeConstraint.MaxTextSize=105
U.pay.UITextSizeConstraint.MaxTextSize=46
U.odds.UITextSizeConstraint.MaxTextSize=64
for _,label in ipairs({U.name,U.size,U.pay,U.odds,U.word,U.chip,heading}) do
 local stroke=Instance.new("UIStroke",label)
 stroke.Color=A.color(0x151330)
 stroke.Thickness=math.clamp(workspace.CurrentCamera.ViewportSize.Y/185,1.4,6)
end
local pop=Instance.new("UIScale",U.size)
function U.reward(v,u,reduced)
 local tier=R.sizes[v.k]
 local rare=v.m>1 or v.k>=4
 U.chip.Visible=false
 U.size.Text=v.m==3 and "RAINBOW JACKPOT!" or v.m==2 and "GOLD CATCH!" or string.upper(tier[1]).." CATCH!"
 U.size.TextColor3=v.m==3 and Color3.fromHSV((.53+(reduced and 0 or .28*math.sin(u*4)))%1,.57,1) or A.color(v.m==2 and yellow or tier[4])
 pop.Scale=reduced and 1 or 1+.23*math.sin(math.pi*math.clamp((u-7.64)/.43,0,1))
 U.name.Text=string.upper(tier[1].." "..(v.m>1 and R.finishes[v.m][1].." " or "")..v.name)
 U.name.TextColor3=A.color(rare and (v.m==2 and yellow or cyan) or white)
 U.pay.Text=u>=8.35 and "+$"..v.income.."/s" or ""
 U.odds.Text=(v.demo and "PREVIEW  •  " or "")..(v.first and "FIRST CATCH" or v.odds and "≈ 1 IN "..v.odds.."  AT ×"..v.luck or "NO REWARD")
end
U.skip=box(U.cinema,"Skip",.803,.92,.155,.112,dark,true) U.skip.Text="SKIP"
U.bars=group("Entry")
for _,y in ipairs({.03,.97}) do box(U.bars,"Bar",.5,y,1,.06).BackgroundTransparency=0 end
U.toast=box(gui,"Notice",.5,.284,.68,.077)
U.toast.TextColor3=A.color(yellow) U.toast.ZIndex=6
U.panel=group("Menu")
local blur=Instance.new("BlurEffect",workspace.CurrentCamera) blur.Size=12 blur.Enabled=false
U.panel:GetPropertyChangedSignal("Visible"):Connect(function() blur.Enabled=U.panel.Visible end)
local panel=box(U.panel,"Panel",.5,.5,.82,.85,dark)
panel.Active=true
local title=box(panel,"Title",.5,.092,.66,.13)
local close=box(panel,"Close",.925,.098,.104,.121,red,true) close.Text="×"
local prev=box(panel,"Previous",.078,.49,.101,.165,0x387FC2,true) prev.Text="‹"
local nextBtn=box(panel,"Next",.922,.49,.101,.165,0x387FC2,true) nextBtn.Text="›"
local info=box(panel,"Info",.656,.477,.424,.527)
info.UITextSizeConstraint.MaxTextSize=24
local view=Instance.new("ViewportFrame",panel)
view.BackgroundTransparency=1 view.Position=UDim2.fromScale(.13,.16) view.Size=UDim2.fromScale(.32,.57)
view.Ambient=A.color(0xE0E5FF) view.LightColor=A.color(white)
local camera=Instance.new("Camera",view) view.CurrentCamera=camera camera.FieldOfView=43
local buttons={}
for j=1,4 do buttons[j]=box(panel,"Option"..j,.5,.86,.22,.15,j==1 and yellow or 0x3083D6,true) end
local shop=box(panel,"Collection",.5,.46,.76,.56)
local header=box(panel,"ShopHeader",.5,.088,1,.176,0x248CC5)
header.ZIndex=1
title.ZIndex=2 close.ZIndex=2
header.UICorner.CornerRadius=UDim.new(.09,0)
title.UITextSizeConstraint.MaxTextSize=40
for _,b in ipairs({close,prev,nextBtn}) do b.UITextSizeConstraint.MaxTextSize=46 end
local cards={}
for i=1,3 do
 local card=box(shop,"Pick"..i,.5+(i-2)*.337,.5,.308,.91,dark,true)
 local name=box(card,"HatName",.5,.118,.94,.18)
 name.UITextSizeConstraint.MaxTextSize=46
 local price=box(card,"Price",.5,.86,.9,.18)
 local frame=Instance.new("ViewportFrame",card)
 frame.BackgroundTransparency=1 frame.Size=UDim2.fromScale(.98,.57) frame.Position=UDim2.fromScale(.01,.2)
 frame.Ambient=A.color(0xEAE7FF) frame.LightColor=A.color(white)
 local eye=Instance.new("Camera",frame)
 frame.CurrentCamera=eye eye.FieldOfView=37
 cards[i]={card=card,name=name,price=price,frame=frame,eye=eye}
end
function U.catalog(page,d)
 shop.Visible=page~=nil header.Visible=shop.Visible
 panel.UICorner.CornerRadius=UDim.new(page and .035 or .09,0)
 panel.Size=page and UDim2.fromScale(.74,.72) or UDim2.fromScale(.82,.85)
 if page and workspace.CurrentCamera.ViewportSize.X<workspace.CurrentCamera.ViewportSize.Y then panel.Size=UDim2.fromScale(.97,.54) end
 for _,b in ipairs(buttons) do b.UITextSizeConstraint.MaxTextSize=page and 30 or 23 end
 info.Visible=not page view.Visible=not page
 if not page then return end
 local start=math.clamp(page-1,1,#R.hats-2)
 for i,c in ipairs(cards) do
  local id=start+i-1
  local h=R.hats[id]
  c.id=id
  if c.model then c.model:Destroy() end
  c.model=A.hat(c.frame,id,1,d.stitch)
  c.name.Text=h[1]
  c.price.Text=d.h==id and "EQUIPPED" or d.owned[id] and "OWNED" or R.money(h[2])
  c.price.TextColor3=A.color(yellow)
  c.card.BackgroundColor3=A.color(({0x168BAA,0x3D984B,0x345BC5,0xC16A27,0x7736C8})[id])
  c.card.UIStroke.Color=A.color(page==id and yellow or dark)
  c.card.UICorner.CornerRadius=UDim.new(.045,0)
  c.card.Size=UDim2.fromScale(.315,page==id and .99 or .91)
  c.card.UIStroke.Thickness=page==id and 4 or 2
  if not c.card:FindFirstChildOfClass("UIGradient") then
   local gradient=Instance.new("UIGradient",c.card)
   gradient.Rotation=90
   gradient.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.new(1,1,1)),ColorSequenceKeypoint.new(.68,Color3.new(.89,.94,1)),ColorSequenceKeypoint.new(1,Color3.new(.35,.4,.6))})
  end
  c.active=page==id
 end
end
function U.pick(i) return cards[i].id end
local model
function U.rotate(t)
 if shop.Visible then
  for _,c in ipairs(cards) do
   local aspect=c.frame.AbsoluteSize.Y/math.max(1,c.frame.AbsoluteSize.X)
   c.eye.CFrame=CFrame.lookAt(Vector3.new(0,2.7,5.5)*math.max(1,aspect),Vector3.new(0,.52,0))
   c.model:PivotTo(CFrame.Angles(0,c.active and .9*math.sin(t*1.6) or -.55,-.13))
  end
 end
 if model then
  model:PivotTo(CFrame.Angles(0,.7*math.sin(t*1.4)+.23,0))
  camera.CFrame=CFrame.lookAt(Vector3.new(0,3.65,8)*math.max(1,view.AbsoluteSize.Y/math.max(1,view.AbsoluteSize.X)),Vector3.new(0,1.5,0))
 end
end
function U.menu(heading,text,object,items)
 if model then model:Destroy() end
 model=object
 if object then object.Parent=view end
 U.panel.Visible=true
 info.Position=UDim2.fromScale(object and .656 or .5,.475)
 info.Size=UDim2.fromScale(object and .424 or .729,.546)
 info.Text=text title.Text=heading
 for j,b in ipairs(buttons) do
  b.Visible=items[j]~=nil
  b.Text=items[j] or ""
  b.Position=UDim2.fromScale(.5+(j-(#items+1)/2)*.235,.86)
 end
end
return U
