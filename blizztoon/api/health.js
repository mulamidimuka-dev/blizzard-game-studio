const cors = {
  "Access-Control-Allow-Origin": process.env.BLIZZTOON_ALLOWED_ORIGIN || "*",
  "Access-Control-Allow-Methods": "GET, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type",
  "Content-Type": "application/json; charset=utf-8",
  "Cache-Control": "no-store"
};

export default function handler(req, res) {
  for (const [key, value] of Object.entries(cors)) res.setHeader(key, value);
  if (req.method === "OPTIONS") return res.status(204).end();
  if (req.method !== "GET") return res.status(405).json({ error: "Method not allowed" });
  return res.status(200).json({
    status: "ok",
    service: "BLIZZTOON",
    storyConfigured: Boolean(process.env.BLIZZTOON_AI_API_KEY),
    imageConfigured: Boolean(process.env.BLIZZTOON_IMAGE_API_KEY),
    textProvider: process.env.BLIZZTOON_AI_PROVIDER || "gemini",
    imageProviderConfigured: Boolean(process.env.BLIZZTOON_IMAGE_API_KEY),
    timestamp: new Date().toISOString()
  });
}
