# Nesst — Catholic Couple's App

## Project
Flutter + Supabase app for Catholic couples. MVP: 5 screens, 5 weeks.
Core loop: open → pray → check tasks → close.

## Critical Rules
1. **ALL UI text in Croatian** — use `S` class from `lib/core/strings.dart`
2. Croatian Localization doc (`docs/Nesst Croatian Localization.docx`) overrides all other docs for text
3. Gender-aware text: `molio/molila` based on `profile.gender` ('M'/'F')
4. Croatian date format: `DateFormat('EEEE, d. MMMM', 'hr')` with `intl` package
5. Every Claude Code prompt should end with: "VAŽNO: Sav UI tekst na HRVATSKOM."

## Tech Stack
- Flutter (feature-first: `lib/core/` + `lib/features/{auth,dashboard,tasks,faith,settings}/`)
- Supabase (Postgres, Auth, Realtime, RLS, Edge Functions)
- flutter_riverpod (state management)
- go_router (navigation with ShellRoute bottom tabs)
- Apple Sign In (native iOS) + email fallback

## Architecture
```
lib/
  core/           → theme.dart, constants.dart, strings.dart, supabase_client.dart, router.dart
  features/
    auth/         → screens/, providers/, models/
    dashboard/    → screens/, widgets/
    tasks/        → screens/, providers/, models/, widgets/
    faith/        → screens/, providers/, models/, widgets/
    settings/     → screens/
  main.dart
```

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
