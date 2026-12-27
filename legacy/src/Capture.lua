
  if level==5 then
   local kg=math.floor((7+data.z*4)*size[3]^3+.5)
   label=size[1].."  •  "..kg.." kg  •  "..mutation[1].."  •  "..data.bonus.."× fit  •  "..pet.luck.."× luck"
  end
local A=require(script.Parent.Art)
local R=require(script.Parent.Rules)
local V,CF=Vector3.new,CFrame.new
local gold,mint,ink=0xFFD353,0x56FFDB,0x19304D
local Capture={}
local function unit(x) return math.clamp(x,0,1) end
local function smooth(v) return v*v*(3-2*v) end
local function chime(parent,speed)
 local ping=Instance.new("Sound")
 ping.SoundId="rbxasset://sounds/electronicpingshort.wav"
 ping.Volume=0.45
 ping.PlaybackSpeed=speed
 ping.Parent=parent
 ping:Play()
end
local function capsule(root,color)
 local m=A.model(root,"Brim ball")
 local function sphere(size,pos,c)
  local p=A.block(m,size,pos,c)
  p.Shape=Enum.PartType.Ball
 end
 sphere(V(3,3,3),V(),color)
 sphere(V(3.04,0.58,3.04),V(),ink)
 sphere(V(3.08,0.14,3.08),V(),gold)
 for _,side in ipairs({1,-1}) do
  sphere(V(1,1,0.36),V(0,0,side*1.46),ink)
  sphere(V(0.76,0.76,0.29),V(0,0,side*1.55),gold)
  A.block(m,V(0.29,0.29,0.12),V(0,0,side*1.69),mint,false,true)
 end
 return m
end
function Capture.start(parent,data,baseX,t)
 local pet=data.pet
 local root=A.model(parent,"Victory lap")
 local animal=A.animal(root,pet.name,1)
 local hatScale=pet.h==1 and 1 or 1.12
 local hat=A.hat(root,pet.h,hatScale)
 local origin=V(baseX+data.x,0,-data.d)
 local tint=R.hats[pet.h][5]
 local highlight=pet.m>1 and R.mutations[pet.m][3] or gold
 local ball,star
 local stage={data=data,root=root,at=t}
 local step=0
 local pulses={}
 local function shockwave(center,level)
  local pulse={at=stage.at,center=center,level=level}
  for i=1,24 do
   pulse[i]=A.block(root,V(1,0.09,0.16),center,level==5 and gold or level%2==0 and mint or highlight,false,true)
  end
  table.insert(pulses,pulse)
  return pulse
 end
 local function confetti(where)
  for i=1,18 do
   local angle=i*math.pi/9
   local p=A.block(root,V(0.2,0.48,0.1),where,({highlight,mint,gold,tint})[i%4+1],false,true)
   table.insert(stage,{p=p,v=V(math.cos(angle)*(3+i%4),5+i%7,math.sin(angle)*4)})
  end
 end
 function stage.update(cam,now)
  local age=now-stage.at
  local close=unit(age/0.56)
  local roll=unit((age-0.56)/1.7)
  local pop=math.max(0,age-2.26)
  local travel=12*(1-(1-roll)^2)
  local mark=origin-V(0,0,travel)
  local aspect=math.max(1,cam.ViewportSize.Y/cam.ViewportSize.X*0.88)
  local target=mark+V(0,2.1,0)
  local swing=math.sin(roll*math.pi)
  local offset=V(3+6*swing,2.8+1.8*swing,8-4*swing)*(1+0.48*roll)
  cam.FieldOfView=51+8*swing
  if close<1 then
   local scale=(1+(data.z-1)*0.04)*(1-0.93*smooth(unit((close-0.48)/0.52)))
   animal:ScaleTo(scale)
   animal:PivotTo(CF(origin+V(0,1.5*(1-scale/(1+(data.z-1)*0.04)),0)))
   hat:ScaleTo(scale*hatScale)
   hat:PivotTo(animal.Head.HatAttachment.WorldCFrame*CF(0,1.9*(1-unit(close*2))^2,0))
  elseif age<2.26 then
   if not ball then
    animal:Destroy()
    hat:Destroy()
    ball=capsule(root,tint)
   end
   local bounce=math.abs(math.sin(roll*math.pi*4))*(1-roll)*1.6
   ball:PivotTo(CF(mark+V(0,1.55+bounce,0))*CFrame.Angles(-travel/1.5,0,0))
   ball:ScaleTo(0.55+0.45*unit(roll*9)+0.17*unit((roll-0.88)/0.12))
  end
  local size=R.sizes[pet.k]
  local mutation=R.mutations[pet.m]
  local level=age<0.56 and 1 or age<1.12 and 2 or age<1.68 and 3 or age<2.26 and 4 or 5
  if step~=level then
   step=level
   shockwave(mark,level).at=now
   if level>1 then chime(root,0.58+level*0.225) end
  end
  for j=#pulses,1,-1 do
   local pulse=pulses[j]
   local u=unit((now-pulse.at)/0.69)
   local radius=0.5+(1-(1-u)^2)*(1.8+pulse.level*1.48)
   for i,p in ipairs(pulse) do
    local angle=i*math.pi/12
    p.CFrame=CF(pulse.center+V(math.sin(angle)*radius,0.21+0.47*u,math.cos(angle)*radius))*CFrame.Angles(0,angle,0)
    p.Size=V(radius*0.27,0.12,0.25)
    p.Transparency=u*u
    if u==1 then p:Destroy() end
   end
   if u==1 then table.remove(pulses,j) end
  end
  local heading=data.grade.."   /   "..data.bonus.."× fit luck"
  local detail=R.hats[pet.h][1].."   •   "..R.zones[data.z][1]
  if level==2 then
   heading=string.format("%.1f× TOTAL LUCK",pet.luck)
   detail=data.card>0 and R.cards[data.card][1].." card used" or "Hat luck × landing bonus"
  elseif level==3 then
   heading=string.upper(size[1]).."   /   "..size[2].."× income"
   detail="Size odds  ≈ 1 in "..pet.sizeOdds.."   •   "..pet.luck.."× mutation luck"
  elseif level==4 then
   heading=string.upper(mutation[1]).."   /   "..mutation[2].."× income"
   detail=size[1].." size   •   Mutation odds  ≈ 1 in "..pet.mutationOdds
  elseif level==5 then
   if not star then
    if ball then ball:Destroy() else animal:Destroy() hat:Destroy() end
    ball=nil
    star=A.animal(root,pet.name,1,pet)
    confetti(target)
    local disc=A.block(root,V(0.11,6.3,6.3),mark+V(0,0.1,0),highlight,false,true)
    disc.Shape=Enum.PartType.Cylinder
    disc.CFrame=disc.CFrame*CFrame.Angles(0,0,math.pi/2)
   end
   local growth=unit(pop/0.32)
   local final=size[3]
   star:ScaleTo(final*(0.1+0.9*smooth(growth)+0.35*math.sin(math.pi*growth)))
   star:PivotTo(CF(mark+V(0,0.17+1.4*math.sin(growth*math.pi),0))*CFrame.Angles(0,0.28+0.24*math.sin(pop*3),0))
   for i,v in ipairs(stage) do
    v.p.CFrame=CF(target+v.v*pop-V(0,8*pop*pop,0))*CFrame.Angles(pop*7,i,pop*4)
    v.p.Transparency=unit(pop-0.7)
   end
   local extra=pet.name=="Giraffe" and 1.25 or 1
   target=mark+V(0,2.15*final*extra,0)
   offset=V(3,2,9+3.5*smooth(unit(pop/0.55)))*math.max(1,final)*extra
   heading=(data.new and "NEW!   " or "")..R.title(pet)
   local base=R.tiers[R.byName[pet.name].tier][1]
   detail=base.." "..pet.name.."   •   "..R.money(pet.income).."/s   •   "..R.hats[pet.h][1]..(data.count>1 and "   +"..(data.count-1).." more" or "")
  end
  local eye=target+offset*aspect
  if data.d+travel<5.6+8*aspect then eye=target+V(-8,3,0)*aspect end
  cam.CFrame=CFrame.lookAt(eye,target)
  local tier=pet.odds>=10000 and "MYTHIC" or pet.odds>=1000 and "LEGENDARY" or pet.odds>=100 and "EPIC" or pet.odds>=20 and "RARE" or pet.odds>=5 and "UNCOMMON" or "COMMON"
  local label=tier.."   •   Size + mutation ≈ 1 in "..string.format("%.0f",pet.odds)
  return heading,detail,level>=4 and label or "",level==5,age>=6.5
 end
 return stage
end
return Capture
