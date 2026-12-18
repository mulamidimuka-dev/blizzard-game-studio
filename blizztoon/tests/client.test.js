import test from "node:test";
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";

test("all inline browser scripts in index.html parse", async () => {
  const html = await readFile(new URL("../index.html", import.meta.url), "utf8");
  const scripts = [...html.matchAll(/<script(?:\s[^>]*)?>([\s\S]*?)<\/script>/gi)]
    .map(match => match[1].trim()).filter(Boolean);
  assert.ok(scripts.length >= 1, "expected inline application scripts");
  for (const [index, source] of scripts.entries()) {
    assert.doesNotThrow(() => new Function(source), "inline script " + (index + 1) + " should parse");
  }
});

test("offline artwork and complete backup controls are present", async () => {
  const source = await readFile(new URL("../enhancements.js", import.meta.url), "utf8");
  assert.match(source, /indexedDB\.open/);
  assert.match(source, /BLIZZTOON_BACKUP_V2/);
  assert.match(source, /data-art/);
  assert.match(source, /data-remove-art/);
});

test("AI-unavailable flow offers a clearly labeled local draft instead of silently failing", async () => {
  const source = await readFile(new URL("../index.html", import.meta.url), "utf8");
  assert.match(source, /generationMode:"local-template"/);
  assert.match(source, /BROUILLON LOCAL · SANS IA/);
  assert.match(source, /canevas local/);
});
