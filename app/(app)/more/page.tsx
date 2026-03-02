"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { Pencil, DollarSign, ShoppingCart, UtensilsCrossed } from "lucide-react";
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
import { S } from "@/lib/strings";
import { useAuth } from "@/lib/hooks/use-auth";
import { useCouple } from "@/lib/hooks/use-couple";
import { EditProfileDrawer } from "@/components/app/edit-profile-drawer";
import { cn } from "@/lib/utils";

export default function MorePage() {
  const router = useRouter();
  const { user, profile, signOut } = useAuth();
  const { updateProfile } = useCouple(user?.id ?? undefined);

  const [editOpen, setEditOpen] = useState(false);
  const [logoutOpen, setLogoutOpen] = useState(false);
  const [loggingOut, setLoggingOut] = useState(false);

  const avatarBg =
    profile?.gender === "M" ? "bg-his" :
    profile?.gender === "F" ? "bg-hers" :
    "bg-gray-light";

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
    { icon: DollarSign,      label: S.budgetExpenses },
    { icon: ShoppingCart,    label: S.groceryList },
    { icon: UtensilsCrossed, label: S.mealPlanning },
  ];

  return (
    <div className="flex min-h-dvh flex-col bg-bg pt-[max(env(safe-area-inset-top),20px)] pb-[calc(64px+env(safe-area-inset-bottom))]">
      <div className="px-base pt-4 pb-4">
        <h1 className="text-xl font-bold text-brand">{S.more}</h1>
      </div>

      {/* Profile card */}
      <div className="mx-base mb-4 flex items-center gap-3 rounded-2xl border border-gray-divider bg-card p-4 shadow-sm">
        <div className={cn("flex h-12 w-12 shrink-0 items-center justify-center rounded-full", avatarBg)}>
          <span className="text-lg font-bold leading-none text-white">{initial}</span>
        </div>
        <div className="flex min-w-0 flex-1 flex-col">
          <span className="truncate text-base font-medium text-brand">{profile?.name ?? "—"}</span>
          <span className="truncate text-sm text-gray">{profile?.email ?? user?.email ?? ""}</span>
        </div>
        <button
          type="button"
          onClick={() => setEditOpen(true)}
          className="flex h-9 w-9 items-center justify-center rounded-full transition-colors hover:bg-gray-divider cursor-pointer press-scale"
          aria-label={S.editProfile}
        >
          <Pencil size={18} className="text-gray" />
        </button>
      </div>

      {/* Coming soon */}
      <div className="mx-base mb-4 overflow-hidden rounded-2xl border border-gray-divider bg-card shadow-sm">
        {comingSoonItems.map(({ icon: Icon, label }, idx) => (
          <div
            key={label}
            className={cn(
              "flex items-center justify-between p-4",
              idx < comingSoonItems.length - 1 && "border-b border-gray-divider"
            )}
          >
            <div className="flex items-center gap-3">
              <Icon size={20} className="text-gray" />
              <span className="text-sm font-medium text-brand">{label}</span>
            </div>
            <span className="rounded-full bg-gray-divider px-2.5 py-1 text-[11px] font-medium text-gray">
              {S.comingSoon}
            </span>
          </div>
        ))}
      </div>

      {/* Logout */}
      <div className="mx-base mt-auto">
        <button
          type="button"
          onClick={() => setLogoutOpen(true)}
          className="h-12 w-full rounded-full border border-pulse text-sm font-semibold text-pulse transition-all duration-200 hover:bg-pulse/5 cursor-pointer press-scale"
        >
          {S.logOut}
        </button>
      </div>

      <EditProfileDrawer
        open={editOpen}
        onClose={() => setEditOpen(false)}
        currentName={profile?.name ?? null}
        currentGender={profile?.gender ?? null}
        onSave={async (name, gender) => {
          await updateProfile(name, gender);
          toast.success(S.profileSaved);
        }}
      />

      <Dialog open={logoutOpen} onOpenChange={setLogoutOpen}>
        <DialogContent showCloseButton={false} className="max-w-xs rounded-2xl">
          <DialogHeader>
            <DialogTitle className="text-center text-brand">{S.logOut}</DialogTitle>
            <DialogDescription className="text-center text-gray">{S.logOutConfirm}</DialogDescription>
          </DialogHeader>
          <DialogFooter className="flex-row gap-2 sm:flex-row sm:justify-center mt-2">
            <Button
              variant="outline"
              onClick={() => setLogoutOpen(false)}
              className="h-11 flex-1 rounded-full font-semibold"
            >
              {S.cancel}
            </Button>
            <Button
              onClick={handleLogout}
              disabled={loggingOut}
              className="h-11 flex-1 rounded-full border-0 bg-pulse font-semibold text-white hover:bg-pulse/90"
            >
              {loggingOut ? "..." : S.confirm}
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </div>
  );
}
