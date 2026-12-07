// Errors of the functions in Sentry (spec 006, FR-041 to FR-043;
// contracts/envio-push-e-sentry.md; research R12; ADR-0034). On only with
// SENTRY_DSN: without it every call here does nothing. Only two things go:
// the final failure of an outside step (reportFailure) and an unexpected
// exception (reportException). What goes is an allowlist, not a denylist:
// beforeSend rebuilds the event from the allowed fields alone, so a field
// nobody foresaw never leaves. No name, e-mail, phone, device token, text of
// a notice, IP or whole provider answer ever goes (FR-045).
import * as Sentry from "@sentry/deno";

/** The functions that report. */
export type FunctionName = "dispatch-notifications" | "account-cleanup" | "second-step";

export interface FailureReport {
  fn: FunctionName;
  step: string;
  code: string;
  deliveryId?: string;
  deletionId?: string;
  /** The id of a row of private.review_media_purges (spec 007). */
  purgeId?: string;
}

export interface ExceptionContext {
  fn: FunctionName;
  step: string;
  deliveryId?: string;
  deletionId?: string;
}

/** One reporter per execution of a function: it sends each (fn, step, code) once. */
export interface Reporter {
  reportFailure(report: FailureReport): void;
  reportException(error: unknown, context: ExceptionContext): void;
  /** Waits up to 2 s for the events to leave: the runtime may stop right after the answer. */
  flush(): Promise<void>;
}

export interface SentryConfig {
  /** SENTRY_DSN: empty or missing turns Sentry off. */
  dsn?: string;
  /** SENTRY_ENVIRONMENT: `staging` until there is production. */
  environment?: string;
  /** The fetch the events go through; a fake one in the tests. */
  fetch?: typeof fetch;
}

export const FLUSH_TIMEOUT_MS = 2000;

/** The reporter that does nothing (Sentry off). */
export const noopReporter: Reporter = {
  reportFailure() {},
  reportException() {},
  flush: () => Promise.resolve(),
};

const REMOVED = "[removido]";

/**
 * Cleans the message of an exception: e-mails, quoted text, long numbers
 * and long codes (a device token, a key, an id) become "[removido]".
 */
export function scrubMessage(message: string): string {
  return message
    .replace(/[^\s@"'`<>()]+@[^\s@"'`<>()]+/g, REMOVED)
    .replace(/"[^"]*"|'[^']*'|`[^`]*`/g, REMOVED)
    .replace(/[A-Za-z0-9_\-:.\/+=]{20,}/g, REMOVED)
    .replace(/\+?\d[\d\s().-]{4,}\d/g, REMOVED)
    .slice(0, 500);
}

// The SDK keeps one client per isolate. It is bound again only when the DSN
// or the environment change; the fetch is read at each send, so a test can
// swap it without a new client.
let bound: { dsn: string; environment?: string } | undefined;
let currentFetch: typeof fetch = (input, init) => fetch(input, init);

function bind(dsn: string, environment: string | undefined, fetchImpl: typeof fetch): void {
  currentFetch = fetchImpl;
  if (bound && bound.dsn === dsn && bound.environment === environment) {
    return;
  }
  Sentry.init({
    dsn,
    environment,
    // The runtime of Supabase has no global hooks of Deno (research R12).
    defaultIntegrations: false,
    integrations: [],
    enableOpenTelemetrySetup: false,
    // Client reports start an unref'd timer that fails on the Deno of the
    // CI (2.5), and they are not errors: off.
    sendClientReports: false,
    // Sentry 11 replaced sendDefaultPii with dataCollection: nothing of the
    // person, the request or the answer is collected (sendDefaultPii: false).
    dataCollection: {
      userInfo: false,
      cookies: false,
      httpHeaders: false,
      httpBodies: [],
      urlQueryParams: false,
      genAI: { inputs: false, outputs: false },
    },
    tracesSampleRate: 0,
    maxBreadcrumbs: 0,
    beforeSend: (event) => allowlisted(event),
    beforeSendTransaction: () => null,
    transport: (options) =>
      Sentry.createTransport(options, async (request) => {
        const response = await currentFetch(options.url, {
          method: "POST",
          body: request.body as BodyInit,
          headers: options.headers,
          signal: AbortSignal.timeout(FLUSH_TIMEOUT_MS),
        });
        await response.body?.cancel();
        return {
          statusCode: response.status,
          headers: {
            "x-sentry-rate-limits": response.headers.get("X-Sentry-Rate-Limits"),
            "retry-after": response.headers.get("Retry-After"),
          },
        };
      }),
  });
  bound = { dsn, environment };
}

type SentryEvent = Parameters<NonNullable<Sentry.DenoOptions["beforeSend"]>>[0];
type StackFrame = NonNullable<
  NonNullable<NonNullable<NonNullable<SentryEvent["exception"]>["values"]>[number]["stacktrace"]>[
    "frames"
  ]
>[number];

const ALLOWED_TAGS = ["fn", "step", "code", "deliveryId", "deletionId", "purgeId"] as const;

/**
 * Rebuilds the event from the allowlist alone: the fields of the report,
 * the environment, the type of the exception, its cleaned message and its
 * stack (file, function and line of each frame). request, user, extra,
 * contexts, breadcrumbs, server name and everything else are left out.
 */
export function allowlisted(event: SentryEvent): SentryEvent {
  const tags: Record<string, string> = {};
  for (const key of ALLOWED_TAGS) {
    const value = event.tags?.[key];
    if (typeof value === "string") {
      tags[key] = value;
    }
  }
  const clean: SentryEvent = {
    type: undefined,
    event_id: event.event_id,
    timestamp: event.timestamp,
    platform: event.platform,
    level: event.level,
    environment: event.environment,
    fingerprint: [tags.fn ?? "", tags.step ?? "", tags.code ?? ""],
    tags,
  };
  if (event.exception?.values) {
    clean.exception = {
      values: event.exception.values.map((value) => ({
        type: value.type,
        value: value.value === undefined ? undefined : scrubMessage(value.value),
        stacktrace: value.stacktrace?.frames
          ? { frames: value.stacktrace.frames.map(cleanFrame) }
          : undefined,
      })),
    };
  } else {
    // A failure has no exception: its message is made of allowed fields only.
    clean.message = [tags.fn, tags.step, tags.code].filter(Boolean).join(" · ");
  }
  return clean;
}

function cleanFrame(frame: StackFrame): StackFrame {
  return {
    filename: frame.filename,
    module: frame.module,
    function: frame.function,
    lineno: frame.lineno,
    colno: frame.colno,
    in_app: frame.in_app,
  };
}

/** The reporter of one execution of a function. */
export function createReporter(config: SentryConfig): Reporter {
  const dsn = config.dsn?.trim();
  if (!dsn) {
    return noopReporter;
  }
  try {
    bind(dsn, config.environment?.trim() || undefined, config.fetch ?? fetch);
  } catch {
    // A DSN the SDK refuses never breaks the function.
    return noopReporter;
  }
  const seen = new Set<string>();
  const once = (fn: string, step: string, code: string): boolean => {
    const key = `${fn}\u0000${step}\u0000${code}`;
    if (seen.has(key)) {
      return false;
    }
    seen.add(key);
    return true;
  };
  const capture = (tags: Record<string, string | undefined>, send: () => void): void => {
    try {
      Sentry.withScope((scope) => {
        for (const [key, value] of Object.entries(tags)) {
          if (value !== undefined) {
            scope.setTag(key, value);
          }
        }
        scope.setFingerprint([tags.fn ?? "", tags.step ?? "", tags.code ?? ""]);
        send();
      });
    } catch {
      // Reporting never breaks the function.
    }
  };
  return {
    reportFailure(report) {
      if (!once(report.fn, report.step, report.code)) {
        return;
      }
      capture({ ...report }, () => Sentry.captureEvent({ message: report.code, level: "error" }));
    },
    reportException(error, context) {
      const code = error instanceof Error ? error.name || "Error" : "non_error";
      if (!once(context.fn, context.step, code)) {
        return;
      }
      const exception = error instanceof Error ? error : new Error(typeof error);
      capture({ ...context, code }, () => Sentry.captureException(exception));
    },
    async flush() {
      try {
        await Sentry.flush(FLUSH_TIMEOUT_MS);
      } catch {
        // Nothing to do: the answer goes anyway.
      }
    },
  };
}
