const cors = {
  "Access-Control-Allow-Origin": process.env.BLIZZTOON_ALLOWED_ORIGIN || "*",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type",
  "Content-Type": "application/json; charset=utf-8"
};

const send = (res, status, body) => {
  for (const [key, value] of Object.entries(cors)) res.setHeader(key, value);
  return res.status(status).json(body);
};

function validateStory(story) {
  if (!story || typeof story !== "object" || Array.isArray(story)) return "The AI response must be a JSON object.";
  for (const key of ["title", "logline", "synopsis", "worldBible", "seasonArc"]) {
    if (typeof story[key] !== "string" || !story[key].trim()) return "Missing or invalid field: " + key;
  }
  if (!Array.isArray(story.cast) || story.cast.length < 1 || story.cast.length > 12) return "cast must contain 1 to 12 characters.";
  for (const [i, c] of story.cast.entries()) {
    for (const key of ["name", "role", "appearance", "personality", "motivation"]) {
      if (typeof c?.[key] !== "string" || !c[key].trim()) return "Character " + (i + 1) + " is missing " + key + ".";
    }
  }
  if (!Array.isArray(story.chapters) || story.chapters.length < 1 || story.chapters.length > 12) return "chapters must contain 1 to 12 entries.";
  for (const [i, chapter] of story.chapters.entries()) {
    if (typeof chapter?.title !== "string" || !chapter.title.trim()) return "Chapter " + (i + 1) + " is missing a title.";
    if (typeof chapter?.summary !== "string" || !chapter.summary.trim()) return "Chapter " + (i + 1) + " is missing a summary.";
    if (!Array.isArray(chapter.panels) || chapter.panels.length < 3 || chapter.panels.length > 20) return "Chapter " + (i + 1) + " must contain 3 to 20 panels.";
    for (const [j, panel] of chapter.panels.entries()) {
      if (typeof panel?.composition !== "string" || !panel.composition.trim()) return "Panel " + (j + 1) + " in chapter " + (i + 1) + " is missing its composition.";
      if (!Array.isArray(panel.dialogue)) return "Panel dialogue must be an array.";
      if (panel.dialogue.some(d => typeof d?.speaker !== "string" || typeof d?.text !== "string")) return "Invalid dialogue entry.";
    }
  }
  return null;
}

export default async function handler(req, res) {
  for (const [key, value] of Object.entries(cors)) res.setHeader(key, value);
  if (req.method === "OPTIONS") return res.status(204).end();
  if (req.method !== "POST") return send(res, 405, { error: "Method not allowed" });

  const { brief, genre = "Romance", tone = "Emotional", title = "Untitled" } = req.body || {};
  if (typeof brief !== "string" || brief.trim().length < 12 || brief.length > 6000) {
    return send(res, 400, { error: "Brief must contain 12 to 6000 characters." });
  }
  if (!process.env.BLIZZTOON_AI_API_KEY) return send(res, 503, { error: "AI provider not configured. Add BLIZZTOON_AI_API_KEY in deployment environment." });

  const endpoint = (process.env.BLIZZTOON_AI_BASE_URL || "https://generativelanguage.googleapis.com/v1beta/openai").replace(/\/$/, "");
  const model = process.env.BLIZZTOON_AI_MODEL || "gemini-3.8-flash";
  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), 60000);

  try {
    const upstream = await fetch(endpoint + "/chat/completions", {
      method: "POST",
      signal: controller.signal,
      headers: { "Authorization": "Bearer " + process.env.BLIZZTOON_AI_API_KEY, "Content-Type": "application/json" },
      body: JSON.stringify({
        model,
        temperature: 0.8,
        response_format: { type: "json_object" },
        messages: [
          { role: "system", content: "You are BLIZZTOON Story Engine, an expert original manhwa showrunner, screenwriter and vertical-comic editor. Return only valid JSON. Required keys: title, logline, synopsis, themes (array), worldBible, cast (1-12 objects with name, role, appearance, personality, motivation, secret, arc), seasonArc, chapters (1-12 objects with number,title,summary,cliffhanger,panels). Each chapter needs 3-20 panels. Each panel has shot, composition, visualPrompt, narration, dialogue (array of {speaker,text}), sfx. Write in French. Keep character names and facts consistent. Create original characters and plots; do not copy existing franchises or characters. Keep content suitable for a general teen audience. Never sexualize minors or include graphic violence." },
          { role: "user", content: JSON.stringify({ title, genre, tone, brief, outputLanguage: "French" }) }
        ]
      })
    });

    const data = await upstream.json().catch(() => ({}));
    if (!upstream.ok) return send(res, 502, { error: data.error?.message || "AI provider request failed" });
    const content = data.choices?.[0]?.message?.content;
    if (typeof content !== "string" || !content.trim()) return send(res, 502, { error: "Empty response from AI provider" });

    let story;
    try { story = JSON.parse(content); }
    catch { return send(res, 502, { error: "AI provider returned invalid JSON. Please retry." }); }

    const validationError = validateStory(story);
    if (validationError) return send(res, 502, { error: "AI response validation failed: " + validationError });
    return send(res, 200, story);
  } catch (error) {
    const message = error?.name === "AbortError" ? "AI generation timed out. Please retry." : "Generation service temporarily unavailable.";
    return send(res, 502, { error: message });
  } finally {
    clearTimeout(timeout);
  }
}

export { validateStory };
