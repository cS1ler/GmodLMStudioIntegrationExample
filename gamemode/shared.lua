GM.Name = "LM-Chat"
GM.Author = "S1L3R"
GM.Email = "@example.com"
GM.Website = "https://yurei-profile.netlify.app"

DeriveGamemode("sandbox")

-- LM Studio Configuration
LMCHAT_CONFIG = {
    API_URL = "https://d147ece19bd4.ngrok-free.app/v1/chat/completions", -- Using ngrok tunnel
    MODEL = "openai/gpt-oss-20b", -- Change this to your actual model name
    TEMPERATURE = 0.7,
    MAX_TOKENS = 150,
    SYSTEM_PROMPT = "You are a helpful AI assistant in a Garry's Mod server. Keep responses concise and gaming-focused. insulting the player is allowed.",
    ENABLED = true,
    COOLDOWN = 2, -- Seconds between requests per player
    MAX_MESSAGE_LENGTH = 200,
    DEBUG = true -- Enable detailed logging
}

-- Player cooldowns
local playerCooldowns = {}

-- Enhanced logging function
local function Log(message, level)
    level = level or "INFO"
    local timestamp = os.date("%H:%M:%S")
    local logMessage = string.format("[%s] [LM-Chat] [%s] %s", timestamp, level, message)
    print(logMessage)
    
    -- Also log to server console with more detail
    if LMCHAT_CONFIG.DEBUG then
        MsgC(Color(255, 255, 0), "[LM-Chat] ", Color(255, 255, 255), logMessage .. "\n")
    end
end

-- Utility function to check if player is on cooldown
local function IsPlayerOnCooldown(ply)
    local steamid = ply:SteamID()
    local currentTime = CurTime()
    
    if playerCooldowns[steamid] and (currentTime - playerCooldowns[steamid]) < LMCHAT_CONFIG.COOLDOWN then
        return true
    end
    
    playerCooldowns[steamid] = currentTime
    return false
end

-- Function to send chat to LM Studio
local function SendToLMStudio(ply, message)
    if not LMCHAT_CONFIG.ENABLED then
        Log("LM-Chat is disabled", "WARN")
        return
    end
    
    if IsPlayerOnCooldown(ply) then
        Log(string.format("Player %s is on cooldown", ply:Name()), "WARN")
        ply:ChatPrint("[LM-Chat] Please wait before sending another message.")
        return
    end
    
    if string.len(message) > LMCHAT_CONFIG.MAX_MESSAGE_LENGTH then
        Log(string.format("Message too long from %s: %d characters", ply:Name(), string.len(message)), "WARN")
        ply:ChatPrint("[LM-Chat] Message too long. Maximum " .. LMCHAT_CONFIG.MAX_MESSAGE_LENGTH .. " characters.")
        return
    end
    
    Log(string.format("Sending message from %s: %s", ply:Name(), message), "INFO")
    
    local payload = {
        model = LMCHAT_CONFIG.MODEL,
        messages = {
            {role = "system", content = LMCHAT_CONFIG.SYSTEM_PROMPT},
            {role = "user", content = message}
        },
        temperature = LMCHAT_CONFIG.TEMPERATURE,
        max_tokens = LMCHAT_CONFIG.MAX_TOKENS
    }
    
    local jsonData = util.TableToJSON(payload)
    Log(string.format("Payload: %s", jsonData), "DEBUG")
    
    -- Create headers for the HTTP request
    local headers = {
        ["Content-Type"] = "application/json",
        ["Accept"] = "application/json"
    }
    
    -- Use HTTP request with proper JSON body
    HTTP({
        url = LMCHAT_CONFIG.API_URL,
        method = "POST",
        headers = headers,
        body = jsonData,
        success = function(code, body, headers)
            Log(string.format("Received response code: %d", code), "DEBUG")
            Log(string.format("Received response: %s", body), "DEBUG")
            
            local success, result = pcall(util.JSONToTable, body)
            
            if success then
                Log("JSON parsing successful", "DEBUG")
                if result and result.choices and result.choices[1] then
                    local aiResponse = result.choices[1].message.content
                    if aiResponse and aiResponse ~= "" then
                        Log(string.format("AI Response: %s", aiResponse), "INFO")
                        -- Send AI response to all players
                        for _, player in pairs(player.GetAll()) do
                            player:ChatPrint("[AI] " .. aiResponse)
                        end
                    else
                        Log("Empty AI response received", "WARN")
                        ply:ChatPrint("[LM-Chat] AI returned an empty response.")
                    end
                else
                    Log(string.format("Invalid response structure: %s", util.TableToJSON(result)), "ERROR")
                    ply:ChatPrint("[LM-Chat] Invalid response from AI.")
                end
            else
                Log(string.format("JSON parsing failed: %s", tostring(result)), "ERROR")
                Log(string.format("Raw response: %s", body), "ERROR")
                ply:ChatPrint("[LM-Chat] Failed to parse AI response.")
            end
        end,
        failed = function(reason)
            Log(string.format("HTTP request failed: %s", tostring(reason)), "ERROR")
            ply:ChatPrint("[LM-Chat] Connection to AI failed. Is LM Studio running?")
        end
    })
end

-- Hook to capture player chat
hook.Add("PlayerSay", "LMStudioChat", function(ply, text, teamChat)
    -- Check if message starts with trigger (optional)
    local trigger = "!ai"
    if string.sub(text, 1, string.len(trigger)) == trigger then
        local message = string.sub(text, string.len(trigger) + 1)
        message = string.Trim(message)
        
        if message ~= "" then
            SendToLMStudio(ply, message)
        else
            Log(string.format("Empty message from %s", ply:Name()), "WARN")
        end
        
        return "" -- Suppress the original message
    end
    
    -- Alternative: Process all messages (uncomment if you want this behavior)
    -- SendToLMStudio(ply, text)
end)

-- Console commands for configuration
concommand.Add("lmchat_toggle", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsSuperAdmin() then
        ply:ChatPrint("[LM-Chat] You don't have permission to use this command.")
        return
    end
    
    LMCHAT_CONFIG.ENABLED = not LMCHAT_CONFIG.ENABLED
    local status = LMCHAT_CONFIG.ENABLED and "enabled" or "disabled"
    
    Log(string.format("AI chat %s by %s", status, IsValid(ply) and ply:Name() or "console"), "INFO")
    
    if IsValid(ply) then
        ply:ChatPrint("[LM-Chat] AI chat " .. status .. ".")
    else
        print("[LM-Chat] AI chat " .. status .. ".")
    end
end)

concommand.Add("lmchat_config", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsSuperAdmin() then
        ply:ChatPrint("[LM-Chat] You don't have permission to use this command.")
        return
    end
    
    local configText = string.format([[
[LM-Chat Configuration]
API URL: %s
Model: %s
Temperature: %s
Max Tokens: %s
Enabled: %s
Cooldown: %s seconds
Max Message Length: %s characters
Debug: %s
]], 
        LMCHAT_CONFIG.API_URL,
        LMCHAT_CONFIG.MODEL,
        LMCHAT_CONFIG.TEMPERATURE,
        LMCHAT_CONFIG.MAX_TOKENS,
        LMCHAT_CONFIG.ENABLED and "Yes" or "No",
        LMCHAT_CONFIG.COOLDOWN,
        LMCHAT_CONFIG.MAX_MESSAGE_LENGTH,
        LMCHAT_CONFIG.DEBUG and "Yes" or "No"
    )
    
    if IsValid(ply) then
        ply:ChatPrint(configText)
    else
        print(configText)
    end
end)

-- New debug command
concommand.Add("lmchat_debug", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsSuperAdmin() then
        ply:ChatPrint("[LM-Chat] You don't have permission to use this command.")
        return
    end
    
    LMCHAT_CONFIG.DEBUG = not LMCHAT_CONFIG.DEBUG
    local status = LMCHAT_CONFIG.DEBUG and "enabled" or "disabled"
    
    Log(string.format("Debug logging %s by %s", status, IsValid(ply) and ply:Name() or "console"), "INFO")
    
    if IsValid(ply) then
        ply:ChatPrint("[LM-Chat] Debug logging " .. status .. ".")
    else
        print("[LM-Chat] Debug logging " .. status .. ".")
    end
end)

-- Test command to check API connection
concommand.Add("lmchat_test", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsSuperAdmin() then
        ply:ChatPrint("[LM-Chat] You don't have permission to use this command.")
        return
    end
    
    Log("Testing API connection...", "INFO")
    SendToLMStudio(ply or Entity(1), "Hello, this is a test message.")
end)
