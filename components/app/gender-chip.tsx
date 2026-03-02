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
        "rounded-full px-xl py-sm text-sm font-medium transition-all duration-200 border-2",
        selected ? "text-white" : "bg-white text-brand border-gray-light"
      )}
      style={selected ? { backgroundColor: color, borderColor: color } : undefined}
    >
      {label}
    </button>
  );
}
