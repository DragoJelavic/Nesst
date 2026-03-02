"use client";

import { useState, useEffect } from "react";
import {
  Drawer,
  DrawerContent,
  DrawerHeader,
  DrawerTitle,
} from "@/components/ui/drawer";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { GenderChip } from "@/components/app/gender-chip";
import { S } from "@/lib/strings";

interface EditProfileDrawerProps {
  open: boolean;
  onClose: () => void;
  currentName: string | null;
  currentGender: "M" | "F" | null;
  onSave: (name: string, gender: "M" | "F") => Promise<void>;
}

export function EditProfileDrawer({
  open,
  onClose,
  currentName,
  currentGender,
  onSave,
}: EditProfileDrawerProps) {
  const [name, setName] = useState(currentName ?? "");
  const [gender, setGender] = useState<"M" | "F" | null>(currentGender);
  const [saving, setSaving] = useState(false);

  useEffect(() => {
    setName(currentName ?? "");
    setGender(currentGender);
  }, [currentName, currentGender, open]);

  const canSave = name.trim().length > 0 && gender !== null;

  async function handleSave() {
    if (!canSave) return;
    setSaving(true);
    try {
      await onSave(name.trim(), gender as "M" | "F");
      onClose();
    } finally {
      setSaving(false);
    }
  }

  return (
    <Drawer open={open} onOpenChange={(v) => { if (!v) onClose(); }}>
      <DrawerContent className="px-base pb-[calc(24px+env(safe-area-inset-bottom))]">
        <DrawerHeader className="px-0 pb-2 text-center">
          <DrawerTitle className="text-base font-semibold text-brand">
            {S.editProfile}
          </DrawerTitle>
        </DrawerHeader>

        <div className="flex flex-col gap-4 mt-2">
          <div className="flex flex-col gap-1.5">
            <label className="text-sm font-medium text-brand">{S.name}</label>
            <Input
              value={name}
              onChange={(e) => setName(e.target.value)}
              placeholder={S.name}
              className="h-11 rounded-2xl border-gray-divider text-brand placeholder:text-gray"
            />
          </div>

          <div className="flex flex-col gap-2">
            <label className="text-sm font-medium text-brand">{S.selectGender}</label>
            <div className="flex gap-3">
              <GenderChip label={S.male}   selected={gender === "M"} color="#5B8DEF" onSelect={() => setGender("M")} />
              <GenderChip label={S.female} selected={gender === "F"} color="#E991B6" onSelect={() => setGender("F")} />
            </div>
          </div>

          <Button
            onClick={handleSave}
            disabled={!canSave || saving}
            className="h-12 w-full rounded-full bg-accent text-white font-semibold hover:bg-accent/90 disabled:opacity-50 press-scale mt-2"
          >
            {saving ? "..." : S.save}
          </Button>
        </div>
      </DrawerContent>
    </Drawer>
  );
}
