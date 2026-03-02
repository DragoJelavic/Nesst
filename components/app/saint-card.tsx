import Link from "next/link";
import { S } from "@/lib/strings";
import type { Saint } from "@/lib/types";

interface SaintCardProps {
  saint: Saint | null | undefined;
  loading?: boolean;
}

export function SaintCard({ saint, loading }: SaintCardProps) {
  if (loading) {
    return (
      <div className="w-full rounded-card border border-faith-gold/15 bg-gradient-to-r from-faith-bg to-faith-warm p-base">
        <div className="space-y-2">
          <div className="h-3 w-24 animate-pulse rounded bg-faith-gold/20" />
          <div className="h-5 w-40 animate-pulse rounded bg-faith-gold/20" />
          <div className="h-3 w-32 animate-pulse rounded bg-faith-gold/10" />
        </div>
      </div>
    );
  }

  if (!saint) return null;

  return (
    <Link href="/home/saint" className="block w-full">
      <div className="w-full rounded-card border border-faith-gold/15 bg-gradient-to-r from-faith-bg to-faith-warm p-base">
        <p className="faith-label mb-1">{S.saintOfTheDayLabel}</p>
        <p className="faith-subheading text-brand">{saint.name}</p>
        {saint.patronage && (
          <p className="faith-patronage mt-0.5">{saint.patronage}</p>
        )}
        <p className="mt-2 text-sm text-accent">{S.readBioPrayer}</p>
      </div>
    </Link>
  );
}
