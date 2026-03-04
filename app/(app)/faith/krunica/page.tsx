"use client";

import { useRef, useState, useEffect, useCallback } from "react";
import { useRouter } from "next/navigation";
import { ChevronLeft, Flame } from "lucide-react";
import { useAuth } from "@/lib/hooks/use-auth";
import { usePrayerStreak } from "@/lib/hooks/use-prayer-streak";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { createClient } from "@/lib/supabase/client";
import { S } from "@/lib/strings";
import { haptic } from "@/lib/utils/haptics";
import {
  getMysterySetForDay,
  MYSTERY_SETS,
  PRAYERS,
} from "@/lib/krunica-data";

// Section IDs for IntersectionObserver
const UVOD_ID = "krunica-uvod";
const mysteryId = (n: number) => `krunica-mystery-${n}`;
const ZAVRSETAK_ID = "krunica-zavrsetak";

export default function KrunicaPage() {
  const router = useRouter();
  const { user, profile } = useAuth();
  const userId   = user?.id ?? null;
  const coupleId = profile?.couple_id ?? null;
  const supabase = createClient();
  const queryClient = useQueryClient();

  const mysterySetKey = getMysterySetForDay(new Date().getDay());
  const mysterySet    = MYSTERY_SETS[mysterySetKey];

  const [stickyLabel, setStickyLabel] = useState<string | null>(null);
  const [completed, setCompleted]     = useState(false);
  const streakQ = usePrayerStreak(userId);

  // IntersectionObserver — track which mystery section is in view
  const observerRef = useRef<IntersectionObserver | null>(null);

  const updateSticky = useCallback((entries: IntersectionObserverEntry[]) => {
    for (const entry of entries) {
      if (entry.isIntersecting) {
        const id = entry.target.id;
        if (id === UVOD_ID || id === ZAVRSETAK_ID) {
          setStickyLabel(null);
        } else {
          const match = id.match(/krunica-mystery-(\d+)/);
          if (match) {
            const n = parseInt(match[1], 10);
            const mystery = mysterySet.mysteries[n - 1];
            if (mystery) setStickyLabel(`${mystery.number}. otajstvo · ${mysterySet.label}`);
          }
        }
      }
    }
  }, [mysterySet]);

  useEffect(() => {
    observerRef.current = new IntersectionObserver(updateSticky, {
      rootMargin: "-60px 0px -60% 0px",
      threshold: 0,
    });
    const ids = [UVOD_ID, ...mysterySet.mysteries.map((m) => mysteryId(m.number)), ZAVRSETAK_ID];
    ids.forEach((id) => {
      const el = document.getElementById(id);
      if (el) observerRef.current?.observe(el);
    });
    return () => observerRef.current?.disconnect();
  }, [updateSticky, mysterySet]);

  const finishMutation = useMutation({
    mutationFn: async () => {
      if (!userId || !coupleId) return;
      await supabase.from("prayer_completions").insert({
        user_id: userId,
        couple_id: coupleId,
        prayer_type: "krunica",
        prayer_ref: mysterySetKey,
      });
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["prayer-streak", userId] });
      queryClient.invalidateQueries({ queryKey: ["prayed-today", userId] });
      setCompleted(true);
    },
  });

  return (
    <div className="relative min-h-dvh bg-faith-bg pb-[calc(80px+env(safe-area-inset-bottom))]">
      {/* Header */}
      <div className="sticky top-0 z-20 bg-faith-bg/95 backdrop-blur">
        <div className="flex items-center gap-2 px-base pt-[max(env(safe-area-inset-top),20px)] pb-3">
          <button
            type="button"
            onClick={() => router.back()}
            className="flex h-11 w-11 items-center justify-center rounded-full transition-colors hover:bg-faith-warm cursor-pointer press-scale"
            aria-label="Natrag"
          >
            <ChevronLeft size={24} className="text-brand" />
          </button>
          <div>
            <h1 className="faith-heading text-brand">{S.krunica}</h1>
            <p className="text-xs text-faith-gold font-medium">{mysterySet.label}</p>
          </div>
        </div>

        {/* Sticky mystery indicator */}
        {stickyLabel && (
          <div className="border-t border-gray-divider bg-faith-bg/95 px-base py-2">
            <p className="text-xs font-medium text-faith-gold">{stickyLabel}</p>
          </div>
        )}
      </div>

      {/* Scrollable content */}
      <div className="px-base py-6 space-y-8">

        {/* Uvodni dio */}
        <section id={UVOD_ID}>
          <SectionLabel>{S.krunicaUvod}</SectionLabel>

          <PrayerBlock label="Apostolsko vjerovanje">
            {PRAYERS.vjerovanje}
          </PrayerBlock>

          <PrayerBlock label="Oče naš">
            {PRAYERS.oceNas}
          </PrayerBlock>

          {PRAYERS.zdravoMarijoUvod.map((intention, i) => (
            <PrayerBlock key={i} label={`Zdravo Marijo ${i + 1}/3`}>
              {PRAYERS.zdravoMarijoBase(intention)}
            </PrayerBlock>
          ))}

          <PrayerBlock label="Slava Ocu">
            {PRAYERS.slavaOcu}
          </PrayerBlock>
        </section>

        {/* 5 mysteries */}
        {mysterySet.mysteries.map((mystery) => (
          <section key={mystery.number} id={mysteryId(mystery.number)}>
            {/* Mystery announcement card */}
            <div className="mb-4 rounded-2xl bg-faith-gold/10 border border-faith-gold/20 px-5 py-4">
              <p className="text-sm font-semibold text-faith-gold leading-snug">
                {mystery.announcement}
              </p>
            </div>

            <PrayerBlock label="Oče naš">
              {PRAYERS.oceNas}
            </PrayerBlock>

            {Array.from({ length: 10 }).map((_, i) => (
              <PrayerBlock key={i} label={`Zdravo Marijo ${i + 1}/10`}>
                {PRAYERS.zdravoMarijoBase(mystery.text)}
              </PrayerBlock>
            ))}

            <PrayerBlock label="Slava Ocu">
              {PRAYERS.slavaOcu}
            </PrayerBlock>

            <PrayerBlock label="Fátimska molitva">
              {PRAYERS.fatima}
            </PrayerBlock>
          </section>
        ))}

        {/* Završetak */}
        <section id={ZAVRSETAK_ID}>
          <SectionLabel>{S.krunicaZavrstak}</SectionLabel>

          <PrayerBlock label="Zdravo Kraljice">
            {PRAYERS.zdravoKraljice}
          </PrayerBlock>

          <button
            type="button"
            onClick={() => { haptic("heavy"); finishMutation.mutate(); }}
            disabled={finishMutation.isPending || completed}
            className="mt-6 w-full rounded-full bg-faith-gold py-3 text-sm font-semibold text-white transition-all duration-200 press-scale hover:bg-faith-gold/90 disabled:opacity-50 cursor-pointer"
          >
            {S.krunicaFinish}
          </button>
        </section>
      </div>

      {/* Completion overlay */}
      {completed && (
        <div className="fixed inset-0 z-50 flex items-end justify-center bg-black/40 px-4 pb-[calc(40px+env(safe-area-inset-bottom))]">
          <div className="w-full max-w-sm rounded-3xl bg-faith-warm p-8 text-center shadow-2xl">
            <div className="mx-auto mb-4 flex h-14 w-14 items-center justify-center rounded-full bg-faith-gold/15">
              <Flame size={28} className="text-faith-gold" />
            </div>
            <h2 className="faith-heading mb-1 text-brand">{S.krunicaCompleted}</h2>
            <p className="faith-patronage mb-1">{mysterySet.label}</p>
            <p className="text-sm text-faith-gold font-medium mb-6">
              {S.daysInRow(streakQ.data ?? 0)}
            </p>
            <button
              type="button"
              onClick={() => router.replace("/faith")}
              className="w-full rounded-full bg-brand py-3 text-sm font-semibold text-white press-scale cursor-pointer"
            >
              {S.krunicaClose}
            </button>
          </div>
        </div>
      )}
    </div>
  );
}

function SectionLabel({ children }: { children: React.ReactNode }) {
  return (
    <p className="mb-4 text-xs font-semibold uppercase tracking-widest text-faith-gold/70">
      {children}
    </p>
  );
}

function PrayerBlock({ label, children }: { label: string; children: React.ReactNode }) {
  return (
    <div className="mb-4 rounded-2xl border border-gray-divider bg-card px-5 py-4 shadow-sm">
      <p className="mb-2 text-[11px] font-semibold uppercase tracking-wide text-gray">{label}</p>
      <p className="faith-prayer whitespace-pre-line leading-relaxed">{children}</p>
    </div>
  );
}
