import test from "node:test";
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";

test("health endpoint exposes configuration status without secrets", async () => {
  const source = await readFile(new URL("../api/health.js", import.meta.url), "utf8");
  assert.match(source, /storyConfigured: Boolean/);
  assert.match(source, /imageConfigured: Boolean/);
  assert.doesNotMatch(source, /BLIZZTOON_AI_API_KEY:\s*process\.env/);
  assert.match(source, /Cache-Control/);
});
