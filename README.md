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


## One-click-style Render setup

This repository includes `render.yaml` for a Render Blueprint deployment.

1. Open [Render](https://render.com/) and create/sign in to an account.
2. Connect the GitHub account that owns this repository. Render's docs say private repositories can be selected after the Git provider is connected.
3. In the Render Dashboard choose **New > Blueprint** and select `farm3anonymouseroblastpentest-maker/Delta-AI-Revenge-Bot`.
4. Review the service named `delta-ai-revenge-bot`. The blueprint sets the root directory to `backend`, build command to `npm install`, start command to `npm start`, and health check to `/health`.
5. When prompted, enter `OPENAI_API_KEY` as a secret in Render. Do not paste it into GitHub or this README.
6. Deploy. When it finishes, open the service URL plus `/health`. A configured service should return JSON with `"ok":true` and `"configured":true`.
7. Copy the service's HTTPS URL and add `/analyze` to it. Put that full URL into `BACKEND_URL` in `client/DeltaClient.lua`.

### Free-host limitations and API billing

Render currently offers free web services for testing/hobby projects, but they spin down after 15 minutes without inbound traffic; the first request after sleep can take about a minute. Free services also have usage limits and are not recommended for production. See [Render's free-instance limits](https://render.com/docs/free).

OpenAI API billing is separate from ChatGPT billing. A ChatGPT Free account does not automatically include API usage credits. Check API billing and pricing before adding an API key: [OpenAI billing explanation](https://help.openai.com/en/articles/9039756-managing-billing-for-the-api-platform).
