"use client";

import { useState, useEffect } from "react";
import { useRouter } from "next/navigation";
import { useAuth } from "@/lib/hooks/use-auth";
import { useCouple } from "@/lib/hooks/use-couple";
import { GenderChip } from "@/components/app/gender-chip";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { S } from "@/lib/strings";
import { shareInviteCode } from "@/lib/utils/share";
import { toast } from "sonner";
import type { Couple } from "@/lib/types";

type Step = "initial" | "created" | "joining" | "profileSetup";

export default function PartnerInvitePage() {
  const router = useRouter();
  const { user, profile, profileLoading } = useAuth();
  const { createCouple, joinCouple, updateProfile, watchForPartner, partnerJoined } =
    useCouple(user?.id);

  const [step, setStep] = useState<Step>("initial");
  const [couple, setCouple] = useState<Couple | null>(null);
  const [joinCode, setJoinCode] = useState("");
  const [name, setName] = useState("");
  const [gender, setGender] = useState<"M" | "F" | null>(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  // Auto-redirect if profile is complete
  useEffect(() => {
    if (profile && profile.couple_id && profile.name && profile.gender) {
      router.push("/home");
    }
  }, [profile, router]);

  // Pre-fill name from profile
  useEffect(() => {
    if (profile?.name) setName(profile.name);
    if (profile?.gender) setGender(profile.gender);
  }, [profile]);

  // Watch for partner joining
  useEffect(() => {
    if (couple?.id && step === "created") {
      const cleanup = watchForPartner(couple.id);
      return cleanup;
    }
  }, [couple, step, watchForPartner]);

  // Partner joined — advance to profile setup
  useEffect(() => {
    if (partnerJoined && step === "created") {
      setStep("profileSetup");
    }
  }, [partnerJoined, step]);

  async function handleCreate() {
    setLoading(true);
    const data = await createCouple();
    if (data) { setCouple(data); setStep("created"); }
    setLoading(false);
  }

  async function handleJoin() {
    setLoading(true);
    setError(null);
    try {
      await joinCouple(joinCode);
      setStep("profileSetup");
    } catch (e) {
      setError(e instanceof Error ? e.message : S.invalidCode);
    }
    setLoading(false);
  }

  async function handleProfileSave() {
    if (!name.trim() || !gender) return;
    setLoading(true);
    await updateProfile(name.trim(), gender);
    toast.success(S.profileSaved);
    setLoading(false);
    router.push("/home");
  }

  if (profileLoading) {
    return (
      <div className="flex min-h-dvh items-center justify-center">
        <div className="h-8 w-8 animate-spin rounded-full border-2 border-accent border-t-transparent" />
      </div>
    );
  }

  if (profile?.couple_id && (!profile.name || !profile.gender) && step === "initial") {
    return <ProfileSetup name={name} gender={gender} loading={loading} setName={setName} setGender={setGender} onSave={handleProfileSave} />;
  }

  return (
    <div className="flex min-h-dvh flex-col items-center justify-center px-base">
      <div className="w-full max-w-sm space-y-xl">
        <div className="text-center">
          <h1 className="font-display text-[28px] font-bold text-brand">{S.connectPartner}</h1>
          <p className="mt-sm text-sm text-gray">{S.createNestSubtitle}</p>
        </div>

        {step === "initial" && (
          <div className="space-y-md">
            <Button onClick={handleCreate} disabled={loading} className="w-full rounded-button bg-accent hover:bg-accent/90">
              {S.createNest}
            </Button>
            <Button variant="outline" onClick={() => setStep("joining")} className="w-full rounded-button">
              {S.joinHere}
            </Button>
          </div>
        )}

        {step === "created" && couple && (
          <div className="space-y-lg text-center">
            <p className="faith-label">{S.yourInviteCode}</p>
            <p className="font-mono text-[28px] font-bold tracking-[4px] text-brand">
              {couple.invite_code}
            </p>
            <Button onClick={() => shareInviteCode(couple.invite_code)} className="rounded-button bg-accent hover:bg-accent/90">
              {S.shareCode}
            </Button>
            <div className="flex items-center justify-center gap-sm">
              <div className="h-4 w-4 animate-spin rounded-full border-2 border-accent border-t-transparent" />
              <span className="text-sm text-gray">{S.waitingForPartner}</span>
            </div>
          </div>
        )}

        {step === "joining" && (
          <div className="space-y-md">
            <Input
              placeholder="ABC123"
              value={joinCode}
              onChange={(e) => setJoinCode(e.target.value.toUpperCase())}
              maxLength={6}
              className="text-center font-mono text-xl uppercase tracking-[4px]"
            />
            {error && <p className="text-center text-sm text-pulse">{error}</p>}
            <Button onClick={handleJoin} disabled={loading || joinCode.length < 6} className="w-full rounded-button bg-accent hover:bg-accent/90">
              {S.join}
            </Button>
            <Button variant="ghost" onClick={() => { setStep("initial"); setError(null); }} className="w-full">
              ←
            </Button>
          </div>
        )}

        {step === "profileSetup" && (
          <ProfileSetup name={name} gender={gender} loading={loading} setName={setName} setGender={setGender} onSave={handleProfileSave} />
        )}
      </div>
    </div>
  );
}

function ProfileSetup({
  name, gender, loading,
  setName, setGender, onSave,
}: {
  name: string;
  gender: "M" | "F" | null;
  loading: boolean;
  setName: (v: string) => void;
  setGender: (v: "M" | "F") => void;
  onSave: () => void;
}) {
  return (
    <div className="flex min-h-dvh flex-col items-center justify-center px-base">
      <div className="w-full max-w-sm space-y-xl">
        <h2 className="text-center text-xl font-bold text-brand">{S.profileSetup}</h2>
        <Input
          placeholder={S.name}
          value={name}
          onChange={(e) => setName(e.target.value)}
          autoComplete="name"
        />
        <div className="space-y-sm">
          <p className="text-sm font-medium text-gray">{S.selectGender}</p>
          <div className="flex gap-md">
            <GenderChip label={S.male}   selected={gender === "M"} color="#5B8DEF" onSelect={() => setGender("M")} />
            <GenderChip label={S.female} selected={gender === "F"} color="#E991B6" onSelect={() => setGender("F")} />
          </div>
        </div>
        <Button onClick={onSave} disabled={loading || !name.trim() || !gender} className="w-full rounded-button bg-accent hover:bg-accent/90">
          {S.save}
        </Button>
      </div>
    </div>
  );
}
