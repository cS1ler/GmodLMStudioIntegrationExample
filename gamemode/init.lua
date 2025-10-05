AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")

include("shared.lua")

function GM:Initialize()
    print("LM-Chat Gamemode Initialized!")
    print("LM Studio API URL: " .. LMCHAT_CONFIG.API_URL)
    print("Use '!ai <message>' in chat to talk to the AI")
    print("Admin commands: lmchat_toggle, lmchat_config")
end

-- Server-side initialization
function GM:PlayerInitialSpawn(ply)
    ply:ChatPrint("[LM-Chat] Welcome! Use '!ai <message>' to chat with the AI.")
end
