const test = require("node:test");
const assert = require("node:assert/strict");

const {buildDiscordPayload, sendDiscordMessage} = require("../lib/discord");

const sampleMessage = {
  title: "Pengguna FitSense baru / New FitSense user",
  description: "Akun baru terdaftar.\nA new account signed up.",
  level: "success",
  fields: [{name: "Metode / Method", value: "google.com", inline: true}],
};

test("buildDiscordPayload creates a safe bilingual embed", () => {
  const payload = buildDiscordPayload(sampleMessage, "FitSense Test");
  assert.equal(payload.username, "FitSense Test");
  assert.deepEqual(payload.allowed_mentions, {parse: []});
  const [embed] = payload.embeds;
  assert.equal(embed.title, sampleMessage.title);
  assert.equal(embed.description, sampleMessage.description);
  assert.equal(embed.color, 0x2ecc71);
  assert.equal(embed.footer.text, "FitSense Mobile • Firebase Auth");
  assert.deepEqual(embed.fields, [
    {name: "Metode / Method", value: "google.com", inline: true},
  ]);
  assert.ok(embed.timestamp);
});

test("sendDiscordMessage is a no-op when no webhook is configured", async () => {
  let called = false;
  const result = await sendDiscordMessage(sampleMessage, {
    webhookUrl: "",
    fetchImpl: async () => {
      called = true;
      return {ok: true, status: 204};
    },
  });
  assert.equal(result, false);
  assert.equal(called, false);
});

test("sendDiscordMessage posts JSON and reports success", async () => {
  const calls = [];
  const result = await sendDiscordMessage(sampleMessage, {
    webhookUrl: "https://discord.example/api/webhooks/1/token",
    username: "FitSense Mobile",
    fetchImpl: async (url, init) => {
      calls.push({url, init});
      return {ok: true, status: 204};
    },
  });
  assert.equal(result, true);
  assert.equal(calls.length, 1);
  assert.equal(calls[0].url, "https://discord.example/api/webhooks/1/token");
  assert.equal(calls[0].init.method, "POST");
  assert.equal(calls[0].init.headers["Content-Type"], "application/json");
  const body = JSON.parse(calls[0].init.body);
  assert.equal(body.username, "FitSense Mobile");
  assert.equal(body.embeds[0].title, sampleMessage.title);
});

test("sendDiscordMessage returns false on non-OK responses", async () => {
  const result = await sendDiscordMessage(sampleMessage, {
    webhookUrl: "https://discord.example/api/webhooks/1/token",
    fetchImpl: async () => ({ok: false, status: 500}),
  });
  assert.equal(result, false);
});

test("sendDiscordMessage swallows network errors", async () => {
  const result = await sendDiscordMessage(sampleMessage, {
    webhookUrl: "https://discord.example/api/webhooks/1/token",
    fetchImpl: async () => {
      throw new Error("network down");
    },
  });
  assert.equal(result, false);
});

test("sendDiscordMessage aborts slow requests", async () => {
  const result = await sendDiscordMessage(sampleMessage, {
    webhookUrl: "https://discord.example/api/webhooks/1/token",
    timeoutMs: 20,
    fetchImpl: (url, init) =>
      new Promise((resolve, reject) => {
        init.signal.addEventListener("abort", () => {
          reject(new Error("aborted"));
        });
      }),
  });
  assert.equal(result, false);
});
