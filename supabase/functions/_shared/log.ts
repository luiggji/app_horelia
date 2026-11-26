// The only way the functions log. The fields are fixed on purpose: the id
// of a deletion record or of a delivery, a step, a short code and counters.
// No body, e-mail, token, authorization code, account id, Apple `sub`, IP,
// name or text of a notice ever goes to the log (CLAUDE.md, section 7, rule
// 10; research R19; spec 005, FR-065).

export interface LogFields {
  deletionId?: string;
  deliveryId?: string;
  step?: "analytics" | "apple";
  code?: string;
  processed?: number;
  failed?: number;
  sent?: number;
  skipped?: number;
}

export function logEvent(event: string, fields: LogFields = {}): void {
  console.log(JSON.stringify({ event, ...fields }));
}
