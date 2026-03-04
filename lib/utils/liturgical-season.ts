import { S } from "@/lib/strings";

type SeasonKey = "advent" | "christmas" | "lent" | "easter" | "ordinaryTime";

/**
 * Computus algorithm — Anonymous Gregorian algorithm for Easter Sunday.
 * Returns the Date of Easter for a given year.
 */
function computeEaster(year: number): Date {
  const a = year % 19;
  const b = Math.floor(year / 100);
  const c = year % 100;
  const d = Math.floor(b / 4);
  const e = b % 4;
  const f = Math.floor((b + 8) / 25);
  const g = Math.floor((b - f + 1) / 3);
  const h = (19 * a + b - d - g + 15) % 30;
  const i = Math.floor(c / 4);
  const k = c % 4;
  const l = (32 + 2 * e + 2 * i - h - k) % 7;
  const m = Math.floor((a + 11 * h + 22 * l) / 451);
  const month = Math.floor((h + l - 7 * m + 114) / 31);
  const day = ((h + l - 7 * m + 114) % 31) + 1;
  return new Date(year, month - 1, day);
}

function addDaysToDate(date: Date, days: number): Date {
  const result = new Date(date);
  result.setDate(result.getDate() + days);
  return result;
}

function dateOnly(d: Date): number {
  return new Date(d.getFullYear(), d.getMonth(), d.getDate()).getTime();
}

export function getLiturgicalSeason(date: Date = new Date()): SeasonKey {
  const year = date.getFullYear();
  const d = dateOnly(date);

  const easter = computeEaster(year);
  const ashWednesday = addDaysToDate(easter, -46);
  const pentecost = addDaysToDate(easter, 49);

  // Advent: 4th Sunday before Dec 25
  // Find the Sunday on or before Dec 24
  const dec24 = new Date(year, 11, 24);
  const dayOfWeek = dec24.getDay(); // 0=Sun
  const fourthSundayBefore = addDaysToDate(dec24, -dayOfWeek - 21);
  const adventStart = dateOnly(fourthSundayBefore);

  // Christmas: Dec 25 through Baptism of the Lord (Sunday after Jan 6)
  const christmas = dateOnly(new Date(year, 11, 25));
  const jan6 = new Date(year, 0, 6);
  const jan6Day = jan6.getDay();
  const baptismOfLord = jan6Day === 0
    ? addDaysToDate(jan6, 7)
    : addDaysToDate(jan6, 7 - jan6Day);
  const christmasEndCurrentYear = dateOnly(baptismOfLord);

  // Also check if we're in the Christmas season from the previous year
  const jan6Prev = new Date(year, 0, 6);
  const jan6DayPrev = jan6Prev.getDay();
  const baptismPrev = jan6DayPrev === 0
    ? addDaysToDate(jan6Prev, 7)
    : addDaysToDate(jan6Prev, 7 - jan6DayPrev);

  // Check Christmas season (Dec 25 of previous year to Baptism of Lord)
  if (d >= dateOnly(new Date(year - 1, 11, 25)) && d <= dateOnly(baptismPrev)) {
    return "christmas";
  }

  // Lent: Ash Wednesday to Holy Saturday (day before Easter)
  if (d >= dateOnly(ashWednesday) && d < dateOnly(easter)) {
    return "lent";
  }

  // Easter: Easter Sunday to Pentecost
  if (d >= dateOnly(easter) && d <= dateOnly(pentecost)) {
    return "easter";
  }

  // Advent
  if (d >= adventStart && d < christmas) {
    return "advent";
  }

  // Christmas (Dec 25+)
  if (d >= christmas) {
    return "christmas";
  }

  return "ordinaryTime";
}

const SEASON_LABELS: Record<SeasonKey, string> = {
  advent: S.advent,
  christmas: S.christmas,
  lent: S.lent,
  easter: S.easter,
  ordinaryTime: S.ordinaryTime,
};

export function getLiturgicalSeasonLabel(date?: Date): string {
  return SEASON_LABELS[getLiturgicalSeason(date)];
}
