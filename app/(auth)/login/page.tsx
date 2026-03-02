"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { useAuth } from "@/lib/hooks/use-auth";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { S } from "@/lib/strings";
import { toast } from "sonner";

export default function LoginPage() {
  const router = useRouter();
  const { signInWithEmail, signUpWithEmail, signInWithApple, resetPassword, error, setError } =
    useAuth();
  const [isSignUp, setIsSignUp] = useState(false);
  const [name, setName] = useState("");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [loading, setLoading] = useState(false);

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    setLoading(true);
    setError(null);

    if (isSignUp) {
      if (!name.trim()) { setError(S.fieldRequiredName); setLoading(false); return; }
      if (!email.trim()) { setError(S.fieldRequiredEmail); setLoading(false); return; }
      if (!password.trim()) { setError(S.fieldRequiredPassword); setLoading(false); return; }
      const ok = await signUpWithEmail(email, password, name);
      if (ok) {
        toast.success(S.signUpSuccess);
        setIsSignUp(false);
        setPassword("");
      }
    } else {
      if (!email.trim()) { setError(S.fieldRequiredEmail); setLoading(false); return; }
      if (!password.trim()) { setError(S.fieldRequiredPassword); setLoading(false); return; }
      const ok = await signInWithEmail(email, password);
      if (ok) router.push("/partner-invite");
    }

    setLoading(false);
  }

  async function handleForgotPassword() {
    if (!email.trim()) { setError(S.fieldRequiredEmail); return; }
    const ok = await resetPassword(email);
    if (ok) toast.success(S.passwordResetSent);
  }

  return (
    <div className="flex min-h-dvh flex-col items-center justify-center px-base">
      <div className="w-full max-w-sm space-y-xl">
        {/* Logo */}
        <div className="text-center">
          <h1 className="font-display text-[40px] font-bold text-brand">Nesst</h1>
          <p className="faith-patronage">{S.appSubtitle}</p>
        </div>

        {/* Apple Sign In */}
        <Button
          onClick={signInWithApple}
          className="h-[52px] w-full rounded-[10px] bg-black text-base font-medium text-white hover:bg-black/90"
        >
          {S.signInWithApple}
        </Button>

        {/* Divider */}
        <div className="flex items-center gap-md">
          <div className="h-px flex-1 bg-gray-light" />
          <span className="text-sm text-gray">{S.orContinueWithEmail}</span>
          <div className="h-px flex-1 bg-gray-light" />
        </div>

        {/* Email Form */}
        <form onSubmit={handleSubmit} className="space-y-md">
          {isSignUp && (
            <Input
              placeholder={S.name}
              value={name}
              onChange={(e) => setName(e.target.value)}
              autoComplete="name"
            />
          )}
          <Input
            type="email"
            placeholder={S.email}
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            autoComplete="email"
          />
          <div className="relative">
            <Input
              type={showPassword ? "text" : "password"}
              placeholder={S.password}
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              autoComplete={isSignUp ? "new-password" : "current-password"}
            />
            <button
              type="button"
              onClick={() => setShowPassword(!showPassword)}
              className="absolute right-3 top-1/2 -translate-y-1/2 text-sm text-gray"
            >
              {showPassword ? "🙈" : "👁"}
            </button>
          </div>

          {error && <p className="text-center text-sm text-pulse">{error}</p>}

          <Button
            type="submit"
            disabled={loading}
            className="w-full rounded-button bg-accent hover:bg-accent/90"
          >
            {isSignUp ? S.createAccount : S.signIn}
          </Button>
        </form>

        {/* Footer links */}
        <div className="flex flex-col items-center gap-sm text-sm">
          {!isSignUp && (
            <button type="button" onClick={handleForgotPassword} className="text-accent">
              {S.forgotPassword}
            </button>
          )}
          <button
            type="button"
            onClick={() => { setIsSignUp(!isSignUp); setError(null); }}
            className="font-medium text-accent"
          >
            {isSignUp ? S.signIn : S.createAccount}
          </button>
        </div>
      </div>
    </div>
  );
}
