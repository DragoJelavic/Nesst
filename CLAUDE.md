# Nesst — Catholic Couple's App

## Project
Next.js 15 + Supabase app for Catholic couples. MVP: 5 screens.
Core loop: open → pray → check tasks → close.

## Critical Rules
1. **ALL UI text in Croatian** — use `S` object from `lib/strings.ts`
2. Croatian Localization doc (`docs/Nesst Croatian Localization.docx`) overrides all other docs for text
3. Gender-aware text: `molio/molila` based on `profile.gender` ('M'/'F')
4. Croatian date format: `format(date, 'EEEE, d. MMMM', { locale: hr })` with `date-fns/locale/hr`
5. Every Claude Code prompt should end with: "VAŽNO: Sav UI tekst na HRVATSKOM."

## Tech Stack
- **Next.js 15** (App Router), TypeScript, Tailwind CSS v4, shadcn/ui
- **Supabase** (@supabase/ssr — browser client, server client, middleware client)
- **State**: TanStack Query (staleTime 60s) + Supabase realtime channels
- **Auth**: Apple Sign In (OAuth via signInWithOAuth) + email/password fallback
- **Packages**: sonner (toasts), react-hook-form, date-fns, vaul (drawers), @use-gesture/react, lucide-react
- **Testing**: Vitest (unit), Playwright (E2E)

## Architecture
```
app/(auth)/           → login, partner-invite (no bottom tabs)
app/(app)/            → home, tasks, faith, more (with bottom tab bar)
app/auth/callback/    → OAuth code exchange
lib/supabase/         → client.ts (browser), server.ts (server), middleware.ts (middleware)
lib/hooks/            → use-auth.ts, use-couple.ts, use-tasks.ts, use-saint.ts,
                        use-prayers.ts, use-prayer-streak.ts, use-pray.ts
lib/utils/            → dates.ts, auth-errors.ts, share.ts
lib/                  → strings.ts, constants.ts, types.ts, providers.tsx
components/ui/        → shadcn/ui components
components/app/       → tab-bar, saint-card, pray-button, couple-pulse-badge,
                        stats-row, task-row, add-task-drawer, category-card,
                        prayer-detail-drawer, edit-profile-drawer, gender-chip
middleware.ts         → protects all routes; unauthenticated → /login
tests/unit/           → Vitest unit tests
e2e/                  → Playwright E2E tests
```

## Coding Rules
- Use `createClient()` from `@/lib/supabase/client` in client components
- Use `createClient()` from `@/lib/supabase/server` in server components and route handlers
- TanStack Query keys: `["entity", id]` pattern (e.g. `["tasks", coupleId]`)
- Realtime: invalidate `queryClient` on `postgres_changes`; always cleanup channel in `useEffect` return
- Drawers use `vaul` via shadcn's `Drawer` component
- All pages are `"use client"` unless they are pure server components

## Design System (from React prototype: `docs/Nesst Prototip HR.pdf`)
Colors:
- `bg: #F8F9FA` `card: #FFFFFF` `brand: #1A1A2E` `accent: #4A90D9`
- `success: #34C759` `pulse: #FF6B6B` `faithGold: #C4993D`
- `faithBg: #FDF6EF` `faithWarm: #F5EDE3`
- `his: #5B8DEF` (blue, "M") `hers: #E991B6` (pink, "Z")
- `gray: #8E8E93` `lightGray: #E5E5EA` `divider: #F2F2F7`

Typography:
- **Productivity**: SF Pro / system sans-serif
- **Faith**: Serif (Lora/Playfair Display for titles, Georgia for prayer text)
- Haptic feedback on task completion + prayer buttons

Key UI patterns:
- Partner tasks at 0.7 opacity
- Task assignee: 18px circle with initial (his=blue, hers=pink)
- Priority border colors: high=pulse, medium=accent, low=lightGray
- Couple's Pulse badge: heart + score in Dashboard header
- Faith tab gets gold when active; other tabs get accent blue

## Database (Supabase)
Tables: profiles, couples, tasks, saints, prayers, prayer_completions
RLS: All user data scoped via couple_id. Saints/prayers are public.
Realtime: enabled on tasks, prayer_completions, couples.

## Key Documentation
- `docs/Nesst Solo Dev Roadmap.docx` — Roadmap, tech stack, week-by-week plan
- `docs/Nesst Croatian Localization.docx` — All Croatian translations + saint/prayer generation prompts
- `docs/Nesst Implementation Guide Weeks1-3.docx` — Detailed specs, SQL, RLS, Claude Code prompts, gotchas
- `docs/Nesst Prototip HR.pdf` — **Interactive React prototype** (design source of truth: exact colors, layouts, spacing, Croatian sample data)
