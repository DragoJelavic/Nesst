import { test, expect } from "@playwright/test";

/**
 * faith.spec.ts — Faith screen routing and structure tests (Nesst)
 *
 * The Faith tab (/faith) and prayer category pages (/faith/prayers/[category])
 * are protected routes. These tests verify that:
 *   - Unauthenticated access is correctly redirected to /login
 *   - Prayer category slugs follow the expected URL format
 */

// -------------------------------------------------------------------------
// Protected route redirects
// -------------------------------------------------------------------------

test.describe("Rute Vjere preusmjeravaju neautentificirane korisnike", () => {
  test("navigacija na /faith preusmjerava na /login", async ({ page }) => {
    await page.goto("/faith");
    await expect(page).toHaveURL(/\/login/);
  });

  test("navigacija na /faith/prayers/daily_life preusmjerava na /login", async ({
    page,
  }) => {
    await page.goto("/faith/prayers/daily_life");
    await expect(page).toHaveURL(/\/login/);
  });

  test("navigacija na /faith/prayers/marriage preusmjerava na /login", async ({
    page,
  }) => {
    await page.goto("/faith/prayers/marriage");
    await expect(page).toHaveURL(/\/login/);
  });

  test("navigacija na /faith/prayers/hard_times preusmjerava na /login", async ({
    page,
  }) => {
    await page.goto("/faith/prayers/hard_times");
    await expect(page).toHaveURL(/\/login/);
  });

  test("navigacija na /faith/prayers/family preusmjerava na /login", async ({
    page,
  }) => {
    await page.goto("/faith/prayers/family");
    await expect(page).toHaveURL(/\/login/);
  });

  test("navigacija na /faith/prayers/novenas preusmjerava na /login", async ({
    page,
  }) => {
    await page.goto("/faith/prayers/novenas");
    await expect(page).toHaveURL(/\/login/);
  });

  test("navigacija na /faith/prayers/healing preusmjerava na /login", async ({
    page,
  }) => {
    await page.goto("/faith/prayers/healing");
    await expect(page).toHaveURL(/\/login/);
  });

  test("navigacija na /faith/prayers/gratitude preusmjerava na /login", async ({
    page,
  }) => {
    await page.goto("/faith/prayers/gratitude");
    await expect(page).toHaveURL(/\/login/);
  });
});

// -------------------------------------------------------------------------
// After redirect — confirm /login renders correctly (faith context)
// -------------------------------------------------------------------------

test.describe("Stranica /login ispravno se prikazuje nakon preusmjeravanja s Vjere", () => {
  test("prikazuje Nesst brendiranje nakon preusmjeravanja s /faith", async ({
    page,
  }) => {
    await page.goto("/faith");
    await expect(page).toHaveURL(/\/login/);

    // The login page must render the Nesst brand correctly
    await expect(page.locator("h1")).toContainText("Nesst");
    await expect(page.getByText("Za parove u vjeri")).toBeVisible();
  });

  test("prikazuje gumb Prijavi se s Appleom nakon preusmjeravanja s molitve", async ({
    page,
  }) => {
    await page.goto("/faith/prayers/daily_life");
    await expect(page).toHaveURL(/\/login/);

    // Apple Sign In must be present on the landing /login page
    await expect(
      page.getByRole("button", { name: "Prijavi se s Appleom" })
    ).toBeVisible();
  });
});

// -------------------------------------------------------------------------
// URL pattern validation for prayer category pages
// -------------------------------------------------------------------------

test.describe("URL format za kategorije molitvi", () => {
  // These slugs must match the keys used in PRAYER_CATEGORIES constant
  const PRAYER_CATEGORY_SLUGS = [
    "daily_life",
    "hard_times",
    "marriage",
    "family",
    "by_saint",
    "novenas",
    "seasonal",
    "healing",
    "gratitude",
    "work",
  ];

  for (const slug of PRAYER_CATEGORY_SLUGS) {
    test(`slug '${slug}' preusmjerava na /login`, async ({ page }) => {
      await page.goto(`/faith/prayers/${slug}`);
      await expect(page).toHaveURL(/\/login/);
    });
  }
});
