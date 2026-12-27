local R=require(game.ReplicatedStorage.Rules)
local A=require(game.ReplicatedStorage.Art)
local V,F,rot=Vector3.new,CFrame.new,CFrame.Angles
local W={plots={},boards={}}
local world=A.model(workspace,"HatThrowWorld")
local plaza=A.model(world,"Plaza")
local spawn=Instance.new("SpawnLocation",plaza)
spawn.Anchored=true spawn.Transparency=1 spawn.CanCollide=false spawn.Duration=0 spawn.Size=V(3,.2,3) spawn.Position=V(0,.1,34)
local field=A.model(world,"AnimalField")
local plots=A.model(world,"Plots")
local wood,tan,white,green=0xA7592C,0xFFD287,0xFFFAEB,0x82D846
local function block(m,x,y,z,w,h,d,c,solid,glow)
 return A.block(m,V(w,h,d),V(x,y,z),c,solid,glow)
end
local function sign(p,t,y,w,dist)
 local l=A.label(p,t,y,w or 190,dist or 40)
 l.Font=Enum.Font.FredokaOne
 l.TextSize=18
 return l
end
local function pine(m,x,y,z)
 block(m,x,y+2,z,1.3,5,1.3,wood)
 for j=1,3 do block(m,x,y+2+j*2,z,9-j*2,3,9-j*2,j==3 and 0x85D94B or 0x2BAD65) end
end
for i=-9,8 do
 for j=0,12 do
  local road=math.abs(i+.5)<2 or j<=1 or j>=11
  local part=block(plaza,5+i*10,-1,5+j*10,10,2,10,road and ((i+j)%2==0 and tan or 0xFFD891) or ((i+j)%2==0 and green or 0x8BE14A),true)
  part.TopSurface=Enum.SurfaceType.Studs
 end
end
block(plaza,0,-5,1,180,8,2,wood,true)
block(plaza,0,.13,2,44,.26,4,0xFFBF19,true)
block(plaza,0,.3,2,44,.14,1.65,0xFFF126,false,true)
block(plaza,0,.39,2,44,.05,.45,white,false,true)
for _,i in ipairs({-1,1}) do
 block(plaza,i*23,3,2,.32,6,.32,wood)
 block(plaza,i*24.7,5.25,2,3.3,1.5,.24,0xFF4644)
 local wall=block(plaza,i*91,5,65,2,12,132,white,true)
 wall.Transparency=1
 for j=0,11 do
  pine(plaza,i*83,0,j*11)
  A.ball(plaza,V(i*78,1,j*11),V(6,4,5),0x56B947)
  for n=1,4 do block(plaza,i*(73+n),.41,j*11+n,.5,.74,.5,n%2==1 and white or 0xFFAADD) end
 end
end
for j=0,44 do
 local z=-5-j*10
 local zone=R.zones[j<8 and 1 or j<20 and 2 or j<36 and 3 or 4]
 local frost=j>=20 and j<36
 local sky=j>=36
 local turf=sky and 0x4754BF or frost and 0x85E6FA or j>=8 and 0x80D739 or 0x9AEF3B
 for x=-5,4 do
  local tile=block(field,5+10*x,-10,z,10,2,10,turf,true)
  if (x+j)%2==0 then tile.Color=tile.Color:Lerp(A.color(0x172742),.092) end
  tile.TopSurface=Enum.SurfaceType.Studs
 end
 for _,i in ipairs({-1,1}) do
  local x=i*57
  local cliff=sky and 0x30246D or frost and 0x2577B7 or 0x914021
  block(field,x,0,z,14,20,10,cliff,true)
  block(field,x,9,z,14,3,10,turf)
  block(field,x,11,z,15,2,10,zone[4])
  for n=-1,1 do
   local h=2+(j*7+n*3)%5
   block(field,i*50,8-h*.5,z+n*3,1.6,h,2.9,turf)
  end
  if j%2==0 then
   for n=1,3 do
    local p=block(field,i*(44+n),-7,z+n,1.6,3+n,1.7,sky and 0xE16CFF or frost and 0xB6F9FF or 0xFFBF36,false,true)
    p.CFrame*=rot(.3*n,0,i*.25)
   end
  end
  if j%2==1 then
   pine(field,x,12,z)
   for k=0,1 do
    local col=k==0 and 0x74E0FA or 0x223452
    block(field,i*(49.9-k*.16),-7,z,.3,4,8-k,col,false,k==0)
    local arc=A.disc(field,V(i*(49.9-k*.16),-5,z),4-k*.5,.3,col,false,k==0)
    arc.CFrame=F(arc.Position)
   end
  end
 end
 if j%5==0 then
  for n=-1,1 do block(field,(-1)^j*48+n*7,27+math.abs(n)*-2,z,12,6,9,white) end
 end
end
for _,zone in ipairs(R.zones) do
 local edge=block(field,0,-8.94,-zone[3],99,.1,.32,white,false,true)
 if zone[2]>4 then sign(edge,zone[1].." • "..zone[2].." RANGE",6,260,85) end
end
local wall=block(plaza,0,7,-.4,180,18,.5,white,true)
wall.Transparency=1
for i=1,R.players do
 local side,z=R.plot(i)
 local m=A.model(plots,"Plot"..i)
 local x=side*31
 for _,dz in ipairs({-12,12}) do
  for j=0,7 do block(m,x+side*j*6,1.6,z+dz,.76,3.2,.76,wood,true) end
  for y=1,2 do block(m,side*52,y,z+dz,42,.51,.38,0xE89446,true) end
 end
 block(m,side*73,1,z,.7,2,24,wood,true)
 local gate=block(m,x,.08,z,8,.15,8,0x44ED89)
 local label=sign(gate,"OPEN PEN",7,235,64)
 label.TextColor3=A.color(0x71FF8A)
 local face=Instance.new("ImageLabel",label.Parent)
 face.BackgroundTransparency=1 face.Position=UDim2.fromScale(.5,-1)
 face.AnchorPoint=Vector2.new(.5,0) face.Size=UDim2.fromOffset(46,46)
 local pad=block(m,x,.1,z+8,7,.2,5,0xFFBD22)
 local cap=sign(pad,"",2,170,18)
 local buy=block(m,x,.1,z-8,6,.2,6,0xFFCF32)
 local cost=sign(buy,"",6,215,19)
 local ring=A.disc(m,V(side*23,.07,z-8),3.26,.14,0x54E5FF)
 A.disc(m,V(side*23,.16,z-8),2.91,.08,0x329EBB)
 W.plots[i]={m=m,side=side,z=z,label=label,face=face,cap=cap,cost=cost,ring=ring,gate=gate}
end
function W.refresh(p,reset)
 local a=W.plots[p.plot]
 local d=p.d
 a.label.Text=reset and "OPEN PEN" or p.user.DisplayName.." • "..#d.pens.."/"..d.slots.." 🐾\n+"..R.money(R.rate(d)).."/s"
 a.face.Image=reset and "" or "rbxthumb://type=AvatarHeadShot&id="..p.user.UserId.."&w=150&h=150"
 a.cap.Text=reset and "" or d.slots>=R.limit and "MAX" or "🐾 "..d.slots.." → "..(d.slots+2).."\n"..R.money(R.price(d.slots))
 local nextTier=R.training[d.gym+1]
 a.cost.Text=reset and "" or (d.gym>0 and "+"..R.training[d.gym][3].."/hit  " or "")..(nextTier and nextTier[1].." +"..nextTier[3].."\n"..R.money(nextTier[2]) or "MAX")
 if a.animals then a.animals:Destroy() end
 a.animals=A.model(a.m,"Residents")
 if not reset then
  for j,v in ipairs(d.pens) do
   local pet=A.animal(a.animals,v.s,math.min(1.26,.83*R.sizes[v.k][3]),v)
   pet:PivotTo(F(a.side*(39+9*((j-1)%4)),0,a.z-8+5.4*math.floor((j-1)/4))*rot(0,-a.side*math.pi/2,0))
   pet:SetAttribute("CatchId",v.id)
  end
 end
 if a.dummy then a.dummy:Destroy() end
 if reset then return end
 local m=A.model(a.m,"Dummy")
 a.dummy=m
 local c=R.training[math.max(1,d.gym)][4]
 for j=1,4 do A.disc(m,V(0,.15*j,0),.76,.1,0x465474) end
 block(m,0,2,0,.6,3,.6,c)
 block(m,0,2.28,0,5,.46,.58,c)
 for _,i in ipairs({-1,1}) do
  block(m,i*2.24,2.63,0,.23,1,.22,wood).CFrame*=rot(0,0,-i*.55)
  block(m,i*.65,2.78,0,.44,.7,.54,tan)
 end
 for j=0,3 do A.disc(m,V(0,3.83,j*.14),1.54-j*.35,j==0 and .57 or .36,j%2==0 and 0xEF3840 or white,true) end
 for _,i in ipairs({-1,1}) do block(m,i*.19,3.94,.63,.1,.16,.06,wood) end
 block(m,0,3.62,.63,.32,.07,.06,wood)
 if d.gym==0 then for _,part in m:GetChildren() do part.Transparency=.55 end end
 m:PivotTo(F(a.side*31,.18,a.z-8)*rot(0,-a.side*math.pi/2,0))
end
for _,side in ipairs({-1,1}) do
 local x=side*47
 block(plaza,x,1.5,5,15,3,5,wood,true)
 for j=-4,4 do block(plaza,x+j*1.7,6,5,1.72,.9,8,j%2==0 and white or side==-1 and 0xFF3541 or 0x21BF66).CFrame*=rot(.14,0,0) end
 for _,i in ipairs({-1,1}) do block(plaza,x+i*6,4,4,.6,5,.6,wood) end
 local desk=block(plaza,x,2.9,5,16,.35,6,tan)
 sign(desk,side==-1 and "HAT SHOP" or "SELL",3,148,65)
 if side==-1 then
  local h=A.hat(plaza,1,3) h.Name="ShopCap" h:PivotTo(F(x,7,5))
 else A.disc(plaza,V(x,9,5),2.55,.65,0xFFBC13,true,true) end
 for n=1,3 do block(plaza,x+side*(8+n*3),1.6,6,3,3,3,n%2==0 and wood or 0xFFBD44) end
end
for i,title in ipairs({"Income","Bank","Index","Animal Index","Daily"}) do
 local board=block(plaza,(i-3)*23,4,122,21,8,1,0x213757,true)
 W.boards[i]=sign(board,title,0,215,35)
end
return W
