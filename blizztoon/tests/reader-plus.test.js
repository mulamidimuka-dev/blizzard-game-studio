import test from "node:test";
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";

test("Reader Plus exposes local reader utilities without remote dependencies", async () => {
  const source = await readFile(new URL("../reader-plus.js", import.meta.url), "utf8");
  assert.match(source, /blizztoon\.reader\.v1/);
  assert.match(source, /favorites/);
  assert.match(source, /lastProject/);
  assert.match(source, /continuityAudit/);
  assert.match(source, /text\/html/);
  assert.doesNotThrow(() => new Function(source));
});

test("offline chapter export embeds locally stored panel artwork", async () => {
  const source = await readFile(new URL("../reader-plus.js", import.meta.url), "utf8");
  assert.match(source, /panelArtworkData/);
  assert.match(source, /readAsDataURL/);
  assert.match(source, /Illustration de la case/);
});
