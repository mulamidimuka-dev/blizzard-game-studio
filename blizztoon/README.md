# BLIZZTOON

Mobile-first manhwa reader and creation studio.

## Local preview
Serve this directory over HTTP (do not open as file://) and visit `index.html`.

## AI backend deployment
Deploy this folder as a Vercel project. Configure:
- `BLIZZTOON_AI_API_KEY` (server-side secret, never put it in browser code)
- `BLIZZTOON_AI_BASE_URL` (optional, defaults to Gemini OpenAI-compatible endpoint)
- `BLIZZTOON_AI_MODEL` (optional, defaults to `gemini-3.8-flash`)
- `BLIZZTOON_ALLOWED_ORIGIN` (optional CORS origin)

The story endpoint is `/api/generate`. Image prompt preparation is `/api/image-prompt`; actual image rendering requires an image provider endpoint and credentials. The non-secret readiness endpoint `/api/health` reports whether story and image provider credentials are configured.

## Android
The GitHub Actions workflow builds a debug APK and uploads it as a workflow artifact. A successful workflow is required before an APK is considered delivered.

## Offline creator and reader features

- Edit project synopsis, world bible, character data and chapter/panel JSON.
- Attach panel illustrations from the device gallery; images are stored in IndexedDB and remain available offline on that device.
- Navigate chapters in the reader and remove or replace panel artwork.
- Export/import a complete JSON backup containing projects and attached artwork (large images make the backup file larger).
- The Android build currently produces a debug APK. A production release requires signing configuration and a device installation test.

## Provider requirements and limitations

Story generation is served by `/api/generate` and defaults to Google Gemini 3.8 Flash through its OpenAI-compatible endpoint. Google lists a free tier for eligible text models, subject to account eligibility and rate limits; it is not unlimited. The Google AI Studio API key must be stored server-side as `BLIZZTOON_AI_API_KEY`. The default image route remains separate because Gemini image-generation models are not included in the free text tier. Local artwork attachment and offline reading remain available without image credentials. Never place provider keys in the browser or commit them to the repository.

### AI provider environment

For story generation, configure `BLIZZTOON_AI_API_KEY` from Google AI Studio. Defaults: `BLIZZTOON_AI_BASE_URL=https://generativelanguage.googleapis.com/v1beta/openai` and `BLIZZTOON_AI_MODEL=gemini-3.8-flash`. Override these only when using a different compatible provider.
For image generation, configure `BLIZZTOON_IMAGE_API_KEY` (or reuse the story key when the provider account permits image generation), optional `BLIZZTOON_IMAGE_BASE_URL`, and optional `BLIZZTOON_IMAGE_MODEL`. The image adapter expects an OpenAI-compatible `/images/generations` endpoint that returns `data[0].b64_json` or a public HTTPS `data[0].url`. Google Gemini image generation requires paid-tier access; do not enable paid billing or incur charges without explicit budget approval.
Deploy the `blizztoon` folder as the Vercel project root so the `api/` routes are available. In the Android app, enter the deployed HTTPS backend URL under **Profil → Paramètres** and use **Tester la connexion** to check server reachability and provider readiness. Keep all provider keys in server-side environment variables.


## Offline chapter export

The chapter HTML export embeds any panel illustrations saved in the local IndexedDB media store. The export remains self-contained and can be opened offline; chapters without saved artwork export their storyboard text and dialogue only.
