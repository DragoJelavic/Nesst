"use client";

import Link from "next/link";
import {
  Sun, Heart, Users, Home, Church,
  BookOpen, Calendar, Flame, HandHeart, Briefcase, CircleDot,
} from "lucide-react";
import type { LucideProps } from "lucide-react";

const ICON_MAP: Record<string, React.ComponentType<LucideProps>> = {
  Sun, Heart, Users, Home, Church,
  BookOpen, Calendar, Flame, HandHeart, Briefcase, CircleDot,
  Cross: Flame,
};

interface CategoryCardProps {
  categoryKey: string;
  label: string;
  iconName: string;
}

export function CategoryCard({ categoryKey, label, iconName }: CategoryCardProps) {
  const Icon = ICON_MAP[iconName] ?? Flame;
  const href = categoryKey === "krunica" ? "/faith/krunica" : `/faith/prayers/${categoryKey}`;

  return (
    <Link
      href={href}
      className="flex flex-col rounded-2xl border border-gray-divider bg-card p-4 shadow-sm hover:border-faith-gold/40 hover:shadow-md transition-all duration-200 cursor-pointer press-scale"
    >
      <Icon size={20} className="text-faith-gold" />
      <span className="mt-3 text-sm font-medium text-brand">{label}</span>
    </Link>
  );
}
