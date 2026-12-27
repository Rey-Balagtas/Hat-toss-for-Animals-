-- Run from Studio edit mode with plugin permissions. Only the running test receives these changes.
local server=game.ServerScriptService.Game
local client=game.StarterPlayer.StarterPlayerScripts.Play
local oldServer,oldClient=server.Source,client.Source
local testServer=[=[
local test=game:GetService("StudioTestService")
task.delay(45,function() test:EndTest("Timeout") end)
local check=Instance.new("RemoteEvent")
check.Name="TestRace" check.Parent=Store
local ready,results={},{}
local count=0
check.OnServerEvent:Connect(function(player,event)
 if event=="ready" then
  if ready[player] then return end
  ready[player]=true count+=1
  local list=Players:GetPlayers()
  if #list==R.players and count==R.players then
   for _,u in list do
    local p=sessions[u]
    local side,z=R.plot(p.plot==1 and 2 or 1)
    root(p).CFrame=F(side*31,3,z)
   end
   task.wait(.6)
   check:FireAllClients("visit")
   task.wait(1)
   for _,u in list do
    local p=sessions[u]
    if #p.d.pens~=1 or p.d.pens[1].locked then test:EndTest("Visitor changed roster") return end
    root(p).CFrame=F(R.lane(p.plot),3.2,3)
   end
  end
 elseif event=="Catch" or event=="Retry" then
  results[player]=event
  local winners,losers,carry=0,0,0
  for u,outcome in pairs(results) do
   if sessions[u].d.carry then carry+=1 end
   if outcome=="Catch" then winners+=1 else losers+=1 end
  end
  if winners+losers==R.players then test:EndTest({plots=#W.plots,clients=count,winners=winners,retries=losers,pending=carry,visit="protected"}) end
 end
end)
]=]
local testClient=[=[
local rs=game.ReplicatedStorage
local check=rs:WaitForChild("TestRace")
local toss=rs:WaitForChild("Toss")
local me=game.Players.LocalPlayer
local plot
toss.OnClientEvent:Connect(function(e,d,i,token)
 if e=="Flight" then return end
 plot=i
 if e=="Aim" then toss:FireServer("Throw",9,token) end
 if e=="Catch" or e=="Retry" then check:FireServer(e) end
end)
check.OnClientEvent:Connect(function()
 toss:FireServer("Store","pet"..plot)
 toss:FireServer("Lock","pet"..(plot==1 and 2 or 1),true)
end)
toss:FireServer("Ready")
repeat task.wait(.1) until plot and me.Character and me.Character:FindFirstChild("TossHat")
check:FireServer("ready")
]=]
local fixture=[=[
d.catches=1 d.range=9 d.gym=1
local animal=R.reward(1,1,true)
animal.first=false animal.id="pet"..plot
d.pens={animal}
p.d=d p.tick=now()
]=]
server.Source=oldServer:gsub("p.d=d p.tick=now%(%)",function() return fixture end).."\n"..testServer
client.Source=testClient
local ok,result=pcall(function()
 return game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(6,"HatThrow")
end)
server.Source=oldServer client.Source=oldClient
assert(ok,result)
return result
