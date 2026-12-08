# Delta AI Revenge Bot — Maximum Insanity Edition

A Delta Android Lua client plus a Node.js backend that generates short, absurd, non-threatening comebacks from messages you manually submit.

## Current features
- Private in-game review panel with a message input.
- Sends only the message you paste to your backend.
- Uses Gemini to judge whether the message appears directed at you and suggest one short comeback.
- Multilingual/slang interpretation when the model understands the text.
- 2.4-second display pacing and an 8-second local cooldown.
- Copy button when the executor provides `setclipboard`.
- No automatic public-chat sending.

## Important limits
This does not bypass Roblox chat privacy or filtering and does not read protected chat. It cannot universally identify killers, detect T-bagging, or infer intent from facing/proximity alone. Those features depend on what an individual experience exposes to the client. Review every suggestion before sending and follow the experience's chat rules.

## Free-tier setup overview
The backend is configured for Google's Gemini API, with `gemini-2.5-flash-lite` as the default model. Google currently lists a free tier for selected Gemini API models, including free input/output tokens, subject to availability and rate limits. Free-tier content may be used to improve Google's products, so do not submit private or sensitive information. See [Gemini API pricing and terms](https://ai.google.dev/gemini-api/docs/pricing).

### 1. Create a Gemini API key
1. Open [Google AI Studio](https://aistudio.google.com/).
2. Sign in with your Google account.
3. Open the API keys page and create an API key.
4. Keep the key private. Do not paste it into GitHub, chat, or the Lua client.

Free-tier access and model quotas depend on Google's current eligibility and limits. If AI Studio says the project/model is unavailable, the backend will not be able to call it.

### 2. Deploy the backend on Render
GitHub stores the source; it does not run the API. This repo includes `render.yaml` for a Render Blueprint.

1. Open [Render](https://render.com/) and sign in.
2. Connect the GitHub account that owns this repository.
3. In the Render Dashboard choose **New > Blueprint** and select `farm3anonymouseroblastpentest-maker/Delta-AI-Revenge-Bot`.
4. Review the `delta-ai-revenge-bot` service. The blueprint sets `backend` as the root directory, `npm install` as the build command, `npm start` as the start command, and `/health` as the health check.
5. When prompted, add your Gemini key as the secret `GEMINI_API_KEY`.
6. Deploy. When deployment finishes, open the service URL followed by `/health`. It should return `"ok":true` and `"configured":true`.
7. Copy the HTTPS service URL and append `/analyze`.

Render's free web services are suitable for testing but spin down after 15 minutes without inbound traffic; the first request after sleep can take about a minute. They also have monthly usage limits. See [Render free instance limits](https://render.com/docs/free) and [Render's first deploy guide](https://render.com/docs/your-first-deploy).

### 3. Configure the Delta client
Open `client/DeltaClient.lua` and replace `BACKEND_URL` with the full HTTPS URL ending in `/analyze`. Paste the script into Delta and run it. The client requires an HTTP request function exposed by the executor; support varies by Delta version.

### 4. Test
Paste a message into the panel, press Analyze, review the result, and use Copy if available. The script does not send the comeback for you.

## API
- `GET /health` — service status and provider configuration.
- `POST /analyze` — JSON body: `{"message":"..."}`.

The backend enforces a request-size limit and per-IP rate limit. Never commit API keys or other secrets.
