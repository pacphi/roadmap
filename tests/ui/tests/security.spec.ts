import { test, expect } from "./fixtures";

// The board server is a local control plane that can launch agents; these are its guard rails.
test.describe("Local server hardening", () => {
  test("rejects a forged Host header (DNS rebinding)", async ({ request, board }) => {
    const res = await request.get(board.url + "/api/state", { headers: { Host: "evil.example:80" } });
    expect(res.status()).toBe(403);
  });

  test("rejects state-changing POSTs without the session token", async ({ request, board }) => {
    const res = await request.post(board.url + "/api/auto-start", { data: { enabled: true } });
    expect(res.status()).toBe(403);
    expect((await res.json()).code).toBe("invalid_token");
  });

  test("rejects cross-origin POSTs even with a token", async ({ page, board }) => {
    await page.goto(board.url + "/");
    const token = await page.evaluate(() => (globalThis as any).ROADMAP_META?.api_token ?? eval("ROADMAP_META.api_token"));
    const res = await page.request.post(board.url + "/api/auto-start", {
      data: { enabled: true },
      headers: { "X-Roadmap-Token": token, Origin: "https://evil.example" },
    });
    expect(res.status()).toBe(403);
  });

  test("rejects non-JSON POST bodies", async ({ request, board }) => {
    const res = await request.post(board.url + "/api/auto-start", {
      data: "enabled=true",
      headers: { "Content-Type": "application/x-www-form-urlencoded" },
    });
    expect(res.status()).toBe(415);
  });

  test("accepts the loopback aliases it advertises", async ({ request, board }) => {
    const port = new URL(board.url).port;
    for (const host of [`127.0.0.1:${port}`, `localhost:${port}`]) {
      const res = await request.get(board.url + "/health", { headers: { Host: host } });
      expect(res.status(), host).toBe(200);
    }
  });
});
