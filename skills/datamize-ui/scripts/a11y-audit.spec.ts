/**
 * Datamize accessibility audit — Playwright + axe-core
 *
 * Copy to e2e/a11y-audit.spec.ts in the app (Playwright runs only tests inside the app), then:
 *   npx playwright test e2e/a11y-audit.spec.ts
 *
 * Requirements (devDependencies):
 *   @axe-core/playwright  @playwright/test
 *
 * What it does:
 *   1. Opens every route listed in ROUTES at 1280px and 390px.
 *   2. Runs axe on each, failing on serious or critical findings.
 *   3. Checks that there is a skip-to-content link.
 *   4. Checks that the page <title> includes the app name.
 *
 * Customise ROUTES and APP_NAME for each app. When the app needs
 * authentication, set up a Playwright storageState (see Playwright docs).
 *
 * Rule: accessibility.md § "How to check" — "run axe through Playwright
 * on every changed page at 1280px and 390px; zero serious or critical findings."
 */

import { test, expect } from "@playwright/test";
import AxeBuilder from "@axe-core/playwright";

// ── Customise per app ──────────────────────────────────────
// Add every route that has a distinct layout. Seed data should be loaded
// before the test run (Supabase seed, or MSW/fixtures).

const BASE_URL = process.env.BASE_URL ?? "http://localhost:5173";
const APP_NAME = process.env.APP_NAME ?? ""; // e.g. "Acme"

const ROUTES: string[] = (process.env.ROUTES ?? "/").split(",").map((r) => r.trim());

const VIEWPORTS = [
  { name: "desktop", width: 1280, height: 800 },
  { name: "phone", width: 390, height: 844 },
] as const;

// Every route is independent, so run them side by side.
test.describe.configure({ mode: "parallel" });

// ── Tests ──────────────────────────────────────────────────

for (const route of ROUTES) {
  for (const vp of VIEWPORTS) {
    test(`a11y: ${route} @ ${vp.name} (${vp.width}px)`, async ({ page }) => {
      await page.setViewportSize({ width: vp.width, height: vp.height });
      await page.goto(`${BASE_URL}${route}`, { waitUntil: "networkidle" });

      // ── axe scan ──
      const results = await new AxeBuilder({ page })
        .withTags(["wcag2a", "wcag2aa", "wcag22aa"])
        .analyze();

      const serious = results.violations.filter(
        (v) => v.impact === "serious" || v.impact === "critical"
      );

      if (serious.length > 0) {
        const summary = serious
          .map(
            (v) =>
              `[${v.impact}] ${v.id}: ${v.description}\n` +
              v.nodes.map((n) => `  → ${n.html.slice(0, 120)}`).join("\n")
          )
          .join("\n\n");

        expect(serious, `axe found ${serious.length} violation(s):\n\n${summary}`).toHaveLength(0);
      }
    });

    test(`structure: ${route} @ ${vp.name}`, async ({ page }) => {
      await page.setViewportSize({ width: vp.width, height: vp.height });
      await page.goto(`${BASE_URL}${route}`, { waitUntil: "networkidle" });

      // ── Skip link ──
      // Rule: accessibility.md — "First focusable element is a Skip to content link."
      const skipLink = page.locator('a[href^="#"]').filter({ hasText: /skip/i }).first();
      await expect.soft(skipLink, "Missing skip-to-content link").toBeAttached({ timeout: 1000 });

      // ── Page title includes app name ──
      if (APP_NAME) {
        const title = await page.title();
        expect.soft(
          title.toLowerCase(),
          `Page title "${title}" should include app name "${APP_NAME}"`
        ).toContain(APP_NAME.toLowerCase());
      }

      // ── Single h1 ──
      // Rule: accessibility.md — "One h1 per page."
      const h1Count = await page.locator("h1").count();
      expect.soft(h1Count, `Expected exactly 1 <h1>, found ${h1Count}`).toBe(1);

      // ── html[lang] ──
      // Rule: accessibility.md — "<html lang> is set."
      const lang = await page.locator("html").getAttribute("lang");
      expect.soft(lang, "Missing <html lang>").toBeTruthy();

      // ── Main landmark ──
      const main = page.locator("main");
      await expect.soft(main, "Missing <main> landmark").toBeAttached({ timeout: 1000 });
    });
  }
}

// ── Keyboard navigation smoke test ──────────────────────────
// Tabs through the first route and checks that focus is always visible.
test("keyboard: focus visible through first route", async ({ page }) => {
  await page.setViewportSize({ width: 1280, height: 800 });
  await page.goto(`${BASE_URL}${ROUTES[0]}`, { waitUntil: "networkidle" });

  // Tab 20 times and check that the focused element is visible each time.
  for (let i = 0; i < 20; i++) {
    await page.keyboard.press("Tab");

    const focused = page.locator(":focus");
    const count = await focused.count();
    if (count === 0) continue; // focus left the page (end of tab order)

    const box = await focused.boundingBox();
    if (box) {
      // The focused element should be within the viewport (not hidden
      // behind a sticky bar — WCAG 2.4.11).
      expect(
        box.y,
        `Focused element at tab ${i + 1} is above the viewport (y=${box.y})`
      ).toBeGreaterThanOrEqual(-1);
      expect(
        box.y + box.height,
        `Focused element at tab ${i + 1} is below the viewport`
      ).toBeLessThanOrEqual(800 + 1);
    }
  }
});
