import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";

const headers = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, apikey, content-type, x-client-info",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Content-Type": "application/json; charset=utf-8",
};

async function sha256(value: string): Promise<string> {
  const bytes = new TextEncoder().encode(value);
  const digest = await crypto.subtle.digest("SHA-256", bytes);
  return Array.from(new Uint8Array(digest), (b) => b.toString(16).padStart(2, "0")).join("");
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers });
  if (req.method !== "POST") {
    return new Response(JSON.stringify({ error: "method_not_allowed" }), { status: 405, headers });
  }

  const authorization = req.headers.get("Authorization");
  const url = Deno.env.get("SUPABASE_URL");
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!authorization || !url || !anonKey || !serviceKey) {
    return new Response(JSON.stringify({ error: "unauthorized" }), { status: 401, headers });
  }

  let body: { device_fingerprint?: unknown; device_label?: unknown; platform?: unknown };
  try {
    body = await req.json();
  } catch {
    return new Response(JSON.stringify({ error: "invalid_request" }), { status: 400, headers });
  }

  if (typeof body.device_fingerprint !== "string" ||
      body.device_fingerprint.length < 16 || body.device_fingerprint.length > 512 ||
      !/^[\x21-\x7E]+$/.test(body.device_fingerprint) ||
      typeof body.platform !== "string" ||
      !["web", "ios", "other"].includes(body.platform) ||
      (body.device_label !== undefined &&
       body.device_label !== null &&
       (typeof body.device_label !== "string" || body.device_label.length > 160))) {
    return new Response(JSON.stringify({ error: "invalid_request" }), { status: 400, headers });
  }

  const userClient = createClient(url, anonKey, {
    global: { headers: { Authorization: authorization } },
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const { data: authData, error: authError } = await userClient.auth.getUser();
  if (authError || !authData.user) {
    return new Response(JSON.stringify({ error: "unauthorized" }), { status: 401, headers });
  }

  const fingerprintHash = await sha256(body.device_fingerprint);
  const adminClient = createClient(url, serviceKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const { data, error } = await adminClient.rpc("kerto_activate_device", {
    p_user_id: authData.user.id,
    p_device_fingerprint_hash: fingerprintHash,
    p_device_label: typeof body.device_label === "string" ? body.device_label.trim() : null,
    p_platform: body.platform,
  });

  if (error) {
    return new Response(JSON.stringify({ error: "activation_unavailable" }), { status: 503, headers });
  }
  const result = data && typeof data === "object" ? data as Record<string, unknown> : {};
  if (result.ok !== true) {
    const reason = typeof result.code === "string" ? result.code : "activation_denied";
    const status = reason === "device_limit_reached" ? 409 :
      reason === "active_subscription_required" ? 403 :
      reason === "activation_limit_unconfigured" ? 409 : 400;
    return new Response(JSON.stringify({
      activated: false,
      reason,
      activation_limit: result.activation_limit ?? null,
      active_devices: result.active_devices ?? null,
    }), { status, headers });
  }

  return new Response(JSON.stringify({
    activated: true,
    status: result.code,
    device_id: result.device_id,
    activation_limit: result.activation_limit,
    active_devices: result.active_devices ?? null,
  }), { status: 200, headers });
});
