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

## Offline creator and reader features

- Edit project synopsis, world bible, character data and chapter/panel JSON.
- Attach panel illustrations from the device gallery; images are stored in IndexedDB and remain available offline on that device.
- Navigate chapters in the reader and remove or replace panel artwork.
- Export/import a complete JSON backup containing projects and attached artwork (large images make the backup file larger).
- The Android build currently produces a debug APK. A production release requires signing configuration and a device installation test.

## Provider requirements and limitations

Story generation is served by `/api/generate` and requires a server-side OpenAI-compatible API key. The app does not include a bundled AI model or free unlimited generation. Actual AI image rendering is not implemented as a connected provider yet; local artwork attachment is available independently. Never place provider keys in the browser or commit them to the repository.
