"use client";

import { useState, useEffect } from "react";
import { useRouter } from "next/navigation";
import {
  Pencil,
  DollarSign,
  ShoppingCart,
  UtensilsCrossed,
} from "lucide-react";
import { toast } from "sonner";
import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogHeader,
  DialogTitle,
  DialogDescription,
  DialogFooter,
} from "@/components/ui/dialog";
import {
  Drawer,
  DrawerContent,
  DrawerHeader,
  DrawerTitle,
} from "@/components/ui/drawer";
import { Input } from "@/components/ui/input";
import { S } from "@/lib/strings";
import { useAuth } from "@/lib/hooks/use-auth";
import { useCouple } from "@/lib/hooks/use-couple";
import { cn } from "@/lib/utils";

// ---------------------------------------------------------------------------
// GenderChip — inline until components/app/gender-chip.tsx is added by auth
// ---------------------------------------------------------------------------
interface GenderChipProps {
  label: string;
  color: string;
  selected: boolean;
  onSelect: () => void;
}

function GenderChip({ label, color, selected, onSelect }: GenderChipProps) {
  return (
    <button
      type="button"
      onClick={onSelect}
      className={cn(
        "flex items-center gap-2 px-4 py-2 rounded-full border-2 text-sm font-medium transition-all",
        selected ? "text-white" : "text-[#8E8E93]"
      )}
      style={
        selected
          ? { backgroundColor: color, borderColor: color }
          : { borderColor: "#E5E5EA", backgroundColor: "#FFFFFF" }
      }
    >
      <span
        className="w-3 h-3 rounded-full"
        style={{
          backgroundColor: selected ? "rgba(255,255,255,0.7)" : color,
        }}
      />
      {label}
    </button>
  );
}

// ---------------------------------------------------------------------------
// EditProfileDrawer
// ---------------------------------------------------------------------------
interface EditProfileDrawerProps {
  open: boolean;
  onClose: () => void;
  currentName: string | null;
  currentGender: "M" | "F" | null;
  onSave: (name: string, gender: "M" | "F") => Promise<void>;
}

function EditProfileDrawer({
  open,
  onClose,
  currentName,
  currentGender,
  onSave,
}: EditProfileDrawerProps) {
  const [name, setName] = useState(currentName ?? "");
  const [gender, setGender] = useState<"M" | "F" | null>(currentGender);
  const [saving, setSaving] = useState(false);

  // Sync when props change (drawer reopened)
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
      toast.success(S.profileSaved);
      onClose();
    } finally {
      setSaving(false);
    }
  }

  return (
    <Drawer open={open} onOpenChange={(v) => { if (!v) onClose(); }}>
      <DrawerContent className="px-4 pb-8">
        <DrawerHeader className="text-center pb-2">
          <DrawerTitle className="text-base font-semibold text-[#1A1A2E]">
            {S.editProfile}
          </DrawerTitle>
        </DrawerHeader>

        <div className="flex flex-col gap-4 mt-2">
          {/* Name input */}
          <div className="flex flex-col gap-1.5">
            <label className="text-sm font-medium text-[#1A1A2E]">
              {S.name}
            </label>
            <Input
              value={name}
              onChange={(e) => setName(e.target.value)}
              placeholder={S.name}
              className="h-11 text-[#1A1A2E] placeholder:text-[#8E8E93]"
            />
          </div>

          {/* Gender row */}
          <div className="flex flex-col gap-2">
            <label className="text-sm font-medium text-[#1A1A2E]">
              {S.selectGender}
            </label>
            <div className="flex gap-3">
              <GenderChip
                label={S.male}
                color="#5B8DEF"
                selected={gender === "M"}
                onSelect={() => setGender("M")}
              />
              <GenderChip
                label={S.female}
                color="#E991B6"
                selected={gender === "F"}
                onSelect={() => setGender("F")}
              />
            </div>
          </div>

          {/* Save button */}
          <Button
            onClick={handleSave}
            disabled={!canSave || saving}
            className="h-12 w-full rounded-xl bg-[#4A90D9] text-white font-semibold hover:bg-[#3a7bc8] disabled:opacity-50 mt-2"
          >
            {saving ? "..." : S.save}
          </Button>
        </div>
      </DrawerContent>
    </Drawer>
  );
}

// ---------------------------------------------------------------------------
// MorePage
// ---------------------------------------------------------------------------
export default function MorePage() {
  const router = useRouter();
  const { user, profile, signOut } = useAuth();
  const { updateProfile } = useCouple(user?.id ?? undefined);

  const [editOpen, setEditOpen] = useState(false);
  const [logoutOpen, setLogoutOpen] = useState(false);
  const [loggingOut, setLoggingOut] = useState(false);

  // Avatar background color based on gender
  const avatarBg =
    profile?.gender === "M"
      ? "#5B8DEF"
      : profile?.gender === "F"
      ? "#E991B6"
      : "#E5E5EA";

  const initial = profile?.name
    ? profile.name.charAt(0).toUpperCase()
    : profile?.email
    ? profile.email.charAt(0).toUpperCase()
    : "?";

  async function handleLogout() {
    setLoggingOut(true);
    try {
      await signOut();
      router.push("/login");
    } finally {
      setLoggingOut(false);
      setLogoutOpen(false);
    }
  }

  const comingSoonItems = [
    {
      icon: DollarSign,
      label: S.budgetExpenses,
    },
    {
      icon: ShoppingCart,
      label: S.groceryList,
    },
    {
      icon: UtensilsCrossed,
      label: S.mealPlanning,
    },
  ];

  return (
    <div className="flex flex-col min-h-dvh bg-[#F8F9FA]">
      {/* Page title */}
      <div className="px-4 pt-8 pb-4">
        <h1 className="text-xl font-bold text-[#1A1A2E]">{S.more}</h1>
      </div>

      {/* Profile card */}
      <div className="mx-4 mb-4 bg-white rounded-2xl p-4 flex items-center gap-3 shadow-sm">
        {/* Avatar */}
        <div
          className="w-12 h-12 rounded-full flex items-center justify-center shrink-0"
          style={{ backgroundColor: avatarBg }}
        >
          <span className="text-white font-bold text-lg leading-none">
            {initial}
          </span>
        </div>

        {/* Name + email */}
        <div className="flex flex-col flex-1 min-w-0">
          <span className="text-base font-medium text-[#1A1A2E] truncate">
            {profile?.name ?? "—"}
          </span>
          <span className="text-sm text-[#8E8E93] truncate">
            {profile?.email ?? user?.email ?? ""}
          </span>
        </div>

        {/* Edit button */}
        <button
          type="button"
          onClick={() => setEditOpen(true)}
          className="p-2 rounded-full hover:bg-[#F2F2F7] transition-colors text-[#8E8E93]"
          aria-label={S.editProfile}
        >
          <Pencil size={18} />
        </button>
      </div>

      {/* Coming soon items */}
      <div className="mx-4 mb-4 bg-white rounded-2xl shadow-sm overflow-hidden">
        {comingSoonItems.map(({ icon: Icon, label }, idx) => (
          <div
            key={label}
            className={cn(
              "flex items-center justify-between p-4",
              idx < comingSoonItems.length - 1 && "border-b border-[#F2F2F7]"
            )}
          >
            <div className="flex items-center gap-3">
              <Icon size={20} className="text-[#8E8E93]" />
              <span className="text-[#1A1A2E] text-sm font-medium">
                {label}
              </span>
            </div>
            <span className="bg-[#F2F2F7] text-[#8E8E93] text-[11px] px-2.5 py-1 rounded-full font-medium">
              {S.comingSoon}
            </span>
          </div>
        ))}
      </div>

      {/* Logout button */}
      <div className="mx-4 mt-auto mb-6">
        <button
          type="button"
          onClick={() => setLogoutOpen(true)}
          className="w-full h-12 rounded-xl border border-[#FF6B6B] text-[#FF6B6B] font-semibold text-sm hover:bg-[#FF6B6B]/5 transition-colors"
        >
          {S.logOut}
        </button>
      </div>

      {/* Edit profile drawer */}
      <EditProfileDrawer
        open={editOpen}
        onClose={() => setEditOpen(false)}
        currentName={profile?.name ?? null}
        currentGender={profile?.gender ?? null}
        onSave={updateProfile}
      />

      {/* Logout confirmation dialog */}
      <Dialog open={logoutOpen} onOpenChange={setLogoutOpen}>
        <DialogContent showCloseButton={false} className="max-w-xs rounded-2xl">
          <DialogHeader>
            <DialogTitle className="text-center text-[#1A1A2E]">
              {S.logOut}
            </DialogTitle>
            <DialogDescription className="text-center text-[#8E8E93]">
              {S.logOutConfirm}
            </DialogDescription>
          </DialogHeader>
          <DialogFooter className="flex-row gap-2 sm:flex-row sm:justify-center mt-2">
            <Button
              variant="outline"
              onClick={() => setLogoutOpen(false)}
              className="flex-1 h-11 rounded-xl font-semibold"
            >
              {S.cancel}
            </Button>
            <Button
              onClick={handleLogout}
              disabled={loggingOut}
              className="flex-1 h-11 rounded-xl bg-[#FF6B6B] text-white font-semibold hover:bg-[#e85f5f] border-0"
            >
              {loggingOut ? "..." : S.confirm}
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </div>
  );
}
