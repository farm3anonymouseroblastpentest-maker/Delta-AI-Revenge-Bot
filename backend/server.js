const express = require("express");
const rateLimit = require("express-rate-limit");

const app = express();
const port = Number(process.env.PORT || 3000);
const apiKey = process.env.GEMINI_API_KEY;
const configuredModel = process.env.GEMINI_MODEL || "gemini-3.5-flash-lite";
// Google reports gemini-2.5-flash-lite is no longer available to new users.
const model = configuredModel === "gemini-2.5-flash-lite"
  ? "gemini-3.5-flash-lite"
  : configuredModel;

app.disable("x-powered-by");
// Render runs Express behind one trusted reverse proxy.
app.set("trust proxy", 1);
app.use(express.json({ limit: "8kb" }));
app.use("/analyze", rateLimit({
  windowMs: 60 * 1000,
  limit: Number(process.env.MAX_REQUESTS_PER_MINUTE || 12),
  standardHeaders: "draft-7",
  legacyHeaders: false
}));

app.get("/health", (_req, res) => {
  res.json({ ok: true, service: "delta-ai-revenge-bot", configured: Boolean(apiKey), provider: "gemini", model });
});

const instructions = `
You are a witty comeback assistant for a player reviewing a message from an online game.
Return ONLY valid JSON with keys targeted (boolean), category (string), comeback (string).
Decide whether the message is clearly aimed at the user. Generic trash talk is not targeted without context. If the message contains the exact marker [GAME_EVENT:YOU_WERE_KILLED], treat it as a verified in-game event where the local user was killed by the named player; return targeted=true and write a short playful comeback about that single elimination, without claiming the killer attacked anyone else.
Understand slang and languages only when reasonably clear; do not invent translations.
If targeted, write one short, absurd, playful, non-threatening comeback under 180 characters.
Never use slurs, hate, threats, sexual content, doxxing, or attacks on protected traits.
Do not insult family, appearance, disability, identity, or economic hardship.
If mocked for using AI, joke harmlessly about the joke. For kill-count or Robux bragging, use light humor without inventing facts.
If not clearly targeted, return targeted=false and an empty comeback.
Keep it suitable for public game chat.
`.trim();

app.post("/analyze", async (req, res) => {
  try {
    const message = typeof req.body?.message === "string" ? req.body.message.trim() : "";
    if (!message || message.length > 1200) {
      return res.status(400).json({ error: "message must contain 1–1200 characters" });
    }
    if (!apiKey) return res.status(503).json({ error: "Server GEMINI_API_KEY is not configured" });

    const endpoint = `https://generativelanguage.googleapis.com/v1beta/models/${encodeURIComponent(model)}:generateContent`;
    const upstream = await fetch(endpoint, {
      method: "POST",
      headers: { "x-goog-api-key": apiKey, "Content-Type": "application/json" },
      body: JSON.stringify({
        systemInstruction: { parts: [{ text: instructions }] },
        contents: [{ role: "user", parts: [{ text: message }] }],
        generationConfig: {
          temperature: 0.9,
          responseMimeType: "application/json",
          responseSchema: {
            type: "OBJECT",
            properties: {
              targeted: { type: "BOOLEAN" },
              category: { type: "STRING" },
              comeback: { type: "STRING" }
            },
            required: ["targeted", "category", "comeback"]
          }
        }
      })
    });

    const body = await upstream.json();
    if (!upstream.ok) {
      const providerMessage = typeof body?.error?.message === "string"
        ? body.error.message.slice(0, 500)
        : "No provider error message returned";
      console.error("Gemini request failed:", {
        status: upstream.status,
        statusText: upstream.statusText,
        model,
        message: providerMessage
      });
      return res.status(502).json({ error: "AI provider request failed; check the Render logs for the Gemini status and message" });
    }

    const raw = body.candidates?.[0]?.content?.parts?.map(part => part.text || "").join("") || "{}";
    let parsed;
    try { parsed = JSON.parse(raw); }
    catch { return res.status(502).json({ error: "AI returned invalid JSON" }); }

    const targeted = parsed.targeted === true;
    return res.json({
      targeted,
      category: typeof parsed.category === "string" ? parsed.category.slice(0, 40) : "unknown",
      comeback: targeted && typeof parsed.comeback === "string" ? parsed.comeback.trim().slice(0, 180) : ""
    });
  } catch (err) {
    console.error("Request failed:", err?.message || "unknown error");
    return res.status(500).json({ error: "Internal server error" });
  }
});

app.listen(port, "0.0.0.0", () => console.log("Delta AI API listening on port", port));
