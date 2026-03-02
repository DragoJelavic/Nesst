"use client";

import { useState, useEffect } from "react";
import { Drawer, DrawerContent, DrawerHeader, DrawerTitle, DrawerFooter } from "@/components/ui/drawer";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { GenderChip } from "@/components/app/gender-chip";
import { S } from "@/lib/strings";
import { toast } from "sonner";

interface EditProfileDrawerProps {
  open: boolean;
  onClose: () => void;
  currentName: string | null;
  currentGender: "M" | "F" | null;
  onSave: (name: string, gender: "M" | "F") => Promise<void>;
}

export function EditProfileDrawer({ open, onClose, currentName, currentGender, onSave }: EditProfileDrawerProps) {
  const [name, setName]     = useState(currentName ?? "");
  const [gender, setGender] = useState<"M" | "F" | null>(currentGender);
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    if (open) {
      setName(currentName ?? "");
      setGender(currentGender);
    }
  }, [open, currentName, currentGender]);

  async function handleSave() {
    if (!name.trim() || !gender) return;
    setLoading(true);
    await onSave(name.trim(), gender);
    toast.success(S.profileSaved);
    setLoading(false);
    onClose();
  }

  return (
    <Drawer open={open} onOpenChange={(v) => { if (!v) onClose(); }}>
      <DrawerContent>
        <DrawerHeader>
          <DrawerTitle className="text-center text-base font-semibold text-brand">
            {S.editProfile}
          </DrawerTitle>
        </DrawerHeader>

        <div className="space-y-xl px-base pb-2">
          <Input
            placeholder={S.name}
            value={name}
            onChange={(e) => setName(e.target.value)}
            autoComplete="name"
          />
          <div className="space-y-sm">
            <p className="text-sm font-medium text-gray">{S.selectGender}</p>
            <div className="flex gap-md">
              <GenderChip label={S.male}   selected={gender === "M"} color="#5B8DEF" onSelect={() => setGender("M")} />
              <GenderChip label={S.female} selected={gender === "F"} color="#E991B6" onSelect={() => setGender("F")} />
            </div>
          </div>
        </div>

        <DrawerFooter className="pb-[calc(8px+env(safe-area-inset-bottom))]">
          <Button
            onClick={handleSave}
            disabled={loading || !name.trim() || !gender}
            className="h-11 w-full rounded-button bg-accent text-white hover:bg-accent/90 disabled:opacity-40"
          >
            {S.save}
          </Button>
        </DrawerFooter>
      </DrawerContent>
    </Drawer>
  );
}
