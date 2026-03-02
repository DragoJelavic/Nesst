import { format } from "date-fns";
import { hr } from "date-fns/locale/hr";

export function formatCroatianDate(date: Date): string {
  return format(date, "EEEE, d. MMMM", { locale: hr });
}

export function formatCroatianShortDate(date: Date): string {
  return format(date, "d. MMM", { locale: hr });
}

export function formatFeastDate(month: number, day: number): string {
  const date = new Date(2024, month - 1, day);
  return format(date, "d. MMMM", { locale: hr });
}

export function isToday(date: Date): boolean {
  const now = new Date();
  return (
    date.getFullYear() === now.getFullYear() &&
    date.getMonth() === now.getMonth() &&
    date.getDate() === now.getDate()
  );
}

export function getWeekNumber(): number {
  const now = new Date();
  const jan1 = new Date(now.getFullYear(), 0, 1);
  return Math.floor((now.getTime() - jan1.getTime()) / (7 * 24 * 60 * 60 * 1000)) + 1;
}

export function todayDateString(): string {
  return format(new Date(), "yyyy-MM-dd");
}
