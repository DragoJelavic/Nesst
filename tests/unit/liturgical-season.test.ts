import { describe, it, expect } from "vitest";
import { getLiturgicalSeason, getLiturgicalSeasonLabel } from "@/lib/utils/liturgical-season";

describe("getLiturgicalSeason", () => {
  it("returns 'christmas' for Dec 25", () => {
    expect(getLiturgicalSeason(new Date(2026, 11, 25))).toBe("christmas");
  });

  it("returns 'christmas' for Jan 2 (still Christmas season)", () => {
    expect(getLiturgicalSeason(new Date(2026, 0, 2))).toBe("christmas");
  });

  it("returns 'lent' during Lent (Ash Wed to Holy Saturday)", () => {
    // 2026 Easter is April 5. Ash Wednesday = Easter - 46 = Feb 18
    expect(getLiturgicalSeason(new Date(2026, 1, 20))).toBe("lent");
    expect(getLiturgicalSeason(new Date(2026, 2, 15))).toBe("lent");
  });

  it("returns 'easter' on Easter Sunday", () => {
    // 2026 Easter = April 5
    expect(getLiturgicalSeason(new Date(2026, 3, 5))).toBe("easter");
  });

  it("returns 'easter' between Easter and Pentecost", () => {
    // Pentecost 2026 = May 24 (Easter + 49)
    expect(getLiturgicalSeason(new Date(2026, 4, 10))).toBe("easter");
  });

  it("returns 'advent' in early December before Christmas", () => {
    expect(getLiturgicalSeason(new Date(2026, 11, 10))).toBe("advent");
  });

  it("returns 'ordinaryTime' in mid-summer", () => {
    expect(getLiturgicalSeason(new Date(2026, 6, 15))).toBe("ordinaryTime");
  });

  it("returns 'ordinaryTime' between Baptism and Ash Wednesday", () => {
    expect(getLiturgicalSeason(new Date(2026, 1, 10))).toBe("ordinaryTime");
  });
});

describe("getLiturgicalSeasonLabel", () => {
  it("returns a Croatian string", () => {
    const label = getLiturgicalSeasonLabel(new Date(2026, 11, 25));
    expect(label).toBe("Božić");
  });

  it("returns Korizma during Lent", () => {
    expect(getLiturgicalSeasonLabel(new Date(2026, 2, 1))).toBe("Korizma");
  });

  it("returns 'Vrijeme kroz godinu' for ordinary time", () => {
    expect(getLiturgicalSeasonLabel(new Date(2026, 6, 15))).toBe("Vrijeme kroz godinu");
  });
});
