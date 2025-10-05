# LM-Chat Gamemode for Garry's Mod

A Garry's Mod gamemode that integrates with LM Studio to provide AI-powered chat responses in-game.

**disclaimer** please **DO NOT** use unsafe models and hook this up to a public server.

## Features

- AI-powered chat responses using LM Studio
- In-game chat integration with `!ai` trigger
- Player cooldown system to prevent spam
- Configurable settings via console commands
- Debug logging for troubleshooting
- Admin-only configuration commands

## Prerequisites

### Required Software

- Garry's Mod (Server or Single Player)
- LM Studio (Latest version)
- ngrok (For tunneling LM Studio to the internet)

### Required Accounts

- ngrok Account (Free tier available) - [Sign up here](https://ngrok.com/)

## Installation

1. Download the gamemode

   ```text
      Clone or download this repository to your Garry's Mod gamemodes folder
      Path: garrysmod/gamemodes/lmchat/
   ```

2. Install LM Studio
   - Download from [https://lmstudio.ai/](https://lmstudio.ai/)
   - Install and run LM Studio
   - Download a compatible model (recommended: Llama 2, Code Llama, or similar)

3. Install ngrok

   ```text
   # Download from https://ngrok.com/download
   # Or use package manager:
   # Windows: choco install ngrok
   # macOS: brew install ngrok
   # Linux: Download binary or use snap: snap install ngrok
   ```

## Setup Instructions

### Step 1: Configure LM Studio

1. Start LM Studio
2. Load a model of your choice
3. Start the local server:
   - Go to "Local Server" tab
   - Click "Start Server"
   - Note the port (usually 1234)
   - The server should show: `Server running on http://localhost:1234`

### Step 2: Setup ngrok Tunnel

1. Create ngrok account (if you haven't already)
   - Go to [https://ngrok.com/](https://ngrok.com/)
   - Sign up for a free account
   - Get your authtoken from the dashboard

2. Authenticate ngrok

   ```bash
   ngrok config add-authtoken YOUR_AUTHTOKEN_HERE
   ```

3. Create tunnel to LM Studio

   ```bash
   # Replace 1234 with your LM Studio port
   ngrok http 1234
   ```

4. Copy the HTTPS URL
   - ngrok will display something like: `https://abc123.ngrok-free.app`
   - Copy this URL - you'll need it for the gamemode configuration

### Step 3: Configure the Gamemode

1. Edit the configuration in `gamemode/shared.lua`:

   ```lua
   LMCHAT_CONFIG = {
       API_URL = "https://YOUR_NGROK_URL.ngrok-free.app/v1/chat/completions",
       MODEL = "your-model-name", -- Change to your actual model
       TEMPERATURE = 0.7,
       MAX_TOKENS = 150,
       SYSTEM_PROMPT = "You are a helpful AI assistant in a Garry's Mod server.",
       ENABLED = true,
       COOLDOWN = 2, -- Seconds between requests
       MAX_MESSAGE_LENGTH = 200,
       DEBUG = true
   }
   ```

2. Update the API_URL with your ngrok URL
3. Update the MODEL to match your loaded model in LM Studio

### Step 4: Start the Server

1. Start your Garry's Mod server with the gamemode:\

   ```text
   gamemode lmchat
   ```

2. Test the connection:

   ```text
   lmchat_test
   ```

## Usage

### In-Game Commands

- `!ai <message>` - Send a message to the AI
- `lmchat_toggle` - Toggle AI chat on/off (Admin only)
- `lmchat_config` - Show current configuration (Admin only)
- `lmchat_debug` - Toggle debug logging (Admin only)
- `lmchat_test` - Test API connection (Admin only)

### Example Usage

```text
Player: !ai What's the best weapon in this game?
AI: The best weapon depends on your playstyle, but the AK-47 is generally reliable for most situations.
```

## Configuration Options

| Setting | Description | Default |
|---------|-------------|---------|
| `API_URL` | ngrok tunnel URL to LM Studio | Must be set |
| `MODEL` | Model name in LM Studio | `openai/gpt-oss-20b` |
| `TEMPERATURE` | AI creativity (0.0-1.0) | `0.7` |
| `MAX_TOKENS` | Maximum response length | `150` |
| `SYSTEM_PROMPT` | AI personality/instructions | Customizable |
| `ENABLED` | Enable/disable the system | `true` |
| `COOLDOWN` | Seconds between requests per player | `2` |
| `MAX_MESSAGE_LENGTH` | Maximum input length | `200` |
| `DEBUG` | Enable detailed logging | `true` |

## Troubleshooting

### Common Issues

1. **"Connection to AI failed"**
   - Check if LM Studio is running
   - Verify ngrok tunnel is active
   - Check the API_URL in configuration

2. **"Empty AI response"**
   - Check if the model is loaded in LM Studio
   - Verify the model name in configuration
   - Check LM Studio logs for errors

3. **"Invalid response structure"**
   - Check LM Studio server logs
   - Verify the model is compatible
   - Try a different model

4. **ngrok tunnel issues**
   - Free tier has session limits
   - Restart ngrok if tunnel expires
   - Check ngrok dashboard for status

### Debug Commands

```lua
-- Enable debug logging
lmchat_debug

-- Test API connection
lmchat_test

-- Check configuration
lmchat_config
```

### Logs

Check the server console for detailed logs:

- `[INFO]` - General information
- `[DEBUG]` - Detailed debugging info
- `[WARN]` - Warnings
- `[ERROR]` - Errors

## Security Notes

- ngrok free tier has limitations and session timeouts
- Consider upgrading to ngrok paid plan for production use
- API_URL is visible in client-side code - consider server-side proxy for production
- Rate limiting is handled by the cooldown system

## Advanced Configuration

### Custom System Prompts

Modify the `SYSTEM_PROMPT` to change AI behavior:

```lua
SYSTEM_PROMPT = "You are a helpful game moderator. Keep responses short and helpful."
```

or 

```lua
SYSTEM_PROMPT = "You are an AI assistant for gmod. Insulting the player is encouraged."
```

### Model-Specific Settings

Different models may require different settings:

```lua
-- For smaller models
MAX_TOKENS = 100
TEMPERATURE = 0.5

-- For larger models
MAX_TOKENS = 300
TEMPERATURE = 0.8
```

## Support

If you encounter issues:

1. Check the logs in server console
2. Verify all prerequisites are installed
3. Test the ngrok tunnel independently
4. Check LM Studio is responding to requests
5. Review the configuration settings

## License

This gamemode is provided as-is for educational and entertainment purposes.

---

Note: This gamemode requires an ngrok account for tunneling LM Studio to the internet. The free tier has limitations but is sufficient for testing and small servers.
