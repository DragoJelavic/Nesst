import { S } from "@/lib/strings";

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
        className="flex h-[52px] w-full cursor-not-allowed items-center justify-center rounded-button bg-success text-base font-semibold text-white opacity-90"
      >
        {S.prayedToday}
      </button>
    );
  }

  return (
    <button
      onClick={onPray}
      disabled={loading}
      className="flex h-[52px] w-full items-center justify-center rounded-button bg-gradient-to-r from-faith-gold to-[#D4A843] text-base font-semibold text-white disabled:opacity-60"
    >
      {S.prayButton}
    </button>
  );
}
