-- Caça às Estrelas — monta o mapa, as estrelas e o placar quando o servidor inicia.

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local mapa = Instance.new("Folder")
mapa.Name = "Mapa"
mapa.Parent = workspace

-- ---------------------------------------------------------------- utilidades
local function bloco(props: {[string]: any}): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in props do
		(p :: any)[k] = v
	end
	p.Parent = props.Parent or mapa
	return p
end

-- ---------------------------------------------------------------- céu e luz
Lighting.ClockTime = 0            -- noite: o céu mostra as estrelas
Lighting.Brightness = 2
Lighting.Ambient = Color3.fromRGB(90, 90, 120)
Lighting.OutdoorAmbient = Color3.fromRGB(110, 110, 140)
Lighting.FogEnd = 100000

-- ---------------------------------------------------------------- chão lunar
bloco({
	Name = "ChaoLunar",
	Size = Vector3.new(400, 4, 400),
	Position = Vector3.new(0, -2, 0),
	Material = Enum.Material.Slate,
	Color = Color3.fromRGB(150, 150, 158),
})

-- crateras: discos escuros afundados no chão
local rng = Random.new(42)
for _ = 1, 14 do
	local raio = rng:NextNumber(10, 26)
	local x, z = rng:NextNumber(-170, 170), rng:NextNumber(-170, 170)
	if math.abs(x) < 30 and math.abs(z) < 30 then continue end -- deixa a área do spawn livre
	bloco({
		Name = "Cratera",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.6, raio * 2, raio * 2),
		CFrame = CFrame.new(x, 0.05, z) * CFrame.Angles(0, 0, math.rad(90)),
		Material = Enum.Material.Slate,
		Color = Color3.fromRGB(105, 105, 112),
		CanCollide = false,
	})
end

-- ponto de nascimento
local spawn = Instance.new("SpawnLocation")
spawn.Name = "Base"
spawn.Anchored = true
spawn.Size = Vector3.new(12, 1, 12)
spawn.Position = Vector3.new(0, 0.5, 0)
spawn.Material = Enum.Material.DiamondPlate
spawn.Color = Color3.fromRGB(200, 205, 215)
spawn.Duration = 0
spawn.Parent = mapa

-- ---------------------------------------------------------------- trilha de plataformas até a "Lua"
local NEON_AZUL = Color3.fromRGB(80, 200, 255)
-- 12 degraus de 5.5 studs de altura e ~10 studs de distância (dá pra pular)
local alturaLua = 66 -- topo da Lua fica 4 studs acima do último degrau
local plataformas: {Vector3} = {}
for i = 1, 12 do
	local ang = i * 0.25
	local pos = Vector3.new(math.cos(ang) * 40, i * 5.5 - 1, math.sin(ang) * 40)
	table.insert(plataformas, pos)
	bloco({
		Name = "Plataforma" .. i,
		Size = Vector3.new(9, 1.2, 9),
		Position = pos,
		Material = Enum.Material.Metal,
		Color = Color3.fromRGB(170, 175, 190),
	})
	bloco({ -- borda brilhante
		Name = "Luz" .. i,
		Size = Vector3.new(9.2, 0.3, 9.2),
		Position = pos - Vector3.new(0, 0.7, 0),
		Material = Enum.Material.Neon,
		Color = NEON_AZUL,
		CanCollide = false,
	})
end

-- a "Lua": uma ilha flutuante redonda com gravidade baixa
local centroLua = Vector3.new(0, alturaLua, 0)
bloco({
	Name = "Lua",
	Shape = Enum.PartType.Cylinder,
	Size = Vector3.new(6, 70, 70),
	CFrame = CFrame.new(centroLua) * CFrame.Angles(0, 0, math.rad(90)),
	Material = Enum.Material.Slate,
	Color = Color3.fromRGB(215, 215, 220),
})
local zona = bloco({
	Name = "ZonaGravidadeBaixa",
	Size = Vector3.new(72, 80, 72),
	Position = centroLua + Vector3.new(0, 42, 0),
	Transparency = 1,
	CanCollide = false,
	CanQuery = false,
	CanTouch = false,
})
zona:SetAttribute("Gravidade", 35)

-- ---------------------------------------------------------------- placar
local function prepararJogador(player: Player)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local estrelas = Instance.new("IntValue")
	estrelas.Name = "Estrelas"
	estrelas.Value = 0
	estrelas.Parent = stats
	stats.Parent = player
end
Players.PlayerAdded:Connect(prepararJogador)
for _, p in Players:GetPlayers() do
	prepararJogador(p)
end

-- ---------------------------------------------------------------- estrelas
local AMARELO = Color3.fromRGB(255, 210, 60)
local estrelas: {BasePart} = {}

local function criarEstrela(pos: Vector3, valor: number)
	local e = bloco({
		Name = "Estrela",
		Size = Vector3.new(2.4, 2.4, 2.4) * (valor > 1 and 1.6 or 1),
		Position = pos,
		Material = Enum.Material.Neon,
		Color = valor > 1 and Color3.fromRGB(255, 120, 220) or AMARELO,
		CanCollide = false,
	})
	e:SetAttribute("Valor", valor)
	e:SetAttribute("Base", pos)
	local luz = Instance.new("PointLight")
	luz.Color = e.Color
	luz.Range = 12
	luz.Brightness = 2
	luz.Parent = e
	table.insert(estrelas, e)

	local pegando = false
	e.Touched:Connect(function(outro)
		if pegando or e.Transparency > 0.5 then return end
		local personagem = outro.Parent
		local player = personagem and Players:GetPlayerFromCharacter(personagem)
		if not player then return end
		pegando = true
		local stats = player:FindFirstChild("leaderstats")
		local contador = stats and stats:FindFirstChild("Estrelas") :: IntValue?
		if contador then contador.Value += valor end
		-- some e volta depois de 10 s
		e.Transparency = 1
		luz.Enabled = false
		task.delay(10, function()
			e.Transparency = 0
			luz.Enabled = true
			pegando = false
		end)
	end)
end

-- estrelas espalhadas pelo chão
for _ = 1, 10 do
	local x, z = rng:NextNumber(-150, 150), rng:NextNumber(-150, 150)
	criarEstrela(Vector3.new(x, 4, z), 1)
end
-- uma estrela em cada plataforma
for _, pos in plataformas do
	criarEstrela(pos + Vector3.new(0, 4, 0), 1)
end
-- estrelas raras (valem 5) na Lua
for i = 1, 3 do
	local ang = i * (math.pi * 2 / 3)
	criarEstrela(centroLua + Vector3.new(math.cos(ang) * 20, 7, math.sin(ang) * 20), 5)
end

-- giro e flutuação das estrelas
local tempo = 0
RunService.Heartbeat:Connect(function(dt)
	tempo += dt
	for i, e in estrelas do
		local base = e:GetAttribute("Base") :: Vector3
		local y = math.sin(tempo * 2 + i) * 0.5
		e.CFrame = CFrame.new(base + Vector3.new(0, y, 0)) * CFrame.Angles(tempo * 1.5, tempo * 2 + i, 0)
	end
end)
