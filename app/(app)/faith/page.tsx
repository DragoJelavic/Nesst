"use client";

import { useState } from "react";
import { Flame } from "lucide-react";
import { useAuth } from "@/lib/hooks/use-auth";
import { useSaint } from "@/lib/hooks/use-saint";
import { usePrayerStreak } from "@/lib/hooks/use-prayer-streak";
import { usePrayerSearch } from "@/lib/hooks/use-prayers";
import { S } from "@/lib/strings";
import { PRAYER_CATEGORIES, CATEGORY_LABELS } from "@/lib/constants";
import { SaintCard } from "@/components/app/saint-card";
import { CategoryCard } from "@/components/app/category-card";
import { PrayerDetailDrawer } from "@/components/app/prayer-detail-drawer";
import type { Prayer } from "@/lib/types";

export default function FaithPage() {
  const { user } = useAuth();
  const saintQ  = useSaint();
  const streakQ = usePrayerStreak(user?.id ?? null);
  const { query, setQuery, results } = usePrayerSearch();
  const [selectedPrayer, setSelectedPrayer] = useState<Prayer | null>(null);

  return (
    <div className="min-h-dvh bg-faith-bg pb-[calc(64px+env(safe-area-inset-bottom))]">
      <div className="px-base pb-6 pt-[max(env(safe-area-inset-top),20px)]">
        <div className="pt-4 pb-6">
          <h1 className="faith-heading text-brand">{S.faith}</h1>
          <p className="faith-patronage mt-1">{S.ordinaryTime}</p>
        </div>

        <div className="mb-5">
          <SaintCard saint={saintQ.data} loading={saintQ.isPending} />
        </div>

        {/* Streak card */}
        <div className="mb-5 flex items-center gap-3 rounded-2xl border border-gray-divider bg-faith-warm p-4 shadow-sm">
          <div className="flex h-10 w-10 items-center justify-center rounded-full bg-faith-gold/10">
            <Flame size={20} className="text-faith-gold" />
          </div>
          <div>
            <p className="text-sm font-semibold text-brand">{S.prayerStreak}</p>
            <p className="faith-patronage">{S.daysInRow(streakQ.data ?? 0)}</p>
          </div>
        </div>

        {/* Search */}
        <div className="relative mb-5">
          <input
            type="text"
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder={S.searchPlaceholder}
            className="w-full rounded-2xl border border-gray-divider bg-card px-base py-3 text-sm text-brand placeholder:text-gray outline-none transition-all duration-200 focus:border-faith-gold focus:ring-2 focus:ring-faith-gold/20"
          />
          {results.length > 0 && (
            <ul className="absolute left-0 right-0 z-10 mt-1 overflow-hidden rounded-2xl border border-gray-divider bg-card shadow-md">
              {results.map((prayer) => (
                <li key={prayer.id}>
                  <button
                    type="button"
                    onClick={() => { setSelectedPrayer(prayer); setQuery(""); }}
                    className="w-full border-b border-gray-divider px-base py-3 text-left text-sm last:border-b-0 hover:bg-faith-bg cursor-pointer transition-colors"
                  >
                    <span className="font-medium text-brand">{prayer.title}</span>
                    <span className="mt-0.5 block truncate text-xs text-gray">{prayer.body}</span>
                  </button>
                </li>
              ))}
            </ul>
          )}
        </div>

        <p className="faith-label mb-4">{S.browsePrayers}</p>
        <div className="grid grid-cols-2 gap-3">
          {PRAYER_CATEGORIES.map(({ key, icon }) => (
            <CategoryCard key={key} categoryKey={key} label={CATEGORY_LABELS[key] ?? key} iconName={icon} />
          ))}
        </div>
      </div>

      <PrayerDetailDrawer prayer={selectedPrayer} open={!!selectedPrayer} onClose={() => setSelectedPrayer(null)} />
    </div>
  );
}
