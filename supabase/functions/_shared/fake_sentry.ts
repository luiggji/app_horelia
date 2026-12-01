// A fake Sentry endpoint for the tests: it keeps the events of every
// envelope it receives. Nothing leaves the machine.

/** A fake fetch that keeps the events of every envelope it receives. */
export function fakeSentryFetch() {
  const events: Array<Record<string, unknown>> = [];
  const raw: string[] = [];
  const fetchImpl = ((_input: string | URL | Request, init?: RequestInit) => {
    const body = typeof init?.body === "string"
      ? init.body
      : new TextDecoder().decode(init?.body as Uint8Array);
    raw.push(body);
    const lines = body.split("\n").filter((line) => line.trim() !== "");
    for (let i = 1; i < lines.length; i += 2) {
      const header = JSON.parse(lines[i]) as { type?: string };
      if (header.type === "event") {
        events.push(JSON.parse(lines[i + 1]));
      }
    }
    return Promise.resolve(new Response("{}", { status: 200 }));
  }) as typeof fetch;
  return { fetch: fetchImpl, events, raw };
}
