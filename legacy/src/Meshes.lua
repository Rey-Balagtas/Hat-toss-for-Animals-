-- Keep geometry local so Studio clients can render unpublished meshes.
local server=game:GetService("RunService"):IsServer()
local tags=game:GetService("CollectionService")
local tag="HatTossMesh"
local assets=game:GetService("AssetService")
local data=require(script.Parent:WaitForChild("MeshData"))
local templates={}
local function build(name,d)
 local mesh=assert(assets:CreateEditableMesh(),"Mesh memory unavailable")
 local vertices,colors={},{}
 local v=d.vertices
 for i=1,#v,3 do
  table.insert(vertices,mesh:AddVertex(Vector3.new(v[i],v[i+1],v[i+2])))
 end
 local f=d.faces
 for i=1,#f,4 do
  local face=mesh:AddTriangle(vertices[f[i]],vertices[f[i+1]],vertices[f[i+2]])
  local rgb=f[i+3]
  if not colors[rgb] then
   colors[rgb]=mesh:AddColor(Color3.fromRGB(math.floor(rgb/65536),math.floor(rgb/256)%256,rgb%256),1)
  end
  mesh:SetFaceColors(face,table.create(3,colors[rgb]))
  mesh:SetFaceNormals(face,table.create(3,mesh:AddNormal()))
 end
 local content=Content.fromObject(mesh)
 local part=assets:CreateMeshPartAsync(content,{CollisionFidelity=Enum.CollisionFidelity.Box})
 return part
end

local function makePart(name,d)
 local part
 if server then
  -- Replicate placement, scale, attachments and welds independently of mesh content.
  part=Instance.new("MeshPart")
  local extent=Vector3.zero
  local v=d.vertices
  for i=1,#v,3 do
   extent=extent:Max(Vector3.new(v[i],v[i+1],v[i+2]):Abs())
  end
  part.Size=extent*2
  part:AddTag(tag)
 else
  part=build(name,d)
 end
 part.Name=name
 part.Anchored=true
 part.CanCollide=false
 part.CanTouch=false
 part.CanQuery=false
 part.Material=Enum.Material.SmoothPlastic
 part.Color=Color3.new(1,1,1)
 part.Position=d.center
 if name=="Head" then
  local anchor=Instance.new("Attachment")
  anchor.Name="HatAttachment"
  anchor.Position=Vector3.new(0,3.34,0)-d.center
  anchor.Parent=part
 end
 return part
end


local ok,err=pcall(function()
 for name,d in pairs(data) do templates[name]=makePart(name,d) end
end)
if not ok then
 warn("Mesh import failed",err)
 return false
end
if not server then
 local function render(part)
  local template=templates[part.Name]
  if template then
   local size=part.Size
   part:ApplyMesh(template)
   part.Size=size
  end
 end
 tags:GetInstanceAddedSignal(tag):Connect(render)
 for _,part in tags:GetTagged(tag) do render(part) end
end
return templates
