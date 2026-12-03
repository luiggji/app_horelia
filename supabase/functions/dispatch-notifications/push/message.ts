// The FCM message of one push to one device (spec 006, FR-003, FR-004,
// FR-008; contracts/envio-push-e-sentry.md). Data only, with no
// `notification` block: the app builds and shows the notification itself,
// after checking the account and the deadline. Only the short fields of
// private.push_data go, as text; no service, professional, address or note
// (Q7), even if the database brought one by mistake.
import type { FcmMessage } from "./fcm.ts";

/** Version of the data format the app reads. */
export const DATA_VERSION = "1";
/** FCM keeps a message at most 28 days (FR-004). */
export const MAX_TTL_SECONDS = 28 * 24 * 60 * 60;

/** The fields of private.push_data that may go to the device. */
export const PUSH_DATA_FIELDS = [
  "notification_id",
  "kind",
  "establishment_name",
  "timezone",
  "starts_at",
  "appointment_id",
  "ask_attendance",
  "local_date",
  "period_label",
  "expires_at",
  // Spec 008: the request to join the history (client_merge_request).
  "merge_request_id",
] as const;

export interface PushDevice {
  device_id: string;
  token: string;
}

/** Seconds from now until expires_at, from 0 to 28 days; 0 when it passed or is invalid. */
export function ttlSeconds(expiresAt: unknown, nowMs: number): number {
  if (typeof expiresAt !== "string") {
    return 0;
  }
  const expires = Date.parse(expiresAt);
  if (Number.isNaN(expires)) {
    return 0;
  }
  const seconds = Math.floor((expires - nowMs) / 1000);
  return Math.min(Math.max(seconds, 0), MAX_TTL_SECONDS);
}

function asText(value: unknown): string | undefined {
  if (typeof value === "string") {
    return value === "" ? undefined : value;
  }
  if (typeof value === "boolean") {
    return value ? "1" : "0";
  }
  if (typeof value === "number" && Number.isFinite(value)) {
    return String(value);
  }
  return undefined;
}

/**
 * The message for one device, or null when its time has passed (ttl 0:
 * the function marks the delivery skipped with `expired` and sends nothing).
 */
export function buildMessage(
  push: Record<string, unknown>,
  device: PushDevice,
  nowMs: number,
  fallbackTimezone?: string,
): FcmMessage | null {
  const ttl = ttlSeconds(push.expires_at, nowMs);
  const notificationId = asText(push.notification_id);
  if (ttl <= 0 || !notificationId) {
    return null;
  }
  const data: Record<string, string> = { v: DATA_VERSION };
  for (const field of PUSH_DATA_FIELDS) {
    const value = asText(push[field]);
    if (value !== undefined) {
      data[field] = value;
    }
  }
  if (!data.timezone && fallbackTimezone) {
    data.timezone = fallbackTimezone;
  }
  data.device_id = device.device_id;
  return {
    message: {
      token: device.token,
      data,
      android: { priority: "HIGH", ttl: `${ttl}s`, collapse_key: notificationId },
    },
  };
}
