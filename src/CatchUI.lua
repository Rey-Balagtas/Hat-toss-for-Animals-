-- Catch titles and nine independently braked reels. The server has already picked the result.
local R=require(script.Parent.Rules)
local A=require(script.Parent.Art)
local function ramp(a,b,x) return math.clamp((x-a)/(b-a),0,1) end
local function commas(value)
 local s=tostring(value)
 while true do
  local n
  s,n=s:gsub("^(%d+)(%d%d%d)","%1,%2")
  if n==0 then return s end
 end
end
local palette={0xB5FF5A,0x94FF62,0x68DFFF,0xFFBF3F,0xCD75FF,0xFF67DA,0xFF6075,0xFFC353,0xC4F9FF}
local black,white,gold,aqua=0x0A0713,0xFFFFFF,0xFFCB39,0x54FFF0
local function spectrum(label)
 local g=Instance.new("UIGradient",label)
 local keys={}
 for i,c in {0xFF705E,0xFFEA54,0x51FF8C,0x55CDFF,0xB875FF,0xFF559C,0xFFAC39} do
  keys[i]=ColorSequenceKeypoint.new((i-1)/6,A.color(c))
 end
 g.Color=ColorSequence.new(keys)
 return g
end
return function(U,box,ink)
 local scene=U.cinema
 local inset=U.gui.ScreenInsets
 scene:GetPropertyChangedSignal("Visible"):Connect(function()
  U.gui.ScreenInsets=scene.Visible and Enum.ScreenInsets.None or inset
 end)
 local function title(parent,name,x,y,w,h,max)
  local l=ink(box(parent,name,x,y,w,h),max or 96)
  l.TextScaled=true
  l.UIStroke.Color=A.color(black)
  l.UIStroke.Thickness=math.clamp(U.gui.AbsoluteSize.Y/154,1.6,6)
  return l
 end
 local shade=box(scene,"Dim",.5,.5,1,1)
 shade.BackgroundColor3=A.color(black)
 local roll=box(scene,"LuckRoll",.5,.5,1,1)
 local header=title(roll,"LuckTitle",.5,.198,.68,.205,100)
 local rainbow=spectrum(header)
 local grow=Instance.new("UIScale",header)
 local clovers={}
 local result=title(roll,"Multiplier",.5,.348,.6,.128,92)
 spectrum(result)
 for _,s in {-1,1} do
  local clover=box(roll,"Clover",.5+s*.337,.204,.146,.16)
  Instance.new("UIAspectRatioConstraint",clover).AspectRatio=1
  clovers[s]=clover
  clover.Rotation=s*18
  for k=0,3 do
   local a=math.pi*k/2
   local leaf=box(clover,"Leaf",.5+.219*math.cos(a),.5+.219*math.sin(a),.51,.51,0x70F635)
   leaf.UICorner.CornerRadius=UDim.new(.5,0)
   leaf.UIStroke.Color=A.color(black) leaf.UIStroke.Thickness=2
   local gleam=box(leaf,"Shine",.32,.25,.23,.19,white)
   gleam.UIStroke.Enabled=false gleam.UICorner.CornerRadius=UDim.new(.5,0)
  end
  local heart=box(clover,"Heart",.5,.5,.35,.35,0x70F635)
  heart.UIStroke.Enabled=false
 end
 local reels={}
 for i=1,9 do
  local x=.5+(i-5)*.109
  local card=box(roll,"Reel"..i,x,.642,.091,.414,0x081728)
  card.UIStroke.Color=A.color(black) card.UIStroke.Thickness=4
  card.UICorner.CornerRadius=UDim.new(.14,0)
  local rim=box(card,"Rim",.5,.5,.91,.968,0x071627)
  rim.UIStroke.Color=A.color(i==1 and gold or aqua) rim.UIStroke.Thickness=3
  rim.UICorner.CornerRadius=UDim.new(.125,0)
  local light=Instance.new("UIGradient",rim)
  rim.BackgroundColor3=A.color(white)
  light.Rotation=90
  light.Color=ColorSequence.new({
   ColorSequenceKeypoint.new(0,A.color(0x040719)),ColorSequenceKeypoint.new(.31,A.color(0x17384E)),
   ColorSequenceKeypoint.new(.5,A.color(i==1 and 0xDF9B45 or 0x49C6C7)),ColorSequenceKeypoint.new(.69,A.color(0x17384E)),
   ColorSequenceKeypoint.new(1,A.color(0x040719))})
  local window=box(rim,"Window",.5,.5,1,.9)
  window.ClipsDescendants=true
  local labels={}
  for j=1,5 do
   local label=title(window,"Number"..j,.5,.5,.99,.25,56)
   label.UIStroke.Thickness=math.clamp(U.gui.AbsoluteSize.Y/270,1,3)
   labels[j]=label
  end
  for _,s in {-1,1} do
   local jewel=box(card,"Gem",.5,.5+s*.49,.17,.17,i==1 and gold or aqua)
   Instance.new("UIAspectRatioConstraint",jewel).AspectRatio=1
   jewel.Rotation=45 jewel.UIStroke.Thickness=1.8
  end
  local arrow=title(card,"Arrow",1.035,.5,.35,.18,40)
  arrow.Text="◀" arrow.TextColor3=A.color(0xFF474F) arrow.UIStroke.Thickness=1.5
  reels[i]={card=card,rim=rim,x=x,labels=labels}
 end
 local function spin(v,u,reduced)
  local target=assert(table.find(R.multipliers,v.luck))
  local portrait=scene.AbsoluteSize.Y>scene.AbsoluteSize.X
  local stride=portrait and .192 or .109
  local settled=reduced or u>=.53
  local close=reduced and 0 or ramp(.79,.99,u)
  shade.BackgroundTransparency=.57+.43*close
  header.Text=settled and "Luck x"..v.luck or "Luck x1"
  rainbow.Enabled=settled
  header.TextColor3=A.color(settled and white or 0x9BFA5B)
  grow.Scale=(portrait and .92 or 1.11)+(reduced and 0 or .13*math.sin(math.pi*ramp(.5,.68,u)))
  for s,c in clovers do
   c.Position=UDim2.fromScale(.5+s*(portrait and .403 or .311),.201)
   c.Rotation=s*(18+(reduced and 0 or 12*math.sin(u*10)))
  end
  result.Text=settled and (v.perfect and "PERFECT!" or v.first and "FIRST CATCH" or "") or "ROLLING"
  local count=0
  for i,r in reels do
   local delay=math.abs(i-5)
   local left=reduced and 0 or 1-ramp(.01,.53-delay*.047,u)
   local shift=(9+i%4)*left^2
   local near=math.floor(shift+.5)
   count+=near
   local selected=settled and i==5
   r.card.Visible=not portrait or delay<=2
   r.card.Position=UDim2.fromScale(.5+(i-5)*stride,.642+1.18*ramp((i-1)*.07,.44+(i-1)*.07,close)^2)
   r.card.Size=UDim2.fromScale(stride*(selected and .925 or .835),(selected and .455 or .414)*(portrait and .76 or 1))
   r.rim.UIStroke.Color=A.color(selected and gold or i==1 and not settled and gold or aqua)
   r.rim.UIStroke.Thickness=selected and 5 or 2.5
   r.rim.BackgroundColor3=A.color(settled and not selected and 0x8B9DAF or white)
   for j,label in r.labels do
    local offset=j-3+near
    local distance=offset-shift
    local k=(target-1+(i-5)*5+offset)%9+1
    local fade=math.min(1,math.abs(distance))
    label.Text="x"..R.multipliers[k]
    label.Position=UDim2.fromScale(.5,.5+.346*distance)
    label.Size=UDim2.fromScale(.99-.24*fade,.29-.083*fade)
    label.TextColor3=A.color(palette[k])
    label.TextTransparency=.48*fade+(settled and not selected and .18 or 0)
    label.UIStroke.Transparency=.39*fade
   end
  end
  return count
 end
 local word=title(scene,"Callout",.5,.31,.88,.115)
 local odds=title(scene,"Odds",.5,.185,.84,.073)
 local size=title(scene,"Size",.5,.778,.64,.08)
 local tag=title(scene,"Rarity",.5,.135,.63,.058)
 local name=title(scene,"Animal",.5,.729,.748,.078)
 local finish=title(scene,"Finish",.5,.811,.6,.055)
 local pay=title(scene,"Income",.5,.87,.72,.056)
 local fresh=title(scene,"New",.89,.724,.135,.073)
 fresh.Rotation=-12 fresh.TextColor3=A.color(gold)
 local pop=Instance.new("UIScale",word)
 local nameScale=Instance.new("UIScale",name)
 local flash=box(scene,"Flash",.5,.5,1,1)
 flash.BackgroundColor3=A.color(white) flash.ZIndex=4
 for _,y in {.037,.963} do
  local bar=box(scene,"Letterbox",.5,y,1,.076)
  bar.BackgroundColor3=Color3.new() bar.BackgroundTransparency=0 bar.ZIndex=5
 end
 local demo=title(scene,"Preview",.083,.962,.15,.048,24)
 demo.Text="PREVIEW" demo.ZIndex=6
 local sparkle=title(scene,"Glint",.5,.5,.2,.26,100)
 sparkle.Text="✦" sparkle.UIStroke.Enabled=false
 local glintSize=Instance.new("UIScale",sparkle)
 local function clear()
  for _,l in {word,odds,size,tag,name,finish,pay,fresh} do l.Text="" end
  roll.Visible=false shade.Visible=false flash.BackgroundTransparency=1 sparkle.Visible=false
 end
 U.resetCatch=clear
 clear()
 function U.present(v,t,rollPhase,reduced,quick,stage)
  demo.Visible=v.demo==true
  sparkle.Visible=not reduced and not quick and t>.3 and t<.78
  if sparkle.Visible then
   local f=ramp(.3,.78,t)
   sparkle.Rotation=f*66
   sparkle.Position=UDim2.fromScale(.485-.066*f,.28+.13*f)
   glintSize.Scale=1.37*math.sin(math.pi*f)
  end
  local active=rollPhase~=nil and rollPhase>=0 and rollPhase<1
  roll.Visible=active shade.Visible=active
  local tick=active and spin(v,rollPhase,reduced) or nil
  local age=t-7.64
  local rare=v.m>1 or v.k>=4
  local accent=v.m==2 and gold or v.m==3 and 0x70E8FF or R.sizes[v.k][4]
  local reveal=age>=0
  local caption=reveal or (t>=4.32 and t<6.48)
  local peak=(reduced or quick) and 0 or math.max(.24*math.sin(math.pi*ramp(2.25,2.42,t)),.45*(1-ramp(0,.12,t-3.56))*ramp(3.51,3.56,t),.76*(1-ramp(0,.23,age))*ramp(7.58,7.64,t))
  flash.BackgroundTransparency=1-peak
  if not caption then
   word.Text="" size.Text="" odds.Text=""
   return tick
  end
  if not reveal then
   local tier=R.sizes[stage]
   local final=t>=6.05
   local message=final and (v.m>1 and "MUTATION!" or rare and "LEGENDARY CATCH!" or "CAUGHT!") or stage==1 and "HATCHING!" or string.upper(tier[1]).."!"
   word.Text=message word.TextColor3=A.color(final and accent or tier[4])
   word.Position=UDim2.fromScale(.5,.277)
   word.Rotation=reduced and 0 or -4*math.sin(t*7)
   size.Text=string.upper(tier[1]) size.TextColor3=A.color(tier[4])
   local oddsValue=v.odds
   if not final and v.odds then
    local weights=R.weights(R.sizeWeights,v.luck)
    local chance=0
    for k=stage,#weights do chance+=weights[k] end
    oddsValue=math.floor(.5+1/chance)
   end
   odds.Text=v.first and "FIRST CATCH" or (stage==1 and not final) and "Luck x"..v.luck or "[1 in "..commas(oddsValue).."]"
   odds.Position=UDim2.fromScale(.5,.173) odds.TextColor3=A.color(gold)
   pop.Scale=reduced and 1 or 1+.1*math.sin(14*t)
   return tick
  end
  local f=quick and 1 or age
  local showAll=reduced or quick
  size.Text="" word.Rotation=0
  local top=v.m>1 and v.k>=4
  tag.Text=(f>.46 or showAll) and (top and "ULTRA RARE" or rare and "RARE" or v.first and "FIRST CATCH" or "HAT TOSS") or ""
  word.Text=(f>.68 or showAll) and (top and "GODLY!!" or rare and "LEGENDARY!" or v.perfect and "PERFECT!" or "CAUGHT!") or ""
  word.Position=UDim2.fromScale(.5,.228)
  word.TextColor3=A.color(top and gold or accent)
  pop.Scale=showAll and 1 or 1+.22*math.sin(math.pi*ramp(.68,.95,f))
  odds.Position=UDim2.fromScale(.5,.321) odds.TextColor3=A.color(white)
  odds.Text=(f>1.05 or showAll) and v.odds and "1 IN "..commas(v.odds) or ""
  local prefix=string.upper(R.sizes[v.k][1].." "..(v.m>1 and R.finishes[v.m][1].." " or ""))
  name.Text=(f>.14 or showAll) and prefix..((f>.44 or showAll) and string.upper(v.name) or "") or ""
  name.TextColor3=A.color(accent)
  nameScale.Scale=showAll and 1 or 1+.09*math.sin(math.pi*ramp(.42,.67,f))
  finish.Text=(f>.51 or showAll) and (top and "Divine" or R.finishes[v.m][1]) or ""
  finish.TextColor3=A.color(gold)
  pay.Text=(f>.6 or showAll) and "+"..R.money(v.income).."/s" or ""
  pay.TextColor3=A.color(0x96FF5B)
  fresh.Text=v.discovered and (f>.58 or showAll) and "NEW!" or ""
  return tick
 end
end
