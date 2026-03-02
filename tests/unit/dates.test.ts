import { describe, it, expect } from "vitest";
import {
  formatCroatianDate,
  formatCroatianShortDate,
  formatFeastDate,
  isToday,
  getWeekNumber,
  todayDateString,
} from "@/lib/utils/dates";

// ─── todayDateString ─────────────────────────────────────────────────────────

describe("todayDateString", () => {
  it("returns a string in yyyy-MM-dd format", () => {
    const result = todayDateString();
    expect(result).toMatch(/^\d{4}-\d{2}-\d{2}$/);
  });

  it("matches today's date components", () => {
    const now = new Date();
    const year = now.getFullYear();
    const month = String(now.getMonth() + 1).padStart(2, "0");
    const day = String(now.getDate()).padStart(2, "0");
    expect(todayDateString()).toBe(`${year}-${month}-${day}`);
  });
});

// ─── isToday ─────────────────────────────────────────────────────────────────

describe("isToday", () => {
  it("returns true for the current date", () => {
    expect(isToday(new Date())).toBe(true);
  });

  it("returns false for yesterday", () => {
    const yesterday = new Date();
    yesterday.setDate(yesterday.getDate() - 1);
    expect(isToday(yesterday)).toBe(false);
  });

  it("returns false for tomorrow", () => {
    const tomorrow = new Date();
    tomorrow.setDate(tomorrow.getDate() + 1);
    expect(isToday(tomorrow)).toBe(false);
  });

  it("returns false for a date in a different year", () => {
    expect(isToday(new Date("2020-01-01"))).toBe(false);
  });
});

// ─── formatCroatianDate ──────────────────────────────────────────────────────

describe("formatCroatianDate", () => {
  it("returns a non-empty string", () => {
    expect(formatCroatianDate(new Date())).toBeTruthy();
  });

  it("formats a known Monday in Croatian", () => {
    // 2024-01-01 is a Monday ("ponedjeljak")
    const result = formatCroatianDate(new Date("2024-01-01"));
    expect(result.toLowerCase()).toContain("ponedjeljak");
  });

  it("includes the day number and month name", () => {
    // 2024-03-15 → "petak, 15. ožujka"
    const result = formatCroatianDate(new Date("2024-03-15"));
    expect(result).toContain("15");
    expect(result.toLowerCase()).toContain("ožujka");
  });
});

// ─── formatCroatianShortDate ─────────────────────────────────────────────────

describe("formatCroatianShortDate", () => {
  it("returns a non-empty string", () => {
    expect(formatCroatianShortDate(new Date())).toBeTruthy();
  });

  it("formats 2024-06-01 as '1. srp' or similar abbreviated Croatian month", () => {
    const result = formatCroatianShortDate(new Date("2024-07-01"));
    expect(result).toContain("1");
    // Croatian abbreviated July: "srp"
    expect(result.toLowerCase()).toContain("srp");
  });
});

// ─── formatFeastDate ─────────────────────────────────────────────────────────

describe("formatFeastDate", () => {
  it("returns a non-empty string", () => {
    expect(formatFeastDate(6, 13)).toBeTruthy();
  });

  it("formats June 13 with Croatian month name 'lipnja'", () => {
    // June feast (e.g., Saint Anthony) → "13. lipnja"
    const result = formatFeastDate(6, 13);
    expect(result).toContain("13");
    expect(result.toLowerCase()).toContain("lipnja");
  });

  it("formats December 25 with Croatian month name 'prosinca'", () => {
    const result = formatFeastDate(12, 25);
    expect(result).toContain("25");
    expect(result.toLowerCase()).toContain("prosinca");
  });
});

// ─── getWeekNumber ───────────────────────────────────────────────────────────

describe("getWeekNumber", () => {
  it("returns a positive integer", () => {
    const week = getWeekNumber();
    expect(week).toBeGreaterThan(0);
    expect(Number.isInteger(week)).toBe(true);
  });

  it("returns a value between 1 and 53", () => {
    const week = getWeekNumber();
    expect(week).toBeGreaterThanOrEqual(1);
    expect(week).toBeLessThanOrEqual(53);
  });
});
