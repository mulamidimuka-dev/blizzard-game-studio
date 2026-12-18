import test from "node:test";
import assert from "node:assert/strict";
import handler from "../api/generate-image.js";

function response() {
  return {
    headers: {},
    statusCode: 200,
    setHeader(k,v) { this.headers[k]=v; },
    status(n) { this.statusCode=n; return this; },
    json(value) { this.body=value; return this; },
    end() { this.ended=true; return this; }
  };
}

test("image endpoint rejects methods other than POST", async () => {
  const res=response();
  await handler({method:"GET"},res);
  assert.equal(res.statusCode,405);
  assert.equal(res.body.error,"Method not allowed");
});

test("image endpoint validates prompt before provider access", async () => {
  const res=response();
  await handler({method:"POST",body:{prompt:"short"}},res);
  assert.equal(res.statusCode,400);
});

test("image endpoint clearly reports missing provider configuration", async () => {
  const oldKey=process.env.BLIZZTOON_IMAGE_API_KEY;
  const oldAiKey=process.env.BLIZZTOON_AI_API_KEY;
  delete process.env.BLIZZTOON_IMAGE_API_KEY;
  delete process.env.BLIZZTOON_AI_API_KEY;
  try {
    const res=response();
    await handler({method:"POST",body:{prompt:"A detailed scene in an original manhwa."}},res);
    assert.equal(res.statusCode,503);
    assert.match(res.body.error,/not configured/i);
  } finally {
    if(oldKey===undefined)delete process.env.BLIZZTOON_IMAGE_API_KEY;else process.env.BLIZZTOON_IMAGE_API_KEY=oldKey;
    if(oldAiKey===undefined)delete process.env.BLIZZTOON_AI_API_KEY;else process.env.BLIZZTOON_AI_API_KEY=oldAiKey;
  }
});
