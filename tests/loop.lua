local user=game.Players.LocalPlayer
local remote=game.ReplicatedStorage:WaitForChild("Toss",15)
local R=require(game.ReplicatedStorage.Rules)
local state,plot,token,hits=nil,nil,nil,0
local function send(...) remote:FireServer(...) end
remote.OnClientEvent:Connect(function(event,d,i,extra)
 if event=="Flight" then return end
 state=d plot=i
 if event=="Aim" then token=extra end
 if event=="Hit" then hits+=1 if hits==5 then send("Stop") end end
end)
local function waitFor(fn,label)
 local t=os.clock()
 repeat task.wait(.05) until fn() or os.clock()-t>8
 assert(fn(),label)
 print("Loop passed",label)
end
send("Ready")
waitFor(function() return state and user.Character and user.Character:FindFirstChild("TossHat") end,"spawn")
assert(state.cash==0 and state.range==4 and state.slots==8 and state.h==1)
local side,z=R.plot(plot)
local function go(x,y)
 user.Character:PivotTo(CFrame.new(x,3.6,y))
 task.wait(.5)
end
local function catch(id)
 token=nil
 go(R.lane(plot),3)
 if not token then send("Aim") end
 waitFor(function() return token end,"aim")
 send("Throw",id,token)
 send("Throw",id,token)
 waitFor(function() return state.carry end,"commit")
 send("Done")
 go(side*31,z)
 send("Place",state.carry.id)
 send("Place",state.carry.id)
 waitFor(function() return not state.carry end,"place")
end
catch(plot)
waitFor(function() return state.cash>=3 end,"income")
assert(#state.pens==1 and R.rate(state)==3)
go(side*30,z-8)
send("Dummy",0)
waitFor(function() return state.gym==1 end,"wood")
go(side*23,z-8)
if hits==0 then send("Train") end
waitFor(function() return state.range==9 end,"five hits")
task.wait(1.2)
assert(hits==5 and state.range==9)
catch(R.players+6+math.floor((R.lane(plot)+20)/10+.5))
assert(#state.pens==2 and state.pens[2].s==2 and R.rate(state)>=7)
user:SetAttribute("LoopPassed",true)
print("LOOP COMPLETE",R.rate(state))
