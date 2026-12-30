local REPO = "CodeMorse11/Hao"

local function notify(text)
    warn("[Loader] " .. text)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", { Title = "TEST HUB", Text = text, Duration = 20 })
    end)
end

local function get(url)
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if ok then return body end
    return nil, tostring(body)
end

local listing, err = get("https://api.github.com/repos/" .. REPO .. "/git/trees/HEAD?recursive=1")
local ok, data = pcall(function() return game:GetService("HttpService"):JSONDecode(listing) end)
if not (ok and type(data) == "table" and type(data.tree) == "table") then
    return notify("Não li o repositório " .. REPO .. ": privado, vazio, nome errado ou limite do GitHub. " .. (err or ""))
end

local scripts, chosen = {}, nil
for _, item in ipairs(data.tree) do
    local path = item.type == "blob" and item.path
    local lower = path and path:lower()
    if lower and (lower:match("%.lua$") or lower:match("%.luau$") or lower:match("testhub")) and not lower:match("loader") then
        table.insert(scripts, path)
        if lower:match("testhub") then chosen = chosen or path end
    end
end
chosen = chosen or (#scripts == 1 and scripts[1]) or nil
if not chosen then
    if #scripts == 0 then return notify("Nenhum script no repositório: envie o TestHUB_Stable.lua") end
    return notify("Vários scripts, não sei qual abrir: " .. table.concat(scripts, ", "))
end

local encoded = chosen:gsub("[^%w%-%._~/]", function(c) return string.format("%%%02X", c:byte()) end)
local url = "https://raw.githubusercontent.com/" .. REPO .. "/HEAD/" .. encoded
local source, downloadError = get(url)
if not source or source:match("^404") then
    return notify("Falha ao baixar " .. chosen .. " " .. (downloadError or ""))
end
local run, syntaxError = loadstring(source)
if not run then return notify("O arquivo não é Lua válido: " .. tostring(syntaxError)) end
warn("[Loader] executando " .. url)
run()
