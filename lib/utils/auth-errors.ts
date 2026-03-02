import { S } from "@/lib/strings";
import type { AuthError } from "@supabase/supabase-js";

export function mapAuthError(error: AuthError): string {
  const msg = error.message.toLowerCase();
  if (msg.includes("invalid login credentials") || msg.includes("invalid_credentials"))
    return S.authInvalidCredentials;
  if (msg.includes("email not confirmed")) return S.authEmailNotConfirmed;
  if (msg.includes("user already registered")) return S.authUserAlreadyExists;
  if (msg.includes("weak password") || msg.includes("password should be"))
    return S.authWeakPassword;
  if (msg.includes("rate limit") || msg.includes("too many requests"))
    return S.authTooManyRequests;
  if (msg.includes("network") || msg.includes("socketexception"))
    return S.networkError;
  return S.authError;
}
