const headers = {
  "Access-Control-Allow-Origin": process.env.BLIZZTOON_ALLOWED_ORIGIN || "*",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type",
  "Content-Type": "application/json; charset=utf-8"
};
const send = (res, status, body) => {
  for (const [key, value] of Object.entries(headers)) res.setHeader(key, value);
  return res.status(status).json(body);
};
export default async function handler(req, res) {
  for (const [key, value] of Object.entries(headers)) res.setHeader(key, value);
  if (req.method === "OPTIONS") return res.status(204).end();
  if (req.method !== "POST") return send(res, 405, { error: "Method not allowed" });
  const { prompt, size = "1024x1024" } = req.body || {};
  if (typeof prompt !== "string" || prompt.trim().length < 12 || prompt.length > 5000) {
    return send(res, 400, { error: "Image prompt must contain 12 to 5000 characters." });
  }
  const key = process.env.BLIZZTOON_IMAGE_API_KEY || process.env.BLIZZTOON_AI_API_KEY;
  if (!key) return send(res, 503, { error: "Image provider not configured. Add BLIZZTOON_IMAGE_API_KEY in the server environment." });
  const endpoint = (process.env.BLIZZTOON_IMAGE_BASE_URL || process.env.BLIZZTOON_AI_BASE_URL || "https://api.openai.com/v1").replace(/\\/$/, "");
  const model = process.env.BLIZZTOON_IMAGE_MODEL || "gpt-image-1";
  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), 90000);
  try {
    const upstream = await fetch(endpoint + "/images/generations", {
      method: "POST", signal: controller.signal,
      headers: { Authorization: "Bearer " + key, "Content-Type": "application/json" },
      body: JSON.stringify({ model, prompt: prompt.trim(), size, n: 1 })
    });
    const data = await upstream.json().catch(() => ({}));
    if (!upstream.ok) return send(res, 502, { error: data.error?.message || "Image provider request failed." });
    const item = data.data?.[0];
    if (typeof item?.b64_json === "string") return send(res, 200, { image: "data:image/png;base64," + item.b64_json, model });
    if (typeof item?.url === "string" && /^https:\\/\\//.test(item.url)) return send(res, 200, { imageUrl: item.url, model });
    return send(res, 502, { error: "Image provider returned no usable image." });
  } catch (error) {
    return send(res, 502, { error: error?.name === "AbortError" ? "Image generation timed out." : "Image service temporarily unavailable." });
  } finally { clearTimeout(timeout); }
}
