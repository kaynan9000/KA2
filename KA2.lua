-- [[ KA HUB | PREMIUM EDITION - RE-FIXED ]]
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VIM = game:GetService("VirtualInputManager")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Config = {
    Aimbot = false,
    FOV = 150,
    ESP = false,
    Clicking = false,
    ClickDelay = 0.01 -- Delay padrão para evitar bloqueio
}

local ClickCount = 0
local LastCPS = 0
local LastUpdate = tick()

-- JANELA PRINCIPAL
local Window = Rayfield:CreateWindow({
   Name = "KA Hub | Premium Edition",
   LoadingTitle = "Carregando...",
   LoadingSubtitle = "AutoClicker Pro",
   ConfigurationSaving = { Enabled = false }
})

local CombatTab = Window:CreateTab("Combate", 4483362458)

-- AUTO CLICKER TAB (MELHORADA)
local ClickTab = Window:CreateTab("Auto Clicker", 4483362458)

local CPSLabel = ClickTab:CreateLabel("CPS: 0")

ClickTab:CreateToggle({
   Name = "Ativar Auto Clicker",
   CurrentValue = false,
   Callback = function(Value)
      Config.Clicking = Value
      if Value then
          -- Iniciando loop em Thread separada para não travar a GUI
          task.spawn(function()
              while Config.Clicking do
                  local mousePos = UserInputService:GetMouseLocation()
                  -- Envia o clique (Down e Up)
                  VIM:SendMouseButtonEvent(mousePos.X, mousePos.Y, 0, true, game, 0)
                  VIM:SendMouseButtonEvent(mousePos.X, mousePos.Y, 0, false, game, 0)
                  
                  ClickCount = ClickCount + 1
                  
                  -- Se o delay for 0, usa o mínimo possível do motor
                  if Config.ClickDelay > 0 then
                      task.wait(Config.ClickDelay)
                  else
                      RunService.Heartbeat:Wait()
                  end
              end
          end)
      end
   end,
})

ClickTab:CreateSlider({
   Name = "Delay entre Cliques",
   Range = {0, 0.5},
   Increment = 0.01,
   Suffix = "seg",
   CurrentValue = 0.01,
   Callback = function(Value)
      Config.ClickDelay = Value
   end,
})

-- LOGICA DE COMBATE (AIMBOT)
CombatTab:CreateToggle({
   Name = "Aimbot",
   CurrentValue = false,
   Callback = function(Value) Config.Aimbot = Value end,
})

-- LOOP DE ATUALIZAÇÃO (RODA SEMPRE)
RunService.RenderStepped:Connect(function()
    -- Cálculo de CPS (Atualiza a cada segundo)
    if tick() - LastUpdate >= 1 then
        CPSLabel:Set("CPS Atual: " .. ClickCount)
        ClickCount = 0
        LastUpdate = tick()
    end

    -- Aimbot Logic
    if Config.Aimbot then
        local target = nil
        local dist = Config.FOV
        local mousePos = UserInputService:GetMouseLocation()

        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Head") then
                local pos, onScreen = Camera:WorldToViewportPoint(p.Character.Head.Position)
                if onScreen then
                    local magnitude = (Vector2.new(pos.X, pos.Y) - mousePos).Magnitude
                    if magnitude < dist then
                        dist = magnitude
                        target = p
                    end
                end
            end
        end

        if target then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Character.Head.Position)
        end
    end
end)

Rayfield:Notify({Title = "KA HUB", Content = "Pronto para uso!", Duration = 3})
