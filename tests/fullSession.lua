-- Studio edit only. Append test drivers to a disposable copy and restore sources on exit.
local server=game.ServerScriptService.Game
local client=game.StarterPlayer.StarterPlayerScripts.Play
local before,play=server.Source,client.Source
server.Source=before..[=[
local test=game:GetService("StudioTestService")
local driver=Instance.new("RemoteEvent")
driver.Name="SessionTest" driver.Parent=Store
local ready,done={},{}
local function count(map) local n=0 for _ in pairs(map) do n+=1 end return n end
task.delay(80,function() test:EndTest({timeout=true,ready=count(ready),done=count(done)}) end)
driver.OnServerEvent:Connect(function(u,event)
 local p=sessions[u]
 if event=="ready" then
  ready[p.plot]=true
  if count(ready)==6 then
   for _,s in pairs(sessions) do root(s).CFrame=F(R.lane(s.plot),3.5,3) end
  end
 elseif event=="place" then
  local side,z=R.plot(p.plot)
  root(p).CFrame=F(side*31,3.5,z)
 elseif event=="done" then
  if R.rate(p.d)==3 and #p.d.pens==1 and not p.d.carry then done[p.plot]=true end
  if count(done)==6 then test:EndTest({plots=#W.plots,cap=Players.MaxPlayers,firstCatches=count(done),income=18}) end
 end
end)
]=]
client.Source=play..[=[
local driver=S:WaitForChild("SessionTest")
repeat task.wait(.15) until root and d and character:FindFirstChild("TossHat")
driver:FireServer("ready")
repeat task.wait(.1) until mode=="Aim"
focus=plot throw()
repeat task.wait(.15) until mode=="Explore" and d.carry and not workspace:FindFirstChild("LocalShot")
driver:FireServer("place")
repeat task.wait(.1) until (root.Position-V(side*31,3,z)).Magnitude<5
task.wait(.45)
send("Place",d.carry.id)
repeat task.wait(.1) until #d.pens==1 and not d.carry
driver:FireServer("done")
]=]
local ok,result=pcall(function() return game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(6,"SixCatch") end)
server.Source=before client.Source=play
assert(ok,result)
return result
