// Entry point of dispatch-notifications (see handler.ts). The secrets come
// only from the Edge Function secrets of the project (Deno.env).
import { serviceClient } from "../_shared/db.ts";
import { createReporter } from "../_shared/sentry.ts";
import {
  DeliveryGoneError,
  type DeliveryItem,
  type DispatchConfig,
  type DispatchStore,
  type FinishStatus,
  handleDispatch,
  type WebPushTargetResult,
} from "./handler.ts";
import { FcmClient } from "./push/fcm.ts";

function config(): DispatchConfig {
  const apiKey = Deno.env.get("RESEND_API_KEY");
  const from = Deno.env.get("NOTIFICATIONS_FROM");
  return {
    dispatchSecret: Deno.env.get("NOTIFICATIONS_DISPATCH_SECRET"),
    resend: apiKey && from ? { apiKey, from } : undefined,
    negociosWebUrl: Deno.env.get("NEGOCIOS_WEB_URL") || undefined,
    clienteAppUrl: Deno.env.get("CLIENTE_APP_URL") || undefined,
    horeliaOpsEmail: Deno.env.get("HORELIA_OPS_EMAIL")?.trim() || undefined,
    webPush: webPushConfig(),
  };
}

function webPushConfig(): DispatchConfig["webPush"] {
  const privateKey = Deno.env.get("WEB_PUSH_VAPID_PRIVATE_KEY")?.trim();
  const subject = Deno.env.get("WEB_PUSH_SUBJECT")?.trim();
  return privateKey && subject ? { privateKey, subject } : undefined;
}

function store(): DispatchStore {
  const client = serviceClient();
  return {
    async claim(limit: number): Promise<DeliveryItem[]> {
      const { data, error } = await client.rpc("claim_notification_deliveries", { p_limit: limit });
      if (error) {
        throw new Error("claim_failed");
      }
      return (data ?? []) as DeliveryItem[];
    },
    async finish(
      deliveryId: string,
      status: FinishStatus,
      providerId?: string,
      errorCode?: string,
    ) {
      const { error } = await client.rpc("finish_notification_delivery", {
        p_delivery_id: deliveryId,
        p_status: status,
        p_provider_message_id: providerId ?? null,
        p_error_code: errorCode ?? null,
      });
      if (error) {
        // `raise exception 'not_found' using errcode = 'P0002'` in the database.
        if (error.code === "P0002" || error.message === "not_found") {
          throw new DeliveryGoneError();
        }
        throw new Error("finish_failed");
      }
    },
    async forgetDevice(deviceId: string) {
      const { error } = await client.rpc("forget_push_device", { p_device_id: deviceId });
      if (error) {
        throw new Error("forget_failed");
      }
    },
    async finishWebPushTarget(subscriptionId: string, result: WebPushTargetResult) {
      const { error } = await client.rpc("finish_web_push_target", {
        p_subscription_id: subscriptionId,
        p_result: result,
      });
      if (error) {
        throw new Error("finish_web_push_target_failed");
      }
    },
  };
}

// One FCM client per isolate, so the access token is kept between runs. A
// new secret (a rotated key) makes a new client.
let fcm: { secret: string; client: FcmClient } | undefined;

function pushSender(): FcmClient | undefined {
  const secret = Deno.env.get("FCM_SERVICE_ACCOUNT");
  if (!secret || secret.trim() === "") {
    return undefined;
  }
  if (fcm?.secret !== secret) {
    fcm = { secret, client: new FcmClient({ serviceAccount: secret, fetch }) };
  }
  return fcm.client;
}

Deno.serve((req) =>
  handleDispatch(req, {
    store: store(),
    config: config(),
    fetch,
    push: pushSender(),
    reporter: createReporter({
      dsn: Deno.env.get("SENTRY_DSN"),
      environment: Deno.env.get("SENTRY_ENVIRONMENT"),
    }),
  })
);
