"use client";

import { Drawer, DrawerContent, DrawerHeader } from "@/components/ui/drawer";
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
          <div className="overflow-y-auto">
            <DrawerHeader className="px-6 pb-4 pt-2">
              <h2 className="faith-heading text-brand">{prayer.title}</h2>
              {prayer.source && (
                <span className="mt-2 inline-block rounded-full bg-faith-gold/10 px-sm py-xs text-[11px] text-faith-gold">
                  {prayer.source}
                </span>
              )}
            </DrawerHeader>
            <p className="faith-prayer px-6 pb-10">{prayer.body}</p>
          </div>
        )}
        <div className="h-[env(safe-area-inset-bottom)]" />
      </DrawerContent>
    </Drawer>
  );
}
