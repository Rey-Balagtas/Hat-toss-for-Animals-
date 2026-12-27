local R=require(script.Parent.Rules)
local A=require(script.Parent.Art)
local audio=require(script.Parent.Audio)
local V,F,B=Vector3.new,CFrame.new,CFrame.Angles
local sin,cos,pi=math.sin,math.cos,math.pi
local function ramp(a,b,t) return math.clamp((t-a)/(b-a),0,1) end
local function ease(u) return u*u*(3-2*u) end
local function bez(a,b,c,d,u)
 local q=1-u
 return a*q^3+b*(3*u*q*q)+c*(3*u*u*q)+d*u^3
end
local Motion=require(script.Parent:WaitForChild("Motion"))
local D={}
D.__index=D
local function hide(o,hidden)
 if not o then return end
 for _,p in o:GetDescendants() do
  if p:IsA("BasePart") then p.LocalTransparencyModifier=hidden and 1 or 0 end
 end
end
function D.new(char,settings)
 local self=setmetatable({char=char,settings=settings,cam=workspace.CurrentCamera,props=A.model(workspace,"LocalShot")},D)
 self.root=char.HumanoidRootPart
 self.origin=self.root.CFrame
 self.fov=self.cam.FieldOfView self.subject=self.cam.CameraSubject self.mode=self.cam.CameraType
 return self
end
function D:close()
 if self.grade then self.grade:Destroy() end
 self.props:Destroy()
 hide(self.char:FindFirstChild("TossHat"),false)
 hide(self.char:FindFirstChild("Carried"),false)
 if self.entry and self.root.Parent then self.root.CFrame=self.origin end
 Motion.clear(self.char)
 if self.dummy and self.dummy.Parent then self.dummy:PivotTo(self.base) end
 self.cam.CameraType=self.mode self.cam.FieldOfView=self.fov
 if self.subject and self.subject.Parent then self.cam.CameraSubject=self.subject end
 audio.clear()
end
function D:look(pos,target,fov)
 self.cam.CameraType=Enum.CameraType.Scriptable
 self.cam.FieldOfView=fov
 self.cam.CFrame=CFrame.lookAt(pos,target)
 self.cam.Focus=F(target)
end
function D:ring(pos,col,size)
 if self.settings.Reduced or self.settings.Low then return end
 for j=1,16 do
  local p=A.block(self.props,V(.55,.09,.12),pos,col,false,true)
  local axis=F(pos)*B(0,j*pi/8,0)
  p.CFrame=axis*F(0,0,.45)
  game:GetService("TweenService"):Create(p,TweenInfo.new(.44),{CFrame=axis*F(0,.12,size),Transparency=1}):Play()
  game.Debris:AddItem(p,.5)
 end
end
function D:burst(pos,col,count)
 if self.settings.Low or self.settings.Reduced then return end
 for j=1,count do
  local a=j*2.4
  local p=A.block(self.props,V(.16,.27,.08),pos,col,false,true)
  local dir=V(math.cos(a)*3,1+j%4,math.sin(a)*3)
  game:GetService("TweenService"):Create(p,TweenInfo.new(.56),{CFrame=F(pos+dir)*B(a,0,a),Transparency=1}):Play()
  game:GetService("Debris"):AddItem(p,.6)
 end
end
-- Ground contact uses the actual floor, including the raised yellow approach.
function D:plant()
 if self.settings.Low or self.settings.Reduced then return end
 local ray=RaycastParams.new()
 ray.FilterType=Enum.RaycastFilterType.Include
 ray.FilterDescendantsInstances={workspace.HatThrowWorld.Plaza}
 local hit=workspace:Raycast(self.origin.Position,V(0,-8,0),ray)
 if not hit then return end
 local center=hit.Position+V(0,.04,0)
 for i=1,8 do
  local a=i*2.4
  local cf=F(center)*B(0,a,0)
  for k=1,3 do
   cf*=B(0,math.sin(i*9+k*2)*.59,0)*F(0,0,.35)
   local line=A.block(self.props,V(.13/k,.038,.8),center,0x753C1C)
   line.CFrame=cf line.CastShadow=false
   game.TweenService:Create(line,TweenInfo.new(.46),{Transparency=1}):Play()
   cf*=F(0,0,.35)
  end
  local dust=A.ball(self.props,center,V(.45,.36,.45),0xFFE6B6)
  dust.Transparency=.32 dust.CastShadow=false
  game.TweenService:Create(dust,TweenInfo.new(.48),{Position=center+V(math.sin(a)*2.5,.52,math.cos(a)*2.5),Transparency=1,Size=V(1.64,1.03,1.64)}):Play()
 end
end
function D:flip(t)
 local u=ease(ramp(.08,.83,t))
 self.entry=true
 local base=self.origin
 self.root.CFrame=base*F(0,3.4*sin(u*pi)-.38*sin(pi*ramp(.83,1.15,t)),0)*B(-2*pi*u,0,0)
 Motion.pose(self.char,"Flip",t,self.settings.Reduced)
 if t>.82 and not self.landed then
  self.landed=true self:ring(base.Position-V(0,3,0),0xFFF4CE,4) audio.play("Puff")
 end
 local k=ease(ramp(.78,1.15,t))
 self:look(base.Position+V(5,-2,5):Lerp(V(0,31,15),k),base.Position+V(0,1,-15*k),53)
 if t>=1.15 then self.entry=false self.root.CFrame=base Motion.clear(self.char) end
end
function D:cap(h,stitch)
 if self.hat then return end
 hide(self.char:FindFirstChild("TossHat"),true)
 self.hat=A.hat(self.props,h,1.04,stitch)
 local part=self.hat:FindFirstChildWhichIsA("BasePart")
 if not self.settings.Reduced and not self.settings.Low then
  for i=-1,1 do
   local a=Instance.new("Attachment",part)
   local b=Instance.new("Attachment",part)
   a.Position=V(i*.57,.13,1) b.Position=a.Position+V(.31,0,0)
   local tr=Instance.new("Trail",part)
   tr.Attachment0=a tr.Attachment1=b tr.Lifetime=.21 tr.LightEmission=1 tr.MinLength=.05 tr.FaceCamera=true
   tr.Color=ColorSequence.new(A.color(i==0 and R.hats[h][4] or i==1 and 0xFFFFFF or 0xFFCE39))
   tr.WidthScale=NumberSequence.new(1,0)
   tr.Transparency=NumberSequence.new(.03,1)
  end
 end
end
function D:train(t,d,dummy)
 self:cap(d.h,d.stitch)
 if not dummy then return end
 if self.dummy~=dummy then self.dummy=dummy self.base=dummy:GetPivot() end
 local start=self.char.Head.CFrame*F(0,.48,0)*B(0,pi,0)
 local goal=self.base*F(0,3.84,.78)
 local u=t<.45 and ease(ramp(.17,.45,t)) or 1-ease(ramp(.54,.94,t))
 Motion.pose(self.char,"Train",t,self.settings.Reduced)
 if not self.settings.Reduced then
  local mid=start.Position:Lerp(goal.Position,.5)
  self:look(mid+V(0,3.2,13)*math.max(1,self.cam.ViewportSize.Y/self.cam.ViewportSize.X),mid,50)
 end
 self.hat:PivotTo(start:Lerp(goal,u)*F(0,sin(u*pi)*1.21,0)*B(0,u*4*pi,.21*sin(u*pi)))
 dummy:PivotTo(self.base*B(-.21*sin(pi*ramp(.45,.86,t)),0,0))
 if t<.16 and not self.swish then self.swish=true audio.play("Release") end
 if t>.6 and self.swish then self.swish=false audio.play("Zip") end
end
-- Wind a continuous moving stitch around the box, then draw it up to the socket.
function D:lace(v,t,dest,scale)
 local u=ramp(3.56,6.62,t)
 if u<=0 or u>=1 then
  if self.cord then self.cord:Destroy() self.cord=nil end
  return
 end
 if not self.cord then
  self.cord=A.model(self.props,"Stitches")
  self.stitches={}
  for i=1,36 do
   local color=i%4==0 and 0xFFFBE1 or R.hats[v.h][4]
   local p=A.block(self.cord,V(.1,.1,.1),dest,color,false,true)
   if v.h==3 then p.Shape=Enum.PartType.Ball end
   self.stitches[i]=p
  end
 end
 local pull=ease(ramp(.76,1,u))
 local span=scale*((v.s==11 or v.s==12) and 1.34 or 1)
 for i,p in ipairs(self.stitches) do
  local f=i/36
  local a=2*pi*(u*1.7-f*1.55)
  local r=(2.05+.35*sin(pi*f)+(v.h==4 and 1.6*f or 0))*(1-.65*pull)
  local y=.23+2.95*(1-f)*(v.h==4 and .48 or 1)+pull*2
  if v.h==3 then y+=.53*sin(3*a) end
  p.Size=(v.h==3 and V(.2,.35,.2) or V(.21*r,.085,.09))*span
  p.CFrame=F(dest)*B(0,a,0)*F(0,math.max(.16,y)*span,r*span)*B(0,0,.16)
  p.Transparency=1-ramp(0,.12,u)*(1-pull)*ramp(f*.39,f*.39+.1,u)
 end
end

-- A local pose copy lands beside the egg. The live character stays at the launch line.
local function landing(self,t,dest,scale)
 if t<4.13 or t>=6.31 then
  if self.double then self.double:Destroy() self.double=nil end
  return
 end
 if not self.double then
  self.double=A.model(self.props,"Landing")
  self.limbs={}
  for _,p in self.char:GetDescendants() do
   if p:IsA("BasePart") and p.Archivable and p~=self.root and (p.Parent==self.char or p.Parent:IsA("Accessory")) then
    local copy=p:Clone()
    for _,o in copy:GetChildren() do
     if not (o:IsA("DataModelMesh") or o:IsA("Decal") or o:IsA("SurfaceAppearance")) then o:Destroy() end
    end
    copy.Anchored=true copy.CanCollide=false copy.CanTouch=false copy.CanQuery=false
    copy.LocalTransparencyModifier=0 copy.Parent=self.double
    self.limbs[p]=copy
   end
  end
 end
 local drop=ease(ramp(4.13,4.36,t))
 local side=dest.X< -38 and 1 or -1
 local height=self.char.Humanoid.HipHeight+self.root.Size.Y*.5
 if self.char.Humanoid.RigType==Enum.HumanoidRigType.R6 then height=3 end
 local ground=dest+V(side*(2.48*scale+1.42),0,1.5)
 if drop==1 and not self.touchdown then
  self.touchdown=true self:ring(ground+V(0,.09,0),0xFFF5CC,2.6)
  self:burst(ground+V(0,.24,0),0xDBB272,8)
 end
 local crouch=sin(pi*ramp(4.36,4.54,t))
 local pivot=F(ground+V(0,height+12*(1-drop)-.42*crouch,0))*B(-.16*crouch,side*1.19,0)
 for original,copy in self.limbs do
  if original.Parent then
   copy.CFrame=pivot*self.root.CFrame:ToObjectSpace(original.CFrame)
   copy.LocalTransparencyModifier=ramp(5.91,6.29,t)
  end
 end
end

-- The egg, silhouette and crown share a clock so skipping never leaves a tween running.
function D:reveal(v,t,dest,scale,quick)
 local rare=v.m>1 or v.k>=4
 local accent=v.m==3 and 0xCE76FF or v.m==2 and 0xFFD248 or R.hats[v.h][4]
 local center=dest+V(0,((v.s==11 or v.s==12) and 2.2 or 1.65)*scale,0)
 local reduced=self.settings.Reduced
 local full=not (reduced or self.settings.Low)
 local veil=not quick and not reduced and ease(ramp(6.32,6.66,t))*(1-ease(ramp(7.42,7.64,t))) or 0
 if veil>0 or self.grade then
  if not self.grade then
   self.grade=Instance.new("ColorCorrectionEffect")
   self.grade.Name="CrownFade"
   self.grade.Parent=self.cam
   self.outline=Instance.new("Highlight",self.props)
   self.outline.Adornee=self.pet
   self.outline.FillColor=A.color(0x100E29)
   self.outline.OutlineColor=A.color(accent)
  end
  self.grade.Brightness=-veil*(rare and .57 or .34)
  self.grade.Saturation=-veil*.56
  self.grade.Contrast=veil*.32
  self.grade.TintColor=Color3.new(1,1,1):Lerp(A.color(accent),veil*.53)
  self.outline.FillTransparency=1-veil*(reduced and .2 or .97)
  self.outline.OutlineTransparency=1-veil
 end
 local wrap=ease(ramp(3.87,4.14,t))*(1-ease(ramp(6.32,6.63,t)))
 local covered=wrap>.29
 if self.covered~=covered then
  self.covered=covered hide(self.pet,covered)
 end
 if wrap>0 then
  if not self.box then
   self.box=A.model(self.props,"HatchEgg")
   local hue=v.m==3 and 0x409CF3 or v.h==1 and 0x37C7B5 or R.hats[v.h][4]
   local rim=Instance.new("Highlight",self.box)
   rim.Adornee=self.box rim.FillTransparency=1 rim.OutlineColor=A.color(0x24142D)
   self.shell=rim
   -- Rounded stepped profile with a pale belt and raised studs.
   for i,w in {2,2.9,3.5,3.85,3.68,3.22,2.68,1.94,1.14} do
    local c=i==4 and 0xFFF9EA or i==9 and 0xFFF18F or hue
    for _,axis in {0,pi/4,pi/2,3*pi/4} do
     local p=A.block(self.box,V(w,.506,w*.42),V(0,(i-1)*.5+.25,0),c)
     p.CFrame*=B(0,axis,0)
     p.TopSurface=Enum.SurfaceType.Studs
     p.BackSurface=Enum.SurfaceType.Studs
     p.FrontSurface=Enum.SurfaceType.Studs
    end
   end
  end
  local pulse=ramp(5.54,6.19,t)
  local rock=reduced and 0 or (.064+.08*pulse)*sin(17*t)
  self.shell.FillColor=A.color(v.m==3 and 0xB783FF or 0xFFF089)
  self.shell.FillTransparency=1-pulse*.92
  self.box:ScaleTo(math.max(.05,scale*wrap*(1+.04*sin(t*13))))
  self.box:PivotTo(F(dest+V(0,pulse*scale*.81,0))*B(0,t*.8,rock))
 elseif self.box then self.box:Destroy() self.box=nil end
 if not full then return end
 if not quick then landing(self,t,dest,scale) end
 self:lace(v,t,dest,scale)
 if veil>0 or self.arcs then
  if not self.arcs then
   self.arcs={}
   for i=1,36 do
    self.arcs[i]=A.block(self.props,V(1,.1,.1),center, i%4==0 and 0xFFFAD4 or accent,false,true)
   end
  end
  if veil==0 then
   for _,p in ipairs(self.arcs) do p:Destroy() end
   self.arcs=nil
  end
  for i,p in ipairs(self.arcs or {}) do
   local a=i*pi/18+t*3
   local radius=scale*(4.6+2.22*sin(t*5))
   p.Size=V(radius*.19,scale*.25,scale*.25)
   p.CFrame=F(center)*B(.42,0,.32*sin(t*6))*B(0,a,0)*F(0,scale*1.45,radius)
   p.Transparency=1-veil
  end
 end
 if t>=5.78 and t<8.48 then
  if not self.sun then
   self.sun=A.model(self.props,"HatchFlare")
   local tint=v.m==3 and 0xC75CFF or 0xFFB02F
   for i=1,4 do
    local ball=A.ball(self.sun,V(),V(1,1,1)*(1.9+i*.84),i==1 and 0xFFFBE2 or tint)
    ball.Material=Enum.Material.Neon ball.Transparency=i==1 and 0 or .65+i*.065
    ball.CastShadow=false
   end
   for j=1,48 do
    local ray=A.block(self.sun,V(.11,.77,.08),V(),j%3==0 and tint or 0xFFFFE6,false,true)
    ray.CFrame=B(0,0,pi*j/24)*F(0,3+j%5*.17,0)
   end
  end
  local charge=ease(ramp(5.6,6.24,t))
  local flash=sin(pi*ramp(7.37,7.98,t))
  self.sun:ScaleTo(math.max(.01,(charge*1.44+1.51*flash)*(1-ease(ramp(7.71,8.48,t)))*scale))
  self.sun:PivotTo(F(center+V(0,1.21,-3.89)*scale)*B(0,0,t*2.1))
 elseif self.sun then self.sun:Destroy() self.sun=nil end
 if t<7.64 then return end
 local age=t-7.64
 if not self.party then
  self.party={} self.rays={}
  local colors={accent,0xFFF048,0xFF4389,0x50E2FF,0x83FF3F,0xAB57FF}
  for i=1,rare and 92 or 42 do
   local color=colors[i%#colors+1]
   local w=.41+(i%7)*.114
   self.party[i]=A.block(self.props,V(w,w,.038)*scale,center,color,false,i%6==0)
   self.party[i].CastShadow=false
  end
  if rare then
   for i=1,24 do
    self.rays[i]=A.block(self.props,V(.12,.15,.06),center,i%2==0 and accent or 0xFFFAE5,false,true)
   end
  end
 end
 local burst=1-(1-ramp(0,.68,age))^3
 for i,p in ipairs(self.party) do
  local a=i*2.4
  local fall=age*(age+.2)*(1.27+i%7*.174)
  local x=sin(a)*(5+i%9)*burst+.63*sin(a+age*5)
  local y=(3+i%8)*burst-fall
  p.CFrame=F(center+V(x,y,-1+cos(a)*3)*scale)*B(a+age*6,a,age*4)
  p.Transparency=ramp(1.76,2.29,age)
 end
 for i,p in ipairs(self.rays) do
  local length=(1.3+i%4*.66)*scale*burst
  p.Size=V((.24+.1*(i%3))*scale,math.max(.05,length),.07)
  p.CFrame=F(center+V(0,0,-3.6)*scale)*B(0,0,i*pi/12+age*.37)*F(0,length/2+scale*1.6,0)
  p.Transparency=.22+.78*ramp(.42,1.56,age)
 end
end
function D:shot(v,t,quick)
 local cam=self.cam
 local reduced=self.settings.Reduced
 local dest=V(v.x,-9,-v.z)
 local start=self.origin
 local info=R.hats[v.h]
 local prev=self.prev or -1
 self.prev=t
 local function crossed(k) return prev<k and t>=k end
 if not self.pet then
  self:cap(v.h,v.stitch)
  self.pet=A.animal(self.props,v.s,1)
  self.pet:PivotTo(F(dest))
  self.ears={}
  for _,p in self.pet:GetChildren() do
   if p.Name=="Ear" or p.Name=="InnerEar" then
    local side=math.sign(p.Position.X-dest.X)
    local hinge=F(side*1.05,v.s==2 and 2.24 or p.Position.Y-dest.Y-p.Size.Y*.32,-.31)
    self.ears[p]={side,hinge,hinge:ToObjectSpace(F(dest):ToObjectSpace(p.CFrame))}
   end
  end
  self.wings={}
  for _,w in self.pet:GetChildren() do if w.Name=="Wing" then self.wings[w]=math.sign(w.Position.X-dest.X) end end
  self.mix=not quick and v.s==1 and v.k==4 and v.m==2 and v.h==1 and not reduced and self.settings.Music and self.settings.SFX and audio.play("Starspin",1,"Music")
 end
 hide(self.char:FindFirstChild("Carried"),true)
 local function cue(key,n) if not self.mix then audio.play(key,n) end end
 local scale,stage=1,1
 for i=2,v.k do
  local beat=4.66+(i-2)*1.31/math.max(2,v.k-2)
  if t>=beat then
   local size=R.sizes[i]
   local u=ramp(beat,beat+.32,t)
   scale=R.sizes[i-1][3]+(size[3]-R.sizes[i-1][3])*ease(u)+.07*size[3]*sin(pi*u)
   stage=i
   if crossed(beat) then self:ring(dest+V(0,.16,0),size[4],scale*3) cue("Pop",.78+i*.14) end
  end
 end
 local motion=reduced and 0 or 1
 local impact=motion*sin(pi*ramp(3.56,4.08,t))
 local hop=motion*sin(pi*ramp(7.74,8.52,t))*(v.s==6 and .16 or v.s==2 and 1.36 or v.s==1 and .7 or .53)
 local shake=motion*sin(14*(t-7.87))*sin(pi*ramp(7.87,8.96,t))
 local turn=v.s==6 and .44*shake or v.s==12 and .18*shake or .06*shake
 scale*=1-.09*sin(pi*ramp(7.64,7.9,t))
 self.pet:ScaleTo(scale)
 local tumble=motion*ease(ramp(3.56,3.89,t))*(1-ramp(4.05,4.32,t))
 self.pet:PivotTo(F(dest+V(-1.1*impact,hop*scale+impact*.85,0))*B(0,.15*sin(t*4)+turn,.05*hop+1.35*tumble))
 if crossed(3.56) then
  cue("Tok",.72) self:ring(dest+V(0,.12,0),0xFFFFFF,6)
  self:burst(dest+V(0,1.44,0),0xFFEFAB,19)
 end
 for ear,data in pairs(self.ears) do
  local side,hinge,offset=table.unpack(data)
  local delay=side==1 and .17 or 0
  local fold=sin(pi*ramp(7.51+delay,8.23+delay,t))
  local spring=sin(pi*ramp(8.23+delay,8.56+delay,t))
  local tilt=motion*side*(.28*spring-.78*fold)*(v.s==6 and .32 or 1)
  ear.CFrame=self.pet:GetPivot()*F(hinge.Position*scale)*B(0,0,tilt)*F(offset.Position*scale)*offset.Rotation
 end
 for w,i in pairs(self.wings) do
  local cf=self.pet:GetPivot()
  w.CFrame=cf*F(1.18*i*scale,(v.s==11 and 2.92 or 1.29)*scale,-.08*scale)*B(0,0,i*sin(t*16)*.61)
 end
 local blink=sin(pi*ramp(8.05,8.23,t))
 if t>7.64 and not self.eyesRestored then
  self.eyesRestored=t>=8.23
  for _,p in self.pet:GetChildren() do
   if p.Name=="Eye" then p.Size=V(.25,.34-.29*blink,.09)*scale
   elseif p.Name=="Glint" then p.Transparency=blink end
  end
 end
 self:reveal(v,t,dest,scale,quick)
 local socket=self.pet.Head.HatSocket.WorldCFrame
 local function orbit(u)
  -- Adapt the kit's 1.68-second spiral to the animal's ground position and size.
  if quick then
   local a=2*pi*u
   return dest+V(3.1*sin(a),2.3+.58*sin(2*a),3.1*cos(a))*scale
  end
  if v.h==1 then
   local seconds=2.76*u
   local theta=2*pi*seconds/1.68
   local radius=math.max(3.5+.57*seconds,2.25*scale)
   local height=math.max(2.13+.96*seconds,1.55*scale)+.73*sin(2*theta+.12)
   return dest+V(radius*sin(theta),height,radius*cos(theta))
  end
  local a=u*2*pi*(1+math.min(2,v.k-1)*.5)+.6
  local radius=(v.h==4 and 4.15 or 3.27)*scale*(1-.23*ease(u))
  return dest+V(radius*sin(a),scale*(2.4+.59*sin(a*2)+(v.h==3 and 1.4*sin(a) or v.h==4 and 1.12*cos(a) or 0)),radius*cos(a))
 end
 local wind=ease(ramp(.18,.74,t))
 Motion.pose(self.char,"Throw",t,reduced)
 local hatCF
 local release=start*F(1.25,.43,-2.24)
 if crossed(2.34) then
  self:burst(start.Position-V(.5,2.7,0),0xFFF2B7,7)
 end
 local head=self.char.Head
 local worn=head.CFrame*F(0,head.Size.Y*.46,0)*B(0,pi,0)
 local fit=math.max(1,cam.ViewportSize.Y/math.max(1,cam.ViewportSize.X))
 if crossed(.39) then cue("Grip") end
 if crossed(.78) then cue("Wind") end
 if crossed(2.34) then cue("Release",({1,1.24,.88,.77,.66,1.36,1.57,.81})[v.h]) cue("Flight",quick and 1.8 or 1) self:ring(release.Position,info[4],3) end
 if t<2.34 then
  local hand=self.char:FindFirstChild("RightHand") or self.char:FindFirstChild("Right Arm")
  local grip=hand and (hand.CFrame*F(0,-hand.Size.Y*.45,-.5))+start.RightVector*.47+V(0,.36,0) or start*F(1.8,.1,1)
  if crossed(.39) then self:burst(worn.Position+start.LookVector,0xFFF68B,5) end
  local flip=reduced and 0 or ramp(0,.74,t)
  local lift=sin(flip*pi)
  hatCF=worn*B(2*pi*flip,0,0)
  hatCF=(hatCF:Lerp(grip,wind)+V(0,4.15*lift,0))*B(0,flip*2*pi,-.2*sin(t*4))
  if crossed(1.86) then
   cue("Step",.69) self:plant()
   self:burst(start.Position-V(0,2.55,0),0xC39E62,12)
   self:ring(start.Position-V(0,2.59,0),0xFFDE85,3.1)
  end
  hatCF=hatCF:Lerp(release,ease(ramp(2.13,2.34,t)))
  if not reduced then
   local pan=ease(ramp(.39,1.13,t))
   local pull=ease(ramp(1.87,2.34,t))
   local intro=1-ease(ramp(0,.69,t))
   local lens=V(1.2-5.1*pan,-2.44+4.21*pan,-8.8-2.2*pan-6*pull)*fit
   local stomp=sin(pi*ramp(1.85,2.08,t))
   self:look((start*F(lens)).Position,start.Position+V(0,.26+5.9*intro+1.52*lift-.22*stomp,0),47+7*pull)
  end
 elseif t<7.64 then
  local point
  if crossed(6.35) and not quick then cue("Wind",.7) end
  if t<3.56 then
   local u=ramp(2.34,3.56,t)
   local reach=(release.Position-dest).Magnitude
   local height=math.clamp(reach*.113,2.4,23)
   local hit=dest+V(0,1.92,0)
   point=release.Position:Lerp(hit,u)+V(2.2*sin(pi*u),height*sin(pi*u)*(1-u*.68),0)
   if v.h==6 then
    point+=V(0,2.4*math.abs(sin(3*pi*u)),0)
   elseif v.h==7 then
    point+=V(3*sin(2*pi*u)*sin(pi*u),.8*sin(4*pi*u),0)
   elseif v.h==8 then
    point+=V(0,3.25*sin(pi*u),0)
   elseif v.h==2 then
    local bounce=math.abs(sin(2.5*pi*u))
    local floor=math.min(point.Y,dest.Y+.48+9*(1-ease(ramp(0,4,-point.Z))))
    point=V(point.X,floor+(point.Y-floor)*bounce,point.Z)
    if crossed(2.828) or crossed(3.316) then self:burst(point,0xABEE5D,9) cue("Step",1.3) end
   end
   if not reduced then
    local aim=dest-release.Position
    local yaw=math.atan2(-aim.X,-aim.Z)
    local eye=point+B(0,yaw,0):VectorToWorldSpace(V(2.25+.69*sin(5*u),1.32,6.4))*fit
    if eye.Z>-.5 and eye.Y<1.5 then eye=V(eye.X,1.5,eye.Z) end
    -- Pull back over the checkered line, then follow the hat between the cliffs.
    local chase=ease(ramp(0,.24,u))
    local shoulder=start.Position+V(0,2.55,11)*fit
    local focus=start.Position+V(0,1.7,-54)
    local pos=shoulder:Lerp(eye,chase)
    pos=V(math.clamp(pos.X,-51,51),pos.Y,pos.Z)
    local ahead=point+B(0,yaw,0):VectorToWorldSpace(V(1.33,-.24,-2))
    self:look(pos,focus:Lerp(ahead,chase),64-7*chase)
    if not self.settings.Low then
     if not self.wake then
      self.wake=A.model(self.props,"Slipstream")
      for j=1,32 do
       local p=A.block(self.wake,V(.32,.065+.06*(j%8)/8,.09),V(),j%8<5 and 0xFFFFFF or info[4],false,true)
       p.CFrame=B(0,0,j*pi/16)*F(0,1.55,0)
       p.Transparency=(j%8)*.085
      end
     end
     self.wake:PivotTo(F(point)*self.cam.CFrame.Rotation*B(.18,.26,t*14))
    end
   end

  elseif t<6.32 then point=(dest+V(0,1.92,0)):Lerp(orbit(ramp(3.56,6.32,t)),ease(ramp(3.56,3.84,t)))
  else
   local u=.83*ease(ramp(6.32,7.12,t))+.17*ease(ramp(7.4,7.64,t))
   point=bez(orbit(1),dest+V(-4,7,1)*scale,socket.Position+V(0,6*scale,0),socket.Position,u)
   if v.h==5 then self.hat:ScaleTo(math.max(.05,1- .95*sin(pi*u))) end
  end
  if v.h==8 and crossed(7.39) then self:burst(socket.Position+V(0,2*scale,0),0xFFF28C,16) end
  if (v.h==3 or v.h==7) and t>3.6 and math.floor(prev*5)~=math.floor(t*5) then self:ring(point,info[4],.75) end
  if v.h==5 and crossed(6.46) then self:burst(point,0xEDB6FF,22) end
  local a=t-2.34
  local bank=v.h==4 and .64 or v.h==1 and .13 or .29
  hatCF=F(point)*B(0,2*pi*(3.5*a-.29*a*a),bank*sin(6*t)+.58*sin(pi*ramp(2.34,3.56,t)))
  local k=ease(ramp(7.4,7.64,t))
  if t>6.85 then
   hatCF=hatCF:Lerp(F(point)*B(0,pi*(1-k),.105),ease(ramp(6.85,7.12,t)))
  end
  hatCF=hatCF:Lerp(socket,k)
  if k>0 then self.hat:ScaleTo(1.04+(.96*scale-1.04)*k) end
 else
  if crossed(7.64) then
   if self.pet:FindFirstChild("Tuft") then self.pet.Tuft:Destroy() end
   if v.m>1 then
    A.finish(self.pet,v.m)
    self:burst(socket.Position,v.m==2 and 0xFFCB33 or 0xFF70EA,24)
   end
   self:ring(dest+V(0,.21,0),0xFFCF31,5*scale)
   cue("Crown")
   cue(({"Bell","Puff","Pop","Tok","Zip","Pop","Zip","Bell"})[v.h],v.h==5 and .68 or 1.15)
  end
  if crossed(7.83) then cue(({"Ping","Step","Bell","Tok","Puff","Puff","Tick","Crown"})[v.h],({1.26,.94,1.48,.82,.63,1.38,1.67,.93})[v.h]) end
  if crossed(8.07) and not quick then cue("Bell",({1.5,1.125,1.68,1,.75,1.47,1.8,1.23})[v.h]) end
  if crossed(8.35) then cue("Ping",({2,1.5,1.88,1.33,1,1.75,2,1.52})[v.h]) end
  if v.m==3 then
   for _,p in self.pet:GetChildren() do
    if p.Name=="Head" or p.Name=="Ear" or p.Name=="Coat" or p.Name=="Wing" then p.Color=Color3.fromHSV((p.Position.Y*.11+t*.57)%1,.69,1) end
   end
  end
  local tip=reduced and 0 or sin(pi*ramp(7.64,8.3,t))*(v.s==1 and 1.23 or .86)
  local nod=reduced and 0 or sin(pi*ramp(8.3,8.94,t))
  self.hat:ScaleTo(scale*.96)
  hatCF=socket*F(0,scale*(-.36*tip+.18*nod),0)*B(.48*tip-.19*nod,0,.17*nod+.16*shake)
  if not reduced and not self.settings.Low and t<8.86 then
   if not self.thread then self.thread=A.ball(self.props,socket.Position,V(.27,.27,.27),info[4]) self.thread.Material=Enum.Material.Neon end
   local u=ramp(7.94,8.86,t)
   self.thread.Position=bez(socket.Position,socket.Position+V(4,8,0),worn.Position+V(-3,6,0),worn.Position,u)
  elseif self.thread then self.thread:Destroy() self.thread=nil end
  if t>8.86 then hide(self.char:FindFirstChild("TossHat"),false) end
 end
 if self.wake and t>=3.56 then self.wake:Destroy() self.wake=nil end
 self.hat:PivotTo(hatCF)
 if reduced or t>=3.56 then
  local radius=reduced and R.sizes[v.k][3] or scale
  local climb=sin(pi*ramp(3.56,6.7,t))
  local eclipse=not quick and not reduced and sin(pi*ramp(6.35,7.59,t)) or 0
  local wide=reduced and 15 or 11.2+2.3*ease(ramp(7.51,7.98,t))+8*eclipse
  local center=dest+V(0,((v.s==11 or v.s==12) and 2.68 or 2.05)*radius,0)
  local angle=reduced and .22 or .36*cos(t*.88)*(1-ease(ramp(7.54,7.97,t)))
  local distance=wide*radius*fit
  local room=math.clamp((-center.Z-3)/distance,0,1)
  if cos(angle)>room then
   angle=(center.X>0 and -1 or 1)*math.acos(room)
  end
  local delta=V(sin(angle)*distance,(reduced and 3 or 3+4*climb-3.65*ease(ramp(6.12,7.5,t)))*radius,cos(angle)*distance)
  if math.abs(center.X+delta.X)>47 then delta=V(-delta.X,delta.Y,delta.Z) end
  local eye=center+delta+V(0,7*eclipse*radius,0)
  eye=V(math.clamp(eye.X,-50,50),eye.Y,eye.Z)
  self:look(eye,center+V(0,(.34+.26*ease(ramp(7.48,7.88,t)))*radius,0),52)
 end
 return stage
end
return D
