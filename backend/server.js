const express = require("express");
const rateLimit = require("express-rate-limit");

const app = express();
const port = Number(process.env.PORT || 3000);
const apiKey = process.env.OPENAI_API_KEY;
const model = process.env.OPENAI_MODEL || "gpt-4.1-mini";

app.disable("x-powered-by");
app.use(express.json({ limit: "8kb" }));

app.use("/analyze", rateLimit({
  windowMs: 60 * 1000,
  limit: Number(process.env.MAX_REQUESTS_PER_MINUTE || 12),
  standardHeaders: "draft-7",
  legacyHeaders: false
}));

app.get("/health", (_req, res) => {
  res.json({ ok: true, service: "delta-ai-revenge-bot", configured: Boolean(apiKey) });
});

const instructions = `
You are a witty comeback assistant for a player reviewing a message from an online game.
Return ONLY JSON with keys targeted (boolean), category (string), comeback (string).
Decide whether the message is clearly aimed at the user. Generic trash talk is not targeted without context.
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
    if (!apiKey) return res.status(503).json({ error: "Server API key is not configured" });

    const upstream = await fetch("https://api.openai.com/v1/chat/completions", {
      method: "POST",
      headers: {
        Authorization: `Bearer ${apiKey}`,
        "Content-Type": "application/json"
      },
      body: JSON.stringify({
        model,
        temperature: 0.9,
        response_format: { type: "json_object" },
        messages: [
          { role: "system", content: instructions },
          { role: "user", content: message }
        ]
      })
    });

    const body = await upstream.json();
    if (!upstream.ok) {
      console.error("AI provider returned HTTP", upstream.status);
      return res.status(502).json({ error: "AI provider request failed" });
    }

    let parsed;
    try {
      parsed = JSON.parse(body.choices?.[0]?.message?.content || "{}");
    } catch {
      return res.status(502).json({ error: "AI returned invalid JSON" });
    }

    const targeted = parsed.targeted === true;
    res.json({
      targeted,
      category: typeof parsed.category === "string" ? parsed.category.slice(0, 40) : "unknown",
      comeback: targeted && typeof parsed.comeback === "string"
        ? parsed.comeback.trim().slice(0, 180)
        : ""
    });
  } catch (err) {
    console.error("Request failed:", err?.message || "unknown error");
    res.status(500).json({ error: "Internal server error" });
  }
});

app.listen(port, () => console.log("Delta AI API listening on", port));
