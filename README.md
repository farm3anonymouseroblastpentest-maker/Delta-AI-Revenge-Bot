# Delta AI Revenge Bot — Maximum Insanity Edition

A Delta Android Lua client plus a Node.js AI backend for generating short, absurd, non-threatening comebacks from messages you manually submit.

## What this starter does
- Private in-game review panel with a message input.
- Sends only the message you paste to your own backend.
- Detects whether the text appears directed at you and returns one short comedic comeback.
- Supports multilingual/slang interpretation when the model can understand it.
- Uses a 2.4-second display delay and an 8-second local cooldown.
- Copies the comeback if the executor provides `setclipboard`.
- Never automatically sends public chat messages.

## Limits
This does not bypass Roblox chat privacy/filtering or read protected chat. It cannot universally identify killers, detect T-bagging, infer intent from facing/proximity alone, or reliably read game-specific events. Those depend on what each experience exposes to the client. Review every suggested line before sending and follow the experience's chat rules.

## Deploy the backend
GitHub stores code; it does not run the API. Deploy the `backend` folder to a Node.js host that supports environment variables and HTTPS.

1. Set the host secret `OPENAI_API_KEY`.
2. Optionally set `OPENAI_MODEL` (default `gpt-4.1-mini`) and `PORT`.
3. Install dependencies with `npm install`.
4. Start with `npm start`.
5. Check `https://YOUR-HOST/health`.

Never put your API key in the Lua client or commit it to GitHub.

## Configure Delta
Edit `client/DeltaClient.lua`. Replace `BACKEND_URL` with your deployed HTTPS endpoint ending in `/analyze`. Paste the script into Delta and run it. The client requires an HTTP request function exposed by the executor; availability varies by Delta version.

## Test
Paste a message into the panel, press Analyze, review the result, and use Copy if available. The script does not send the comeback for you.

## API
- `GET /health`
- `POST /analyze` with JSON: `{"message":"..."}`
