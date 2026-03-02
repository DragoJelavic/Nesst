import { test, expect } from "@playwright/test";

/**
 * navigation.spec.ts — Navigation and routing tests (Nesst)
 *
 * Because all (app) routes are protected by Supabase auth middleware,
 * unauthenticated requests are always redirected to /login.
 * These tests verify that routing and redirect behaviour works correctly
 * without needing real credentials.
 */

// -------------------------------------------------------------------------
// Protected routes — all must redirect to /login when unauthenticated
// -------------------------------------------------------------------------

const PROTECTED_ROUTES = [
  { path: "/home",       description: "Početna (dashboard)" },
  { path: "/tasks",      description: "Zadaci" },
  { path: "/faith",      description: "Vjera" },
  { path: "/more",       description: "Više" },
  { path: "/home/saint", description: "Svetac dana" },
];

test.describe("Zaštićene rute preusmjeravaju na /login", () => {
  for (const { path, description } of PROTECTED_ROUTES) {
    test(`${description} (${path}) preusmjerava neautentificiranog korisnika`, async ({
      page,
    }) => {
      await page.goto(path);
      await expect(page).toHaveURL(/\/login/);
    });
  }
});

// -------------------------------------------------------------------------
// Public routes — must be accessible without auth
// -------------------------------------------------------------------------

test.describe("Javne rute dostupne bez autentifikacije", () => {
  test("stranica za prijavu dostupna je bez prijave", async ({ page }) => {
    await page.goto("/login");

    // URL stays at /login (no redirect)
    await expect(page).toHaveURL(/\/login/);

    // Page loads without error — check for Nesst branding
    await expect(page.locator("h1")).toContainText("Nesst");
  });

  test("stranica za prijavu ne prikazuje grešku pri učitavanju", async ({
    page,
  }) => {
    const pageErrors: string[] = [];
    page.on("pageerror", (err) => pageErrors.push(err.message));

    await page.goto("/login");

    // Wait for the page to be interactive
    await page.waitForLoadState("domcontentloaded");

    // No uncaught JS exceptions should occur
    expect(pageErrors).toHaveLength(0);
  });
});

// -------------------------------------------------------------------------
// Tab bar navigation labels — verify Croatian strings exist on /login
// (Tab bar text is defined in S constants and rendered in the layout)
// -------------------------------------------------------------------------

test.describe("Struktura stranice za prijavu", () => {
  test("prikazuje razdjelnik 'ili nastavi s e-mailom'", async ({ page }) => {
    await page.goto("/login");
    await expect(page.getByText("ili nastavi s e-mailom")).toBeVisible();
  });

  test("prikazuje poveznicu za zaboravljenu lozinku", async ({ page }) => {
    await page.goto("/login");
    await expect(page.getByText("Zaboravljena lozinka?")).toBeVisible();
  });

  test("prikazuje gumb za prikaz/skrivanje lozinke", async ({ page }) => {
    await page.goto("/login");

    // The show/hide password button (eye icon)
    const toggleBtn = page.locator("button[type='button']").filter({
      hasText: /^(👁|🙈)$/,
    });
    await expect(toggleBtn).toBeVisible();
  });
});

// -------------------------------------------------------------------------
// Redirect loop protection — authenticated users at /login should be
// redirected elsewhere (cannot test without real auth, but document intent)
// -------------------------------------------------------------------------

test.describe("Nema beskonačnih preusmjeravanja", () => {
  test("visestruka navigacija na /login ne uzrokuje grešku", async ({
    page,
  }) => {
    // Navigate to /login multiple times — must not throw or infinite-loop
    await page.goto("/login");
    await page.goto("/login");
    await page.goto("/login");

    await expect(page).toHaveURL(/\/login/);
    await expect(page.locator("h1")).toContainText("Nesst");
  });
});
