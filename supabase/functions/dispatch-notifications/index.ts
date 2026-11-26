// Entry point of dispatch-notifications (see handler.ts). The secrets come
// only from the Edge Function secrets of the project (Deno.env).
import { serviceClient } from "../_shared/db.ts";
import {
  type DeliveryItem,
  type DispatchConfig,
  type DispatchStore,
  type FinishStatus,
  handleDispatch,
} from "./handler.ts";

function config(): DispatchConfig {
  const apiKey = Deno.env.get("RESEND_API_KEY");
  const from = Deno.env.get("NOTIFICATIONS_FROM");
  return {
    dispatchSecret: Deno.env.get("NOTIFICATIONS_DISPATCH_SECRET"),
    resend: apiKey && from ? { apiKey, from } : undefined,
    negociosWebUrl: Deno.env.get("NEGOCIOS_WEB_URL") || undefined,
  };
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
        throw new Error("finish_failed");
      }
    },
  };
}

Deno.serve((req) => handleDispatch(req, { store: store(), config: config(), fetch }));
