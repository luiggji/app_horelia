// Responses of the Edge Functions. An error answers only a short code and
// never echoes what came in (contracts/edge-functions.md).

export function jsonResponse(status: number, body: unknown): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

export function errorResponse(status: number, code: string): Response {
  return jsonResponse(status, { code });
}
