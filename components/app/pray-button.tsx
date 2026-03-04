import { S } from "@/lib/strings";
import { haptic } from "@/lib/utils/haptics";

interface PrayButtonProps {
  hasPrayed: boolean;
  onPray: () => void;
  loading?: boolean;
}

export function PrayButton({ hasPrayed, onPray, loading }: PrayButtonProps) {
  if (hasPrayed) {
    return (
      <button
        disabled
        className="flex h-12 w-full cursor-not-allowed items-center justify-center rounded-full bg-success text-base font-semibold text-white opacity-90 transition-all duration-200"
      >
        {S.prayedToday}
      </button>
    );
  }

  return (
    <button
      onClick={() => { haptic("heavy"); onPray(); }}
      disabled={loading}
      className="flex h-12 w-full cursor-pointer items-center justify-center rounded-full bg-gradient-to-r from-faith-gold to-[#D4A843] text-base font-semibold text-white press-scale transition-all duration-200 disabled:opacity-60"
    >
      {S.prayButton}
    </button>
  );
}
