"use client";

import { useState } from "react";
import { useParams, useRouter } from "next/navigation";
import { ChevronLeft } from "lucide-react";
import { usePrayersByCategory } from "@/lib/hooks/use-prayers";
import { CATEGORY_LABELS } from "@/lib/constants";
import { PrayerDetailDrawer } from "@/components/app/prayer-detail-drawer";
import { S } from "@/lib/strings";
import type { Prayer } from "@/lib/types";

export default function PrayerCategoryPage() {
  const params = useParams();
  const router = useRouter();
  const category = typeof params.category === "string" ? params.category : "";
  const { data: prayers, isPending } = usePrayersByCategory(category);
  const [selectedPrayer, setSelectedPrayer] = useState<Prayer | null>(null);
  const label = CATEGORY_LABELS[category] ?? category;

  return (
    <div className="min-h-dvh bg-faith-bg pb-[calc(64px+env(safe-area-inset-bottom))]">
      <div className="px-base pt-[max(env(safe-area-inset-top),20px)]">
        <div className="flex items-center gap-2 pt-2 pb-6">
          <button
            type="button"
            onClick={() => router.back()}
            className="flex h-11 w-11 items-center justify-center rounded-full transition-colors hover:bg-faith-warm active:bg-faith-warm cursor-pointer press-scale"
            aria-label="Natrag"
          >
            <ChevronLeft size={24} className="text-brand" />
          </button>
          <h1 className="faith-heading text-brand">{label}</h1>
        </div>
      </div>

      <div className="px-base pb-6">
        {isPending ? (
          <ul className="space-y-3">
            {Array.from({ length: 5 }).map((_, i) => (
              <li key={i} className="h-16 animate-pulse rounded-2xl bg-faith-warm" />
            ))}
          </ul>
        ) : !prayers || prayers.length === 0 ? (
          <p className="mt-8 text-center text-sm text-gray">{S.loadingError}</p>
        ) : (
          <ul className="space-y-3">
            {prayers.map((prayer) => (
              <li key={prayer.id}>
                <button
                  type="button"
                  onClick={() => setSelectedPrayer(prayer)}
                  className="w-full rounded-2xl border border-gray-divider bg-card p-5 text-left shadow-sm hover:border-faith-gold/40 hover:shadow-md transition-all duration-200 cursor-pointer press-scale"
                >
                  <p className="font-medium text-brand">{prayer.title}</p>
                  <p className="mt-1 line-clamp-2 text-sm text-gray">{prayer.body}</p>
                  {prayer.source && (
                    <span className="mt-2 inline-block rounded-full bg-faith-gold/10 px-3 py-1 text-[11px] text-faith-gold">
                      {prayer.source}
                    </span>
                  )}
                </button>
              </li>
            ))}
          </ul>
        )}
      </div>

      <PrayerDetailDrawer
        prayer={selectedPrayer}
        open={!!selectedPrayer}
        onClose={() => setSelectedPrayer(null)}
      />
    </div>
  );
}
