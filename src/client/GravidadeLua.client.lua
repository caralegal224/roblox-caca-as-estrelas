-- Gravidade baixa enquanto o jogador está dentro da zona da Lua.
-- Roda no aparelho de cada jogador (a física do personagem é calculada localmente).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local GRAVIDADE_NORMAL = workspace.Gravity

local function dentro(parte: BasePart, pos: Vector3): boolean
	local local_ = parte.CFrame:PointToObjectSpace(pos)
	local meio = parte.Size / 2
	return math.abs(local_.X) <= meio.X and math.abs(local_.Y) <= meio.Y and math.abs(local_.Z) <= meio.Z
end

RunService.Heartbeat:Connect(function()
	local personagem = player.Character
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart") :: BasePart?
	local mapa = workspace:FindFirstChild("Mapa")
	local zona = mapa and mapa:FindFirstChild("ZonaGravidadeBaixa") :: BasePart?
	if not raiz or not zona then return end

	local alvo = GRAVIDADE_NORMAL
	if dentro(zona, raiz.Position) then
		alvo = zona:GetAttribute("Gravidade") or 35
	end
	if workspace.Gravity ~= alvo then
		workspace.Gravity = alvo
	end
end)
