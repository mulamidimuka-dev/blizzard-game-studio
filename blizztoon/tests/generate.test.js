import test from "node:test";
import assert from "node:assert/strict";
import handler, { validateStory } from "../api/generate.js";

function validStory() {
  return {
    title: "Les Veilleurs",
    logline: "Une histoire originale.",
    synopsis: "Deux amis découvrent un secret.",
    themes: ["amitié"],
    worldBible: "Une ville côtière fictive.",
    cast: [{ name: "Mina", role: "Héroïne", appearance: "Cheveux courts", personality: "Curieuse", motivation: "Comprendre" }],
    seasonArc: "Mina apprend à faire confiance.",
    chapters: [{ number: 1, title: "Le signal", summary: "Un signal apparaît.", cliffhanger: "Une réponse arrive.", panels: [
      { shot: "Wide", composition: "Vue de la ville", visualPrompt: "Ville au lever du soleil", narration: "", dialogue: [], sfx: "" },
      { shot: "Close-up", composition: "Mina regarde son écran", visualPrompt: "Portrait expressif", narration: "", dialogue: [{ speaker: "Mina", text: "Qui est là ?" }], sfx: "" },
      { shot: "Detail", composition: "L'écran s'allume", visualPrompt: "Écran lumineux", narration: "", dialogue: [], sfx: "BIP" }
    ] }]
  };
}

function responseMock() {
  return {
    headers: {},
    statusCode: 200,
    body: null,
    setHeader(k, v) { this.headers[k] = v; },
    status(code) { this.statusCode = code; return this; },
    json(value) { this.body = value; return this; },
    end() { return this; }
  };
}

test("validates a complete story response", () => {
  assert.equal(validateStory(validStory()), null);
});

test("rejects missing story fields and malformed panels", () => {
  assert.match(validateStory({}), /Missing or invalid field/);
  const story = validStory();
  story.chapters[0].panels = [];
  assert.match(validateStory(story), /3 to 20 panels/);
});

test("rejects non-POST requests", async () => {
  const res = responseMock();
  await handler({ method: "GET" }, res);
  assert.equal(res.statusCode, 405);
});

test("rejects short briefs before contacting provider", async () => {
  const res = responseMock();
  await handler({ method: "POST", body: { brief: "trop court" } }, res);
  assert.equal(res.statusCode, 400);
});

test("returns a clear setup message when no provider key exists", async () => {
  const oldKey = process.env.BLIZZTOON_AI_API_KEY;
  delete process.env.BLIZZTOON_AI_API_KEY;
  const res = responseMock();
  await handler({ method: "POST", body: { brief: "Une histoire suffisamment longue." } }, res);
  assert.equal(res.statusCode, 503);
  if (oldKey !== undefined) process.env.BLIZZTOON_AI_API_KEY = oldKey;
});
