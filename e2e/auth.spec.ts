import { test, expect } from "@playwright/test";

/**
 * auth.spec.ts — Authentication flow tests (Nesst)
 *
 * These tests do NOT use real Supabase credentials. They verify:
 *   - Page structure and Croatian UI text
 *   - Auth middleware redirects (unauthenticated → /login)
 *   - Form field presence and basic client-side validation
 */

test.describe("Preusmjeravanje neautentificiranih korisnika", () => {
  test("preusmerava /home na /login bez autentifikacije", async ({ page }) => {
    await page.goto("/home");
    await expect(page).toHaveURL(/\/login/);
  });
});

test.describe("Stranica za prijavu — struktura i sadržaj", () => {
  test.beforeEach(async ({ page }) => {
    await page.goto("/login");
  });

  test("prikazuje Nesst brendiranje i podnaslov", async ({ page }) => {
    // H1 with "Nesst" branding
    await expect(page.locator("h1")).toContainText("Nesst");

    // App subtitle: "Za parove u vjeri"
    await expect(page.getByText("Za parove u vjeri")).toBeVisible();
  });

  test("prikazuje gumb za prijavu s Appleom", async ({ page }) => {
    // Apple sign-in button with Croatian label
    await expect(
      page.getByRole("button", { name: "Prijavi se s Appleom" })
    ).toBeVisible();
  });

  test("prikazuje polja za e-mail i lozinku", async ({ page }) => {
    // Email input (placeholder "E-mail")
    await expect(page.getByPlaceholder("E-mail")).toBeVisible();

    // Password input (placeholder "Lozinka")
    await expect(page.getByPlaceholder("Lozinka")).toBeVisible();
  });

  test("prikazuje gumb za prijavu", async ({ page }) => {
    // Sign-in submit button
    await expect(
      page.getByRole("button", { name: "Prijavi se" })
    ).toBeVisible();
  });

  test("URL ostaje na /login", async ({ page }) => {
    await expect(page).toHaveURL(/\/login/);
  });
});

test.describe("Stranica za prijavu — stvori račun", () => {
  test("prikazuje gumb za stvaranje računa", async ({ page }) => {
    await page.goto("/login");

    // There are two elements with "Stvori račun" text:
    // one is a footer toggle button, the other becomes the submit when toggled.
    // The footer link is always visible in sign-in mode.
    await expect(
      page.getByRole("button", { name: "Stvori račun" })
    ).toBeVisible();
  });

  test("preklapanje u mod za stvaranje računa prikazuje polje za ime", async ({
    page,
  }) => {
    await page.goto("/login");

    // Click "Stvori račun" footer toggle to switch to sign-up mode
    await page.getByRole("button", { name: "Stvori račun" }).click();

    // Name field should now appear
    await expect(page.getByPlaceholder("Ime")).toBeVisible();

    // Submit button should now read "Stvori račun"
    await expect(
      page.getByRole("button", { name: "Stvori račun" }).first()
    ).toBeVisible();
  });
});

test.describe("Stranica za prijavu — validacija praznog obrasca", () => {
  test("prikazuje grešku za e-mail kada je polje prazno", async ({ page }) => {
    await page.goto("/login");

    // Click sign-in without filling any fields
    await page.getByRole("button", { name: "Prijavi se" }).click();

    // Expect a Croatian validation message for empty email
    await expect(page.getByText("Unesite e-mail adresu")).toBeVisible();
  });

  test("prikazuje grešku za lozinku kada je e-mail popunjen ali lozinka nije", async ({
    page,
  }) => {
    await page.goto("/login");

    // Fill in email only
    await page.getByPlaceholder("E-mail").fill("test@example.com");

    // Click sign-in without a password
    await page.getByRole("button", { name: "Prijavi se" }).click();

    // Expect a Croatian validation message for empty password
    await expect(page.getByText("Unesite lozinku")).toBeVisible();
  });

  test("prikazuje grešku za ime u modu stvaranja računa", async ({ page }) => {
    await page.goto("/login");

    // Switch to sign-up mode
    await page.getByRole("button", { name: "Stvori račun" }).click();

    // Click submit without filling anything
    await page.getByRole("button", { name: "Stvori račun" }).first().click();

    // Expect a Croatian validation message for empty name
    await expect(page.getByText("Unesite ime")).toBeVisible();
  });
});
