"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { Eye, EyeOff } from "lucide-react";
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
      if (!name.trim())     { setError(S.fieldRequiredName);     setLoading(false); return; }
      if (!email.trim())    { setError(S.fieldRequiredEmail);    setLoading(false); return; }
      if (!password.trim()) { setError(S.fieldRequiredPassword); setLoading(false); return; }
      const ok = await signUpWithEmail(email, password, name);
      if (ok) {
        toast.success(S.signUpSuccess);
        setIsSignUp(false);
        setPassword("");
      }
    } else {
      if (!email.trim())    { setError(S.fieldRequiredEmail);    setLoading(false); return; }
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
      <div className="w-full max-w-sm space-y-8">
        {/* Logo */}
        <div className="text-center">
          <h1
            className="text-[40px] font-bold text-brand"
            style={{ fontFamily: "var(--font-playfair), Georgia, serif" }}
          >
            Nesst
          </h1>
          <p className="faith-patronage mt-1">{S.appSubtitle}</p>
        </div>

        {/* Apple Sign In */}
        <Button
          onClick={signInWithApple}
          className="h-12 w-full rounded-full bg-brand text-base font-semibold text-white hover:bg-brand/90 press-scale"
        >
          {S.signInWithApple}
        </Button>

        {/* Divider */}
        <div className="flex items-center gap-3">
          <div className="h-px flex-1 bg-gray-divider" />
          <span className="text-sm text-gray">{S.orContinueWithEmail}</span>
          <div className="h-px flex-1 bg-gray-divider" />
        </div>

        {/* Email Form */}
        <form onSubmit={handleSubmit} className="flex flex-col gap-3">
          {isSignUp && (
            <Input
              placeholder={S.name}
              value={name}
              onChange={(e) => setName(e.target.value)}
              autoComplete="name"
              className="h-12 rounded-2xl border-gray-divider"
            />
          )}
          <Input
            type="email"
            placeholder={S.email}
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            autoComplete="email"
            className="h-12 rounded-2xl border-gray-divider"
          />
          <div className="relative">
            <Input
              type={showPassword ? "text" : "password"}
              placeholder={S.password}
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              autoComplete={isSignUp ? "new-password" : "current-password"}
              className="h-12 rounded-2xl border-gray-divider pr-12"
            />
            <button
              type="button"
              onClick={() => setShowPassword(!showPassword)}
              className="absolute right-3 top-1/2 -translate-y-1/2 flex h-8 w-8 items-center justify-center rounded-full text-gray transition-colors hover:bg-gray-divider cursor-pointer"
            >
              {showPassword ? <EyeOff size={18} /> : <Eye size={18} />}
            </button>
          </div>

          {error && <p className="text-center text-sm text-pulse">{error}</p>}

          <Button
            type="submit"
            disabled={loading}
            className="h-12 w-full rounded-full bg-accent font-semibold text-white hover:bg-accent/90 press-scale"
          >
            {isSignUp ? S.createAccount : S.signIn}
          </Button>
        </form>

        {/* Footer links */}
        <div className="flex flex-col items-center gap-2 text-sm">
          {!isSignUp && (
            <button
              type="button"
              onClick={handleForgotPassword}
              className="font-medium text-gray underline-offset-2 hover:underline cursor-pointer"
            >
              {S.forgotPassword}
            </button>
          )}
          <button
            type="button"
            onClick={() => { setIsSignUp(!isSignUp); setError(null); }}
            className="font-semibold text-brand cursor-pointer"
          >
            {isSignUp ? S.signIn : S.createAccount}
          </button>
        </div>
      </div>
    </div>
  );
}
