type HapticStyle = "light" | "medium" | "heavy";

const DURATIONS: Record<HapticStyle, number | number[]> = {
  light: 10,
  medium: 20,
  heavy: [30, 10, 30],
};

export function haptic(style: HapticStyle = "medium"): void {
  if (typeof navigator === "undefined" || !navigator.vibrate) return;
  try {
    navigator.vibrate(DURATIONS[style]);
  } catch {
    // Silent no-op — iOS Safari doesn't support vibrate
  }
}
