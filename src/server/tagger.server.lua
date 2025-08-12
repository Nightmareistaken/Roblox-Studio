-- tagger.server.lua

local CollectionService = game:GetService("CollectionService")

local function tagParts(parent)
    for _, descendant in ipairs(parent:GetDescendants()) do
        if descendant:IsA("BasePart") then
            CollectionService:AddTag(descendant, "Swingable")
        end
    end
end

-- Tag all parts of the Baseplate as swingable
if workspace:FindFirstChild("Baseplate") then
    tagParts(workspace.Baseplate)
end

workspace.ChildAdded:Connect(function(child)
    if child:IsA("BasePart") then
        tagParts(child)
    end
end)
