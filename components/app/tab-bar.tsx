"use client";

import { usePathname } from "next/navigation";
import Link from "next/link";
import { Home, CheckCircle, Church, MoreHorizontal } from "lucide-react";
import { S } from "@/lib/strings";
import { cn } from "@/lib/utils";

const tabs = [
  { href: "/home",  icon: Home,           label: S.home,  faithGold: false },
  { href: "/tasks", icon: CheckCircle,    label: S.tasks, faithGold: false },
  { href: "/faith", icon: Church,         label: S.faith, faithGold: true  },
  { href: "/more",  icon: MoreHorizontal, label: S.more,  faithGold: false },
];

export function TabBar() {
  const pathname = usePathname();

  return (
    <nav className="fixed bottom-0 left-0 right-0 z-50 border-t border-gray-divider bg-card/95 backdrop-blur-md pb-[env(safe-area-inset-bottom)]">
      <div className="mx-auto flex max-w-lg items-center justify-around">
        {tabs.map(({ href, icon: Icon, label, faithGold }) => {
          const isActive = pathname.startsWith(href);
          const activeColor = faithGold && isActive
            ? "text-faith-gold"
            : isActive
            ? "text-brand"
            : "text-gray";

          return (
            <Link
              key={href}
              href={href}
              className={cn(
                "flex min-h-[44px] w-16 flex-col items-center justify-center gap-0.5 py-2 transition-colors",
                activeColor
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
    </nav>
  );
}
