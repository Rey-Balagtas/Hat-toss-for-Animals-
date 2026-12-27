local S=game.ReplicatedStorage
local D=require(S.Director)
local R=require(S.Rules)
local c=game.Players.LocalPlayer.Character
local cam=workspace.CurrentCamera
local initial=cam.CameraType
local fov=cam.FieldOfView
local total,off,blocked=0,0,0
local ray=RaycastParams.new()
ray.FilterType=Enum.RaycastFilterType.Include
ray.FilterDescendantsInstances={workspace.HatThrowWorld}
for n=1,20 do
 local reduced=n%4==0
 local shot=D.new(c,{Reduced=reduced,Low=n%2==0})
 local v=R.reward(1,1,false,({{6,4,2},{1,1,1},{6,6,3}})[n%3+1])
 v.x=-17.5 v.z=14
 local stages={}
 for i=0,100 do
  local t=i/10
  local word=shot:shot(v,t,n%2==0)
  if word~="" then stages[word]=true end
  if t>=3.6 then
   local pos=shot.hat:GetPivot().Position
   local _,on=cam:WorldToViewportPoint(pos)
   if not on then off+=1 end
   if workspace:Raycast(cam.CFrame.Position,pos-cam.CFrame.Position,ray) then blocked+=1 end
   total+=1
  end
 end
 assert((shot.hat:GetPivot().Position-shot.pet.Head.HatSocket.WorldPosition).Magnitude<.01)
 for i=2,6 do assert((stages[string.upper(R.sizes[i][1]).."!"]==true)==(i<=v.k)) end
 shot:close()
 assert(not workspace:FindFirstChild("LocalShot") and cam.CameraType==initial and cam.FieldOfView==fov)
 if n%4==0 then task.wait() end
end
return {samples=total,offscreen=off,obstructions=blocked}
