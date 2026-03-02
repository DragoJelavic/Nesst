"use client";

import { usePathname } from "next/navigation";
import Link from "next/link";
import { Home, CheckCircle, Church, MoreHorizontal } from "lucide-react";
import { S } from "@/lib/strings";
import { cn } from "@/lib/utils";

const tabs = [
  { href: "/home", icon: Home, label: S.home },
  { href: "/tasks", icon: CheckCircle, label: S.tasks },
  { href: "/faith", icon: Church, label: S.faith, useFaithGold: true },
  { href: "/more", icon: MoreHorizontal, label: S.more },
];

export function TabBar() {
  const pathname = usePathname();

  return (
    <nav className="fixed bottom-0 left-0 right-0 z-50 border-t border-gray-divider bg-white/95 backdrop-blur-sm">
      <div className="mx-auto flex h-14 max-w-lg items-center justify-around">
        {tabs.map(({ href, icon: Icon, label, useFaithGold }) => {
          const isActive = pathname.startsWith(href);
          const activeColor = useFaithGold && isActive ? "text-faith-gold" : "text-accent";

          return (
            <Link
              key={href}
              href={href}
              className={cn(
                "flex w-16 flex-col items-center gap-0.5",
                isActive ? activeColor : "text-gray/40"
              )}
            >
              <Icon size={24} />
              <span className={cn("text-[10px]", isActive && "font-semibold")}>
                {label}
              </span>
            </Link>
          );
        })}
      </div>
      <div className="h-[env(safe-area-inset-bottom)]" />
    </nav>
  );
}
