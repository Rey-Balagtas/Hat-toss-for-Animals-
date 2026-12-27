-- Run in a disposable Studio client after spawn, outside of a throw.
local S=game.ReplicatedStorage
local D,R=require(S.Director),require(S.Rules)
local player=game.Players.LocalPlayer
local camera=workspace.CurrentCamera
local initial=camera.CameraType
local samples=0
for h,s in ipairs({6,2,8,6,12,16,17,18}) do
 for _,skip in ipairs({false,true}) do
  local shot=D.new(player.Character,{Low=false,Reduced=false})
  local v=R.reward(s,h,false,{6,6,h==1 and 2 or 3})
  v.x=0 v.z=h>5 and 532 or h==5 and 405 or 153
  for _,t in ipairs({0,.42,2.34,2.9,3.58,4.85,6.09,6.75,7.24,7.64,7.84,8.16,9.8}) do
   shot:shot(v,t,false)
   if t==4.85 then
    assert(shot.props:FindFirstChild("HatchEgg") and #shot.cord:GetChildren()==36)
   end
   if t>=6.75 then assert(not shot.props:FindFirstChild("Stitches")) end
   if t==6.75 then assert(shot.grade.Brightness<0) end
   if t==7.64 then assert(shot.party and #shot.party>0) end
   if t==9.8 then assert((shot.hat:GetPivot().Position-shot.pet.Head.HatSocket.WorldPosition).Magnitude<.01) end
   samples+=1
   if skip and t==6.75 then break end
  end
  shot:close()
  assert(not camera:FindFirstChild("CrownFade") and not workspace:FindFirstChild("LocalShot"))
  assert(camera.CameraType==initial)
 end
end
return {samples=samples,hats=#R.hats}
