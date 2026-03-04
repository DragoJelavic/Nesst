"use client";

import { useState, useRef } from "react";
import Link from "next/link";
import { format } from "date-fns";
import { hr } from "date-fns/locale";
import { ChevronRight } from "lucide-react";
import { useDrag } from "@use-gesture/react";
import { useSaint } from "@/lib/hooks/use-saint";
import { S } from "@/lib/strings";
import { cn } from "@/lib/utils";

export function SaintCard() {
  const [showTomorrow, setShowTomorrow] = useState(false);
  const todayQ = useSaint(0);
  const tomorrowQ = useSaint(1);

  const containerRef = useRef<HTMLDivElement>(null);
  const [dragX, setDragX] = useState(0);

  const bind = useDrag(
    ({ active, movement: [mx], cancel }) => {
      if (active) {
        setDragX(mx);
      } else {
        if (mx < -60 && !showTomorrow) {
          setShowTomorrow(true);
        } else if (mx > 60 && showTomorrow) {
          setShowTomorrow(false);
        }
        setDragX(0);
      }
    },
    { axis: "x", filterTaps: true }
  );

  const loading = showTomorrow ? tomorrowQ.isPending : todayQ.isPending;
  const saint = showTomorrow ? tomorrowQ.data : todayQ.data;
  const feastDate = format(
    showTomorrow ? new Date(Date.now() + 86400000) : new Date(),
    "d. MMMM",
    { locale: hr }
  );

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

  const cardContent = (
    <div
      ref={containerRef}
      {...bind()}
      className="saint-gradient rounded-2xl border border-faith-gold/20 p-5 shadow-sm touch-pan-y"
      style={{ transform: `translateX(${dragX * 0.3}px)`, transition: dragX === 0 ? "transform 0.2s" : "none" }}
    >
      <div className="flex items-start justify-between">
        <span className="faith-label">{S.saintOfTheDayLabel}</span>
        <span className={cn("text-xs font-medium", showTomorrow ? "text-accent" : "text-faith-gold")}>
          {showTomorrow ? S.tomorrow : feastDate}
        </span>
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
        {showTomorrow ? (
          <span className="text-xs font-medium text-gray">{S.swipeForTomorrow.replace("→", "←").replace("sutrašnjeg", "današnjeg")}</span>
        ) : (
          <>
            <span className="text-xs font-medium text-faith-gold">{S.readBioPrayer}</span>
            <ChevronRight size={16} className="text-faith-gold" />
          </>
        )}
      </div>
      {!showTomorrow && (
        <p className="mt-2 text-[10px] text-gray/60">{S.swipeForTomorrow}</p>
      )}
    </div>
  );

  // Today's card links to saint detail; tomorrow's doesn't
  if (showTomorrow) {
    return cardContent;
  }

  return (
    <Link href="/home/saint" className="block w-full press-scale cursor-pointer">
      {cardContent}
    </Link>
  );
}
