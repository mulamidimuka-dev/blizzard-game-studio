const headers = {
  "Access-Control-Allow-Origin": process.env.BLIZZTOON_ALLOWED_ORIGIN || "*",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type",
  "Content-Type": "application/json; charset=utf-8",
  "Cache-Control": "no-store"
};
const send = (res, status, body) => {
  for (const [key, value] of Object.entries(headers)) res.setHeader(key, value);
  return res.status(status).json(body);
};

export default async function handler(req, res) {
  for (const [key, value] of Object.entries(headers)) res.setHeader(key, value);
  if (req.method === "OPTIONS") return res.status(204).end();
  if (req.method !== "POST") return send(res, 405, { error: "Method not allowed" });

  const { prompt, aspectRatio = "2:3" } = req.body || {};
  if (typeof prompt !== "string" || prompt.trim().length < 12 || prompt.length > 5000) {
    return send(res, 400, { error: "Image prompt must contain 12 to 5000 characters." });
  }

  const provider = (process.env.BLIZZTOON_IMAGE_PROVIDER || (process.env.BLIZZTOON_IMAGE_API_KEY ? "openai" : "gemini")).toLowerCase();
  const key = provider === "gemini"
    ? process.env.BLIZZTOON_IMAGE_API_KEY || process.env.BLIZZTOON_AI_API_KEY
    : process.env.BLIZZTOON_IMAGE_API_KEY;

  if (!key) {
    return send(res, 503, { error: provider === "gemini"
      ? "Image provider not configured. Add BLIZZTOON_AI_API_KEY or BLIZZTOON_IMAGE_API_KEY."
      : "Image provider not configured. Add BLIZZTOON_IMAGE_API_KEY." });
  }

  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), 90000);
  try {
    if (provider === "gemini") {
      const endpoint = (process.env.BLIZZTOON_IMAGE_BASE_URL || "https://generativelanguage.googleapis.com/v1beta").replace(/\/$/, "");
      const model = process.env.BLIZZTOON_IMAGE_MODEL || "gemini-nano-banana-3";
      const upstream = await fetch(endpoint + "/interactions", {
        method: "POST",
        signal: controller.signal,
        headers: {
          "x-goog-api-key": key,
          "Content-Type": "application/json",
          "Api-Revision": "2026-05-20"
        },
        body: JSON.stringify({
          model,
          input: [{ type: "text", text: prompt.trim() }],
          response_format: {
            type: "image",
            mime_type: "image/png",
            aspect_ratio: ["1:1", "2:3", "3:2", "9:16", "16:9"].includes(aspectRatio) ? aspectRatio : "2:3",
            image_size: "1K"
          }
        })
      });
      const data = await upstream.json().catch(() => ({}));
      if (!upstream.ok) {
        const message = data.error?.message || data.message || "Gemini image generation request failed.";
        return send(res, 502, { error: message });
      }
      const image = data.output_image || data.output?.find?.(part => part.type === "image");
      const imageData = image?.data || image?.image?.data;
      if (typeof imageData === "string" && imageData.length > 100) {
        const mime = image?.mime_type || image?.mimeType || "image/png";
        return send(res, 200, { image: "data:" + mime + ";base64," + imageData, model, provider: "gemini" });
      }
      return send(res, 502, { error: "Gemini returned no usable image. Check model access and API quota." });
    }

    if (provider === "openai") {
      const endpoint = (process.env.BLIZZTOON_IMAGE_BASE_URL || "https://api.openai.com/v1").replace(/\/$/, "");
      const model = process.env.BLIZZTOON_IMAGE_MODEL || "gpt-image-1";
      const upstream = await fetch(endpoint + "/images/generations", {
        method: "POST",
        signal: controller.signal,
        headers: { Authorization: "Bearer " + key, "Content-Type": "application/json" },
        body: JSON.stringify({ model, prompt: prompt.trim(), size: "1024x1536", n: 1 })
      });
      const data = await upstream.json().catch(() => ({}));
      if (!upstream.ok) return send(res, 502, { error: data.error?.message || "Image provider request failed." });
      const item = data.data?.[0];
      if (typeof item?.b64_json === "string") return send(res, 200, { image: "data:image/png;base64," + item.b64_json, model, provider });
      if (typeof item?.url === "string" && /^https:\/\//.test(item.url)) return send(res, 200, { imageUrl: item.url, model, provider });
      return send(res, 502, { error: "Image provider returned no usable image." });
    }

    return send(res, 400, { error: "Unsupported image provider. Use gemini or openai." });
  } catch (error) {
    return send(res, 502, { error: error?.name === "AbortError" ? "Image generation timed out." : "Image service temporarily unavailable." });
  } finally {
    clearTimeout(timeout);
  }
}
