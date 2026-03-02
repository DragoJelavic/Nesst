interface CouplePulseBadgeProps {
  score: number;
}

export function CouplePulseBadge({ score }: CouplePulseBadgeProps) {
  return (
    <div className="flex h-12 w-12 flex-col items-center justify-center rounded-full bg-gradient-to-r from-pulse to-[#FF8E8E] shadow-md">
      <span className="text-[10px] leading-none">❤</span>
      <span className="text-xs font-bold leading-tight text-white">{score}</span>
    </div>
  );
}
