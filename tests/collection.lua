-- Run on a disposable Studio client instead of Play to inspect the full collection.
local A=require(game.ReplicatedStorage.Art)
local R=require(game.ReplicatedStorage.Rules)
local camera=workspace.CurrentCamera
local F,V=CFrame.new,Vector3.new
local gallery=A.model(workspace,"Felt Collection")
local function pad(x,y,w,col)
 A.block(gallery,V(w,.17,5),V(x,y-.09,0),col)
 A.block(gallery,V(w,.38,4.94),V(x,y-.36,0),0x203259)
end
A.block(gallery,V(70,48,1),V(0,207,-4),0x293C68)
local fits=0
for i=1,#R.hats do
 local x=(i-4.5)*4.9
 pad(x,217.7,4.77,R.hats[i][4])
 local hat=A.hat(gallery,i,1.29)
 hat:PivotTo(F(x,218.28,0)*CFrame.Angles(.24,-.42,-.1))
end
for s=1,#R.species do
 local x=((s-1)%6-2.5)*6.55
 local y=211.8-6*math.floor((s-1)/6)
 pad(x,y,6.32,s<=6 and 0x58DED2 or 0xFEAA7A)
 local m=A.animal(gallery,s,1)
 m:PivotTo(F(x,y,0)*CFrame.Angles(0,-.42,0))
 for h=1,#R.hats do
  local pet=A.animal(nil,s,1.6,{h=h,m=(s+h)%3+1})
  assert((pet[R.hats[h][1]]:GetPivot().Position-pet.Head.HatSocket.WorldPosition).Magnitude<.01)
  pet:Destroy() fits+=1
 end
end
game:GetService("RunService"):BindToRenderStep("Gallery",501,function()
camera.CameraType=Enum.CameraType.Scriptable
camera.FieldOfView=26
camera.CFrame=CFrame.lookAt(V(0,214,56),V(0,210,0))
camera.Focus=F(0,210,0)
end)
game.Players.LocalPlayer:SetAttribute("Fits",fits)
