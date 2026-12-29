import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const allowedOrigins = new Set([
  "https://taher-islam-portfolio.vercel.app",
  "http://localhost:5000",
  "http://127.0.0.1:5000",
  "http://localhost:8080",
  "http://127.0.0.1:8080",
]);

const jsonHeaders = {
  "Content-Type": "application/json",
  "Cache-Control": "no-store",
};

function response(body: Record<string, unknown>, status: number, origin: string | null) {
  const headers = new Headers(jsonHeaders);
  if (origin && allowedOrigins.has(origin)) {
    headers.set("Access-Control-Allow-Origin", origin);
    headers.set("Vary", "Origin");
  }
  return new Response(JSON.stringify(body), { status, headers });
}

async function hmacIp(ip: string, secret: string): Promise<string> {
  const key = await crypto.subtle.importKey(
    "raw",
    new TextEncoder().encode(secret),
    { name: "HMAC", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const signature = await crypto.subtle.sign("HMAC", key, new TextEncoder().encode(ip));
  return Array.from(new Uint8Array(signature))
    .map((byte) => byte.toString(16).padStart(2, "0"))
    .join("");
}

Deno.serve(async (req: Request) => {
  const origin = req.headers.get("origin");

  if (req.method === "OPTIONS") {
    if (origin && !allowedOrigins.has(origin)) {
      return response({ error: "origin_not_allowed" }, 403, null);
    }
    const headers = new Headers({
      "Access-Control-Allow-Methods": "POST, OPTIONS",
      "Access-Control-Allow-Headers": "authorization, apikey, x-client-info, content-type",
      "Access-Control-Max-Age": "86400",
      "Vary": "Origin",
    });
    if (origin) headers.set("Access-Control-Allow-Origin", origin);
    return new Response(null, { status: 204, headers });
  }

  if (req.method !== "POST") return response({ error: "method_not_allowed" }, 405, origin);
  if (origin && !allowedOrigins.has(origin)) return response({ error: "origin_not_allowed" }, 403, null);

  const rawBody = await req.text();
  if (new TextEncoder().encode(rawBody).byteLength > 12_000) {
    return response({ error: "payload_too_large" }, 413, origin);
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!supabaseUrl || !serviceRoleKey) {
    return response({ error: "server_not_configured" }, 503, origin);
  }

  let payload: Record<string, unknown>;
  try {
    payload = JSON.parse(rawBody) as Record<string, unknown>;
  } catch {
    return response({ error: "invalid_json" }, 400, origin);
  }
  if (!payload || typeof payload !== "object" || Array.isArray(payload)) {
    return response({ error: "invalid_json" }, 400, origin);
  }

  const senderName = typeof payload.sender_name === "string" ? payload.sender_name.trim() : "";
  const senderEmail = typeof payload.sender_email === "string" ? payload.sender_email.trim() : "";
  const subject = typeof payload.subject === "string" ? payload.subject.trim() : "";
  const message = typeof payload.message === "string" ? payload.message.trim() : "";

  if (
    senderName.length < 2 || senderName.length > 120 ||
    senderEmail.length > 254 ||
    !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(senderEmail) ||
    subject.length < 2 || subject.length > 160 ||
    message.length < 10 || message.length > 5000
  ) {
    return response({ error: "invalid_contact_submission" }, 400, origin);
  }

  // Require a Supabase Auth session created by successful email OTP verification.
  const authorization = req.headers.get("authorization") ?? "";
  const accessToken = authorization.match(/^Bearer\\s+(.+)$/i)?.[1];
  if (!accessToken) return response({ error: "email_verification_required" }, 401, origin);

  const supabase = createClient(supabaseUrl, serviceRoleKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const { data: authData, error: authError } = await supabase.auth.getUser(accessToken);
  const verifiedUser = authData?.user;
  const verifiedEmail = verifiedUser?.email?.trim().toLowerCase() ?? "";
  if (authError || !verifiedUser || !verifiedUser.email_confirmed_at || verifiedEmail !== senderEmail.toLowerCase()) {
    return response({ error: "verified_email_required" }, 401, origin);
  }

  const ip = req.headers.get("cf-connecting-ip") ??
    req.headers.get("x-forwarded-for")?.split(",")[0].trim() ??
    "unknown";
  const ipHash = await hmacIp(ip, serviceRoleKey);
  const { error } = await supabase.rpc("submit_contact_message", {
    p_ip_hash: ipHash,
    p_sender_name: senderName,
    p_sender_email: senderEmail,
    p_subject: subject,
    p_message: message,
  });

  if (error) {
    if (error.message?.includes("rate_limit_exceeded")) {
      return response({ error: "rate_limit_exceeded" }, 429, origin);
    }
    if (error.message?.includes("invalid_contact_submission")) {
      return response({ error: "invalid_contact_submission" }, 400, origin);
    }
    console.error("Contact submission failed:", error.code ?? "unknown");
    return response({ error: "contact_submission_failed" }, 500, origin);
  }

  return response({ success: true }, 200, origin);
});
