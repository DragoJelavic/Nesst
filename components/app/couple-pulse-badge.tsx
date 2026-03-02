import { Heart } from "lucide-react";

interface CouplePulseBadgeProps {
  score: number;
}

export function CouplePulseBadge({ score }: CouplePulseBadgeProps) {
  return (
    <div className="flex h-12 w-12 flex-col items-center justify-center rounded-full bg-gradient-to-br from-pulse to-[#FF8E8E] shadow-md">
      <Heart size={12} className="fill-white text-white" />
      <span className="text-xs font-bold leading-tight text-white">{score}</span>
    </div>
  );
}
