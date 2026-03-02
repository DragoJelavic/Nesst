"use client";

import Link from "next/link";
import {
  Sun,
  Heart,
  Users,
  Home,
  Church,
  BookOpen,
  Calendar,
  Flame,
  HandHeart,
  Briefcase,
} from "lucide-react";
import type { LucideProps } from "lucide-react";

const ICON_MAP: Record<string, React.ComponentType<LucideProps>> = {
  Sun,
  Heart,
  Users,
  Home,
  Church,
  BookOpen,
  Calendar,
  Flame,
  HandHeart,
  Briefcase,
  Cross: Flame,
};

interface CategoryCardProps {
  categoryKey: string;
  label: string;
  iconName: string;
}

export function CategoryCard({ categoryKey, label, iconName }: CategoryCardProps) {
  const Icon = ICON_MAP[iconName] ?? Flame;

  return (
    <Link
      href={`/faith/prayers/${categoryKey}`}
      className="flex aspect-[2.2/1] flex-col justify-between rounded-card border border-gray-divider bg-card p-base shadow-sm transition-shadow hover:shadow-md active:shadow-sm"
    >
      <Icon size={22} className="text-faith-gold" />
      <span className="faith-label block">{label}</span>
    </Link>
  );
}
