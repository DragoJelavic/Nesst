import { describe, it, expect } from "vitest";
import { mapAuthError } from "@/lib/utils/auth-errors";
import { S } from "@/lib/strings";
import type { AuthError } from "@supabase/supabase-js";

// ─── helper ─────────────────────────────────────────────────────────────────

function makeAuthError(message: string): AuthError {
  const err = new Error(message) as AuthError;
  err.name = "AuthError";
  return err;
}

// ─── mapAuthError ────────────────────────────────────────────────────────────

describe("mapAuthError", () => {
  it("maps 'Invalid login credentials' to Croatian invalid credentials string", () => {
    const err = makeAuthError("Invalid login credentials");
    expect(mapAuthError(err)).toBe(S.authInvalidCredentials);
  });

  it("maps 'invalid_credentials' keyword to Croatian invalid credentials string", () => {
    const err = makeAuthError("Error: invalid_credentials");
    expect(mapAuthError(err)).toBe(S.authInvalidCredentials);
  });

  it("maps 'Email not confirmed' to Croatian email not confirmed string", () => {
    const err = makeAuthError("Email not confirmed");
    expect(mapAuthError(err)).toBe(S.authEmailNotConfirmed);
  });

  it("maps 'User already registered' to Croatian user already exists string", () => {
    const err = makeAuthError("User already registered");
    expect(mapAuthError(err)).toBe(S.authUserAlreadyExists);
  });

  it("maps 'weak password' to Croatian weak password string", () => {
    const err = makeAuthError("weak password");
    expect(mapAuthError(err)).toBe(S.authWeakPassword);
  });

  it("maps 'Password should be at least 6 characters' to Croatian weak password string", () => {
    const err = makeAuthError("Password should be at least 6 characters");
    expect(mapAuthError(err)).toBe(S.authWeakPassword);
  });

  it("maps 'rate limit exceeded' to Croatian too many requests string", () => {
    const err = makeAuthError("rate limit exceeded");
    expect(mapAuthError(err)).toBe(S.authTooManyRequests);
  });

  it("maps 'too many requests' to Croatian too many requests string", () => {
    const err = makeAuthError("too many requests");
    expect(mapAuthError(err)).toBe(S.authTooManyRequests);
  });

  it("maps 'network error' to Croatian network error string", () => {
    const err = makeAuthError("network error");
    expect(mapAuthError(err)).toBe(S.networkError);
  });

  it("maps 'SocketException' (case-insensitive) to Croatian network error string", () => {
    const err = makeAuthError("SocketException: connection refused");
    expect(mapAuthError(err)).toBe(S.networkError);
  });

  it("maps an unknown error to generic Croatian auth error string", () => {
    const err = makeAuthError("something completely unexpected");
    expect(mapAuthError(err)).toBe(S.authError);
  });

  it("returns the exact Croatian string for invalid credentials", () => {
    const err = makeAuthError("Invalid login credentials");
    expect(mapAuthError(err)).toBe("Neispravna e-mail adresa ili lozinka.");
  });

  it("returns the exact Croatian string for email not confirmed", () => {
    const err = makeAuthError("Email not confirmed");
    expect(mapAuthError(err)).toBe(
      "E-mail adresa nije potvrđena. Provjerite sandučić."
    );
  });

  it("returns the exact Croatian string for user already exists", () => {
    const err = makeAuthError("User already registered");
    expect(mapAuthError(err)).toBe(
      "Korisnik s ovom e-mail adresom već postoji."
    );
  });

  it("returns the exact Croatian string for weak password", () => {
    const err = makeAuthError("weak password");
    expect(mapAuthError(err)).toBe(
      "Lozinka je preslaba. Koristite najmanje 6 znakova."
    );
  });

  it("returns the exact Croatian string for too many requests", () => {
    const err = makeAuthError("rate limit exceeded");
    expect(mapAuthError(err)).toBe(
      "Previše pokušaja. Pričekajte i pokušajte ponovno."
    );
  });

  it("returns the exact Croatian string for network error", () => {
    const err = makeAuthError("network error");
    expect(mapAuthError(err)).toBe(
      "Nema internetske veze. Provjerite mrežu."
    );
  });

  it("returns the exact Croatian fallback string for unknown errors", () => {
    const err = makeAuthError("unexpected failure");
    expect(mapAuthError(err)).toBe("Došlo je do greške. Pokušajte ponovno.");
  });
});
