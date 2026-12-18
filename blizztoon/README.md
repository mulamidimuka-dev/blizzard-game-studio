# BLIZZTOON

Mobile-first manhwa reader and creation studio.

## Local preview
Serve this directory over HTTP (do not open as file://) and visit `index.html`.

## AI backend deployment
Deploy this folder as a Vercel project. Configure:
- `BLIZZTOON_AI_API_KEY` (server-side secret, never put it in browser code)
- `BLIZZTOON_AI_BASE_URL` (optional, defaults to OpenAI-compatible /v1)
- `BLIZZTOON_AI_MODEL` (optional, defaults to gpt-4o-mini)
- `BLIZZTOON_ALLOWED_ORIGIN` (optional CORS origin)

The story endpoint is `/api/generate`. Image prompt preparation is `/api/image-prompt`; actual image rendering requires an image provider endpoint and credentials.

## Android
The GitHub Actions workflow builds a debug APK and uploads it as a workflow artifact. A successful workflow is required before an APK is considered delivered.
