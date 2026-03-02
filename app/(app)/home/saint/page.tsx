"use client";

import Link from "next/link";
import { format } from "date-fns";
import { hr } from "date-fns/locale";
import { toast } from "sonner";
import { ChevronLeft, Flame } from "lucide-react";
import { useAuth } from "@/lib/hooks/use-auth";
import { useSaint } from "@/lib/hooks/use-saint";
import { useHasPrayedToday } from "@/lib/hooks/use-prayer-streak";
import { usePray } from "@/lib/hooks/use-pray";
import { useQuery } from "@tanstack/react-query";
import { createClient } from "@/lib/supabase/client";
import { S } from "@/lib/strings";
import { PrayButton } from "@/components/app/pray-button";
import type { Couple } from "@/lib/types";

export default function SaintPage() {
  const { user, profile } = useAuth();
  const userId = user?.id ?? null;

  const supabase = createClient();
  const { data: couple } = useQuery<Couple | null>({
    queryKey: ["couple", profile?.couple_id],
    queryFn: async () => {
      if (!profile?.couple_id) return null;
      const { data } = await supabase.from("couples").select("*").eq("id", profile.couple_id).single();
      return data as Couple | null;
    },
    enabled: !!profile?.couple_id,
  });

  const saintQ       = useSaint();
  const hasPrayedQ   = useHasPrayedToday(userId);
  const prayMutation = usePray(userId, couple?.id ?? null);

  const saint     = saintQ.data;
  const hasPrayed = hasPrayedQ.data ?? false;
  const feastDate = format(new Date(), "d. MMMM", { locale: hr });

  if (saintQ.isPending) {
    return (
      <div className="flex min-h-dvh items-center justify-center bg-faith-bg">
        <div className="h-8 w-8 animate-spin rounded-full border-2 border-faith-gold border-t-transparent" />
      </div>
    );
  }

  if (!saint) {
    return (
      <div className="flex min-h-dvh flex-col bg-faith-bg px-base pt-[max(env(safe-area-inset-top),20px)]">
        <Link
          href="/home"
          className="mt-2 inline-flex h-11 w-11 items-center justify-center rounded-full hover:bg-faith-warm transition-colors press-scale"
        >
          <ChevronLeft size={24} className="text-brand" />
        </Link>
        <div className="flex flex-1 items-center justify-center">
          <p className="text-gray">Nema sveca za danas.</p>
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-dvh bg-faith-bg pb-10">
      <div className="px-base pt-[max(env(safe-area-inset-top),20px)]">
        {/* Back */}
        <Link
          href="/home"
          className="mt-2 mb-6 inline-flex h-11 w-11 items-center justify-center rounded-full hover:bg-faith-warm transition-colors press-scale"
        >
          <ChevronLeft size={24} className="text-brand" />
        </Link>

        {/* Icon circle */}
        <div className="mb-8 flex justify-center">
          <div className="flex h-20 w-20 items-center justify-center rounded-full bg-gradient-to-br from-faith-gold to-[#D4A843] shadow-md">
            <Flame size={32} className="text-white" />
          </div>
        </div>

        {/* Feast info */}
        <div className="mb-8 text-center">
          <p className="faith-label mb-1">{S.feastDayLabel}</p>
          <p className="faith-patronage">{feastDate}</p>
        </div>

        {/* Saint name */}
        <h1 className="faith-heading mb-1 text-center text-brand">{saint.name}</h1>
        {saint.patronage && (
          <p className="faith-patronage text-center">{saint.patronage}</p>
        )}

        {/* Biography */}
        <p className="faith-body mt-8">{saint.biography}</p>

        {/* Gold divider */}
        <div className="my-8 h-px w-full bg-gradient-to-r from-transparent via-faith-gold to-transparent" />

        {/* Prayer section */}
        <p className="faith-label mb-4">{S.prayerLabel}</p>
        <p className="faith-prayer mb-8">{saint.prayer}</p>

        {/* Pray button */}
        <PrayButton
          hasPrayed={hasPrayed}
          loading={prayMutation.isPending}
          onPray={() =>
            prayMutation.mutate(undefined, {
              onSuccess: () => toast.success(S.prayedBlessing),
            })
          }
        />
      </div>
    </div>
  );
}
