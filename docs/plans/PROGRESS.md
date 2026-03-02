# Nesst Next.js Rewrite — Progress Tracker

> Last updated: 2026-03-02
> Ref plan: `2026-03-02-nextjs-implementation-plan.md`

---

## Status: All UI screens done. Build clean. Ready for testing.

---

## ✅ Infrastructure

| What | File |
|------|------|
| Next.js 15 project init | root |
| Tailwind CSS v4 + shadcn/ui | `tailwind.config.ts`, `components/ui/` |
| Supabase browser client | `lib/supabase/client.ts` |
| Supabase server client | `lib/supabase/server.ts` |
| Supabase middleware client | `lib/supabase/middleware.ts` |
| Auth middleware (route protection) | `middleware.ts` |
| OAuth callback route | `app/auth/callback/route.ts` |
| TanStack Query + Toaster providers | `lib/providers.tsx` |
| TypeScript types | `lib/types.ts` |
| Croatian strings | `lib/strings.ts` |
| Constants (categories, priorities) | `lib/constants.ts` |
| Date utilities | `lib/utils/dates.ts` |
| Auth error mapping (Croatian) | `lib/utils/auth-errors.ts` |
| Share utility | `lib/utils/share.ts` |

---

## ✅ Data Hooks (Supabase-wired)

| Hook | What it does |
|------|-------------|
| `use-auth.ts` | Auth state, profile query, signIn/signUp/Apple OAuth/signOut/resetPassword |
| `use-couple.ts` | createCouple, joinCouple (RPC), updateProfile, watchForPartner (realtime) |
| `use-tasks.ts` | All tasks query + realtime channel, filtered views (today/all/mine/done), createTask/toggleComplete/deleteTask |
| `use-saint.ts` | Feast day saint lookup by today's date |
| `use-prayers.ts` | usePrayersByCategory, usePrayerSearch (ilike), usePrayerById |
| `use-prayer-streak.ts` | streak (RPC), couple prayer days this week (RPC), hasPrayedToday + realtime invalidation |
| `use-pray.ts` | Insert prayer_completion mutation with cache invalidation |

---

## ✅ Database Schema (`supabase/migrations/001_initial_schema.sql`)

### Tables
- `couples` — invite_code (UNIQUE), partner1_id, partner2_id
- `profiles` — id (FK auth.users), name, gender (M/F), couple_id
- `tasks` — couple_id scoped, priority, category, is_completed, recurring support
- `saints` — UNIQUE(feast_month, feast_day), biography, patronage, prayer, liturgical_color
- `prayers` — category, intention_tags TEXT[], source, saint_id, is_traditional
- `prayer_completions` — user_id, couple_id, prayer_type, UNIQUE per user+type+day

### Indexes
- `tasks`: couple_id, assigned_to, due_date
- `saints`: feast_month + feast_day (composite)
- `prayers`: category, intention_tags (GIN)
- `prayer_completions`: user_id + completed_at

### Trigger
- `on_auth_user_created` → `handle_new_user()` — auto-creates profile row on signup, reads `full_name` from user metadata

### Realtime
- Enabled on: `tasks`, `prayer_completions`

### RLS
- `profiles`: own read/update + partner read (via couple_id)
- `couples`: members read/update, anyone can create (as partner1)
- `tasks`: couple members full CRUD
- `saints` / `prayers`: public SELECT
- `prayer_completions`: own + partner read, own insert

### RPC Functions (SECURITY DEFINER)
- `join_couple(p_invite_code, p_user_id)` — atomic partner join, updates both couples + profiles
- `get_prayer_streak(p_user_id)` — consecutive prayer day count
- `get_couple_prayer_days_this_week(p_couple_id)` — days both prayed this week

---

## ✅ Seed Data (`supabase/migrations/002_seed_saints.sql`)

- Saints data seeded

---

## ✅ UI Screens

| Route | File | Notes |
|-------|------|-------|
| `/login` | `app/(auth)/login/page.tsx` | Apple OAuth + email, Croatian |
| `/partner-invite` | `app/(auth)/partner-invite/page.tsx` | Create/join couple, realtime partner detection |
| `/home` | `app/(app)/home/page.tsx` | Dashboard: saint card, couple pulse, tasks summary |
| `/home/saint` | `app/(app)/home/saint/page.tsx` | Full saint detail + swipe gesture |
| `/tasks` | `app/(app)/tasks/page.tsx` | Task list, filters, add-task drawer |
| `/faith` | `app/(app)/faith/page.tsx` | Prayer hub: saint, streak, search, category grid |
| `/faith/prayers/[category]` | `app/(app)/faith/prayers/[category]/page.tsx` | Prayer list by category, detail drawer |
| `/more` | `app/(app)/more/page.tsx` | Settings, edit profile, logout |

---

## ✅ Shared Components

| Component | Purpose |
|-----------|---------|
| `components/app/tab-bar.tsx` | Bottom tab bar (home/tasks/faith/more) |
| `components/app/saint-card.tsx` | Saint of the day card |
| `components/app/pray-button.tsx` | "Molio/la sam danas" prayer button |
| `components/app/couple-pulse-badge.tsx` | Heart + couple prayer score badge |
| `components/app/stats-row.tsx` | Dashboard stats row |
| `components/app/task-row.tsx` | Single task row with completion toggle |
| `components/app/add-task-drawer.tsx` | Bottom sheet to create a task |
| `components/app/category-card.tsx` | Prayer category grid card (links to /faith/prayers/[category]) |
| `components/app/prayer-detail-drawer.tsx` | Full prayer text bottom sheet |
| `components/app/edit-profile-drawer.tsx` | Name + gender edit bottom sheet |
| `components/app/gender-chip.tsx` | M/F gender indicator chip |

---

## ✅ Tests

| What | File | Result |
|------|------|--------|
| Vitest config | `vitest.config.ts` | node env, @vitejs/plugin-react, @/* alias |
| Test setup | `tests/setup.ts` | @testing-library/jest-dom |
| Type helpers | `tests/unit/types.test.ts` | 12 tests — isMale, isTaskOverdue, isTaskDueToday |
| Date utils | `tests/unit/dates.test.ts` | 16 tests — 6 date functions, Croatian formatting |
| Auth error mapping | `tests/unit/auth-errors.test.ts` | 18 tests — mapAuthError Croatian strings |
| Playwright config | `playwright.config.ts` | chromium, webServer auto-start, trace on retry |
| Auth E2E | `e2e/auth.spec.ts` | 11 tests — redirects, page structure, validation |
| Navigation E2E | `e2e/navigation.spec.ts` | 10 tests — protected routes, no infinite loops |
| Faith E2E | `e2e/faith.spec.ts` | 21 tests — all 10 prayer category route redirects |

Vitest: **46/46 passing** (271ms)
Playwright: **42 tests listed**, run with `npx playwright test` (requires `npm run dev`)

---

## ✅ Final polish

| What | Details |
|------|---------|
| CLAUDE.md update | Rewritten for Next.js — stack, architecture, coding rules, date-fns Croatian dates |
| PWA re-enabled | `@ducanh2912/next-pwa` v10 working; root cause was Turbopack + webpack conflict; fixed with `turbopack: {}` in config + `next build --webpack` for production; sw.js + workbox generated |

---

## Notes

| What | Notes |
|------|-------|
| Middleware couple-check | Handled at page level: partner-invite redirects to /home if profile.couple_id + name + gender set |
| Email on profiles | `profiles.email` column not in schema — app reads email from `auth.users` via `useAuth().user.email` |
| Playwright live run | Requires real Supabase env + test credentials — run manually with `npx playwright test` |

---

## All done. Build clean. 46 unit tests passing.

---

## Build

```
✓ Compiled successfully (Turbopack, 2.8s)
✓ All 12 routes generated
  /login, /partner-invite, /home, /home/saint, /tasks, /faith,
  /faith/prayers/[category], /more, /auth/callback, /, /_not-found
```
