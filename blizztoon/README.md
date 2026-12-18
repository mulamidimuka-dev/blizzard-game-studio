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

Story generation is served by `/api/generate` and requires a server-side OpenAI-compatible API key. The app does not include a bundled AI model or free unlimited generation. Actual AI image rendering is implemented through `/api/generate-image` and requires an OpenAI-compatible image provider plus server-side credentials; local artwork attachment is available independently. Never place provider keys in the browser or commit them to the repository.

### AI provider environment

For story generation, configure `BLIZZTOON_AI_API_KEY`, with optional `BLIZZTOON_AI_BASE_URL` and `BLIZZTOON_AI_MODEL`.
For image generation, configure `BLIZZTOON_IMAGE_API_KEY` (or reuse the story key when the provider account permits image generation), optional `BLIZZTOON_IMAGE_BASE_URL`, and optional `BLIZZTOON_IMAGE_MODEL`. The image adapter expects an OpenAI-compatible `/images/generations` endpoint that returns `data[0].b64_json` or a public HTTPS `data[0].url`.
Deploy the `blizztoon` folder as the Vercel project root so the `api/` routes are available. In the Android app, enter the deployed HTTPS backend URL under **Profil → Paramètres** and use **Tester la connexion** to check server reachability and provider readiness. Keep all provider keys in server-side environment variables.


## Offline chapter export

The chapter HTML export embeds any panel illustrations saved in the local IndexedDB media store. The export remains self-contained and can be opened offline; chapters without saved artwork export their storyboard text and dialogue only.
