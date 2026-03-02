"use client";

import { Drawer, DrawerContent, DrawerHeader, DrawerTitle } from "@/components/ui/drawer";
import type { Prayer } from "@/lib/types";

interface PrayerDetailDrawerProps {
  prayer: Prayer | null;
  open: boolean;
  onClose: () => void;
}

export function PrayerDetailDrawer({ prayer, open, onClose }: PrayerDetailDrawerProps) {
  return (
    <Drawer open={open} onOpenChange={(v) => { if (!v) onClose(); }}>
      <DrawerContent className="max-h-[90dvh] bg-faith-bg">
        {prayer && (
          <div className="overflow-y-auto px-base pb-[calc(24px+env(safe-area-inset-bottom))]">
            <DrawerHeader className="px-0 pb-4 pt-2">
              <DrawerTitle asChild>
                <h2 className="faith-heading text-brand">{prayer.title}</h2>
              </DrawerTitle>
              {prayer.source && (
                <span className="mt-2 inline-block rounded-full bg-faith-gold/10 px-3 py-1 text-[11px] text-faith-gold">
                  {prayer.source}
                </span>
              )}
            </DrawerHeader>
            <p className="faith-prayer">{prayer.body}</p>
          </div>
        )}
      </DrawerContent>
    </Drawer>
  );
}
