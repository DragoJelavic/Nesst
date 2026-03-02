"use client";

import { cn } from "@/lib/utils";

interface GenderChipProps {
  label: string;
  selected: boolean;
  color: string;
  onSelect: () => void;
}

export function GenderChip({ label, selected, color, onSelect }: GenderChipProps) {
  return (
    <button
      type="button"
      onClick={onSelect}
      className={cn(
        "flex h-11 items-center justify-center rounded-full border-2 px-6 text-sm font-medium transition-all duration-200 press-scale cursor-pointer",
        selected ? "text-white" : "bg-white text-brand border-gray-divider hover:border-gray-light"
      )}
      style={selected ? { backgroundColor: color, borderColor: color } : undefined}
    >
      {label}
    </button>
  );
}
