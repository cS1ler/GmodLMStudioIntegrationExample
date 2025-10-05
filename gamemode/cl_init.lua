include("shared.lua")

function GM:Initialize()
    chat.AddText(Color(0, 255, 0), "[LM-Chat] ", Color(255, 255, 255), "Welcome to LM-Chat!")
    chat.AddText(Color(255, 255, 0), "Use '!ai <message>' to chat with the AI")
end

-- Client-side chat enhancement
local function AddChatMessage(text)
    chat.AddText(Color(100, 200, 255), "[AI] ", Color(255, 255, 255), text)
end

-- Hook to enhance AI responses visually
hook.Add("OnPlayerChat", "LMStudioChatClient", function(ply, text, teamChat, dead)
    if string.sub(text, 1, 4) == "[AI]" then
        return true -- Let the server handle it
    end
end)
