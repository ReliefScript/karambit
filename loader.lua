-- =================================
-- Services
-- =================================

local cloneref = cloneref or function(Inst) return Inst end
for _, Name in {"Players", "ReplicatedStorage", "Workspace"} do
	local Get = game:GetService(Name)
	getfenv()[Name] = cloneref(Get)
end

-- ==============================
-- Interface
-- ==============================

local UI = getgenv().UI or loadstring(game:HttpGet("https://raw.githubusercontent.com/ReliefScript/mogware/refs/heads/main/main.lua"))()
if not getgenv().UI then
	getgenv().UI = UI
end

local Window = UI:Window()

-- ==============================
-- Variables & Functions
-- ==============================

local LocalPlayer = Players.LocalPlayer

local Thread = {
    Cache = {},
    Connections = {},
	Tables = {},
	MaidTables = {}
}
 
function Thread:New(Name, Callback)
    Thread.Cache[Name] = true
    
    task.spawn(function()
        while Thread.Cache[Name] do
            Callback()
        end
    end)
end
 
function Thread:Disconnect(Name)
    if Thread.Cache[Name] then
        Thread.Cache[Name] = nil
    end
end
 
function Thread:Maid(Name, Connection)
    if not Connection then return end
    Thread.Connections[Name] = Connection

	return Connection
end
 
function Thread:Unmaid(Name)
    local Found = Thread.Connections[Name]
    if not Found then return end
 
    Found:Disconnect()
    Thread.Connections[Name] = nil
end

function Thread:MaidTable(Name, Connection)
	if not Thread.MaidTables[Name] then
		Thread.MaidTables[Name] = {}
	end

	table.insert(Thread.MaidTables[Name], Connection)
end

function Thread:UnmaidTable(Name)
	if Thread.MaidTables[Name] then
		for _, C in Thread.MaidTables[Name] do
			C:Disconnect()
		end
		Thread.MaidTables[Name] = nil
	end
end

function Thread:Table(Name, Callback)
	if not Thread.Tables[Name] then
		Thread.Tables[Name] = {}
	end

	local T = true
	local NewIndex = #Thread.Tables[Name] + 1
	table.insert(Thread.Tables[Name], NewIndex, T)

	task.spawn(function()
        while Thread.Tables[Name] and Thread.Tables[Name][NewIndex] do
            Callback()
        end
    end)

	local Tree = {}

	function Tree:Disconnect()
		T = nil
	end

	return Tree
end

function Thread:Untable(Name)
	if Thread.Tables[Name] then
		for _, V in Thread.Tables[Name] do
			Thread.Tables[Name][_] = nil
		end
		Thread.Tables[Name] = nil
    end
end

-- ==============================
-- Main
-- ==============================

local Remotes = ReplicatedStorage.Remotes

do
	local Farm = Window:Tab("Farm")

	do
		local Section = Farm:Section("Auto Click")
		Section:Toggle("Enabled", function(Toggled)
			if Toggled then
				Thread:New("AutoClick", function()
					task.wait()

					local Character = LocalPlayer.Character
					if not Character then return end

					for _, Tool in Character:GetChildren() do
						if Tool:IsA("Tool") then
							Tool:Activate()
						end
					end
				end)
			else
				Thread:Disconnect("AutoClick")
			end
		end)
	end

	local Rebirth = Remotes.RebirthPlayer

	do
		local Section = Farm:Section("Auto Rebirth")
		Section:Toggle("Enabled", function(Toggled)
			if Toggled then
				Thread:New("AutoRebirth", function()
					task.wait()
					Rebirth:FireServer()
				end)
			else
				Thread:Disconnect("AutoRebirth")
			end
		end)
	end

	do
		local Section = Farm:Section("Karambit Dupe")

		local Amount = 100

		Section:TextBox("Amount", function(Text)
			local N = tonumber(Text)
			if N then
				Amount = N
			end
		end)

		Section:Button("Dupe", function()
			local Archive = {}

			local Char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
			local Hum = Char:WaitForChild("Humanoid")
			local Backpack = LocalPlayer.Backpack

			local function Drop()
				for _, Tool in Backpack:GetChildren() do
					if Tool:IsA("Tool") then
						Tool.Parent = workspace
					end
				end

				for _, Tool in Char:GetChildren() do
					if Tool:IsA("Tool") then
						Tool.Parent = workspace
					end
				end
			end

			for _ = 1, Amount do
				Drop()
				Char.ChildAdded:Wait()
			end

			for _, Tool in Workspace:GetChildren() do
				if Tool:IsA("Tool") then
					Hum:EquipTool(Tool)
				end
			end

			task.wait(0.2)

			for _, Tool in Backpack:GetChildren() do
				if Tool:IsA("Tool") then
					Tool.Parent = Char
				end
			end
		end)
	end
end
