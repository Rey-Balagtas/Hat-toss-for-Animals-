-- Execute the actual stage transitions. Geometry operations are placeholders.
local R=dofile("src/Rules.lua")
local modules={Rules=R,WaitForChild=function() return false end}
local function number() return 1 end
local function noop() end
local function instance(class)
 local obj={ClassName=class,CFrame=1,WorldCFrame=1,Play=noop,
  Destroy=function(self) assert(not self.dead) self.dead=true end,
  ScaleTo=function(self,s) assert(not self.dead and s>0) end,
  PivotTo=function(self) assert(not self.dead) end}
 return setmetatable(obj,{__newindex=function(self,key,value)
  rawset(self,key,value)
  if key=="Parent" and self.Name then value[self.Name]=self end
  if key=="Name" and self.Parent then self.Parent[value]=self end
 end})
end
local env=setmetatable({script={Parent=modules},require=function(x) return x end,
 Instance={new=instance},Enum={Material={},SurfaceType={},PartType={}},
 Vector3={new=number},CFrame={new=number,lookAt=number,Angles=number},Color3={fromRGB=number}
},{__index=_G})
modules.Art=assert(loadfile("src/Art.lua","t",env))()
local Capture=assert(loadfile("src/Capture.lua","t",env))()
local cam={ViewportSize={X=900,Y=600}}
for i,item in ipairs(R.catalog) do
 local pet=R.reward(item,1+i%12,5,"",1)
 local payload={pet=pet,grade="Perfect",bonus=5,x=0,d=20,z=item.z,card=1,count=2,new=true}
 local scene=Capture.start({},payload,0,0)
 for _,t in ipairs({0,0.4,0.6,1.2,1.72,2.1,2.3,2.6,6.6}) do
  local title,detail,odds,ready,done=scene.update(cam,t)
  assert((odds~="")==(t>=1.68))
  assert(ready==(t>=2.26) and done==(t>=6.5))
  if ready then
   assert(title:find(R.title(pet),1,true))
   assert(detail:find(R.hats[pet.h][1],1,true))
  end
 end
 local jump=Capture.start({},payload,0,0)
 assert(select(4,jump.update(cam,3)))
end
print("PASS: staged and skipped frames for "..#R.catalog.." species")
