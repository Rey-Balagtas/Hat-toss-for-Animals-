-- Run on a disposable Studio client. No live assets or accounts required.
local motion=require(game.ReplicatedStorage.Motion)
local run=game:GetService("RunService")
local count=0
motion.start()
for _,rig in {"R6","R15"} do
 local clips={"Idle","Run","HitReact","M1_1","M1_2","M1_3","M1_4"}
 if rig=="R6" then table.move({"Jump","Land","Walk","Fall"},1,4,8,clips) end
 local part=rig=="R6" and "Right Arm" or "RightUpperArm"
 for _,clip in clips do
  for _,phase in {0,.15,.45,.7,1} do
   local cf=motion.sample(rig,clip,part,phase)
   assert(cf.Position.Magnitude<10 and math.abs(cf.LookVector.Magnitude-1)<.001)
   assert(cf==motion.sample(rig,clip,part,phase))
   count+=1
  end
 end
 local model=game.Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType[rig])
 model:PivotTo(CFrame.new(0,4,28))
 model.HumanoidRootPart.Anchored=true
 model.Parent=workspace
 local shoulder=assert(model:FindFirstChild(rig=="R6" and "Right Shoulder" or "RightShoulder",true))
 local original=shoulder.Transform
 local function pose(kind,t)
  motion.pose(model,kind,t,false)
  run.PostSimulation:Wait()
  return shoulder.Transform
 end
 local first=pose("Throw",1.78)
 assert(first~=original and first~=pose("Throw",2.34),rig.." release")
 local again=pose("Throw",1.78)
 assert(first:AngleBetween(again)<.001,rig.." drift")
 assert(pose("Train",.45)~=pose("Train",.83))
 motion.clear(model)
 assert(shoulder.Transform==original,rig.." reset")
 model:Destroy()
end
return {samples=count,rigs=2}
