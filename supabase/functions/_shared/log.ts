// The only way the functions log. The fields are fixed on purpose: the id
// of a deletion record, a step, a short code and counters. No body, e-mail,
// token, authorization code, account id, Apple `sub` or IP ever goes to the
// log (CLAUDE.md, section 7, rule 10; research R19).

export interface LogFields {
  deletionId?: string;
  step?: "analytics" | "apple";
  code?: string;
  processed?: number;
  failed?: number;
}

export function logEvent(event: string, fields: LogFields = {}): void {
  console.log(JSON.stringify({ event, ...fields }));
}
