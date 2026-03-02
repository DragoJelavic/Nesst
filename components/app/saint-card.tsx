import Link from "next/link";
import { format } from "date-fns";
import { hr } from "date-fns/locale";
import { ChevronRight } from "lucide-react";
import { S } from "@/lib/strings";
import type { Saint } from "@/lib/types";

interface SaintCardProps {
  saint: Saint | null | undefined;
  loading?: boolean;
}

export function SaintCard({ saint, loading }: SaintCardProps) {
  const feastDate = format(new Date(), "d. MMMM", { locale: hr });

  if (loading) {
    return (
      <div className="saint-gradient rounded-2xl border border-faith-gold/20 p-5 shadow-sm">
        <div className="space-y-2">
          <div className="h-3 w-24 animate-pulse rounded bg-faith-gold/20" />
          <div className="h-6 w-40 animate-pulse rounded bg-faith-gold/20" />
          <div className="h-3 w-32 animate-pulse rounded bg-faith-gold/10" />
        </div>
      </div>
    );
  }

  if (!saint) return null;

  return (
    <Link href="/home/saint" className="block w-full press-scale cursor-pointer">
      <div className="saint-gradient rounded-2xl border border-faith-gold/20 p-5 shadow-sm">
        <div className="flex items-start justify-between">
          <span className="faith-label">{S.saintOfTheDayLabel}</span>
          <span className="text-xs font-medium text-faith-gold">{feastDate}</span>
        </div>
        <h2
          className="mt-2 text-[26px] font-bold leading-tight text-brand"
          style={{ fontFamily: "var(--font-playfair), Georgia, serif" }}
        >
          {saint.name}
        </h2>
        {saint.patronage && (
          <p className="faith-patronage mt-1">{saint.patronage}</p>
        )}
        <div className="mt-4 flex items-center justify-between">
          <span className="text-xs font-medium text-faith-gold">{S.readBioPrayer}</span>
          <ChevronRight size={16} className="text-faith-gold" />
        </div>
      </div>
    </Link>
  );
}
