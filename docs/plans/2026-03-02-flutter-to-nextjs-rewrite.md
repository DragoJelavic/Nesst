# Nesst: Flutter to Next.js Rewrite

## Decision
Delete the Flutter frontend and rewrite as a TypeScript web app with PWA support. The Supabase backend (tables, RLS, RPC, auth config, realtime) stays completely unchanged.

## Stack
- **Framework:** Next.js 15 (App Router)
- **Language:** TypeScript
- **Styling:** Tailwind CSS
- **Components:** shadcn/ui (copy-paste, no dependency)
- **Auth:** @supabase/ssr (cookie-based sessions)
- **State/Data:** React hooks + TanStack Query (React Query)
- **Fonts:** Inter (productivity), Lora (faith/prayer), Playfair Display (faith headings, logo)
- **Forms:** react-hook-form
- **Toasts:** sonner
- **Dates:** date-fns with Croatian locale (date-fns/locale/hr)
- **PWA:** next-pwa
- **Deployment:** Vercel
- **Realtime:** Supabase JS client channels
- **Testing:** Vitest (unit/hooks) + Playwright (E2E auth flow)

## What Is Preserved
- Entire Supabase backend (zero changes needed)
- All DB tables: profiles, couples, tasks, saints, prayers, prayer_completions
- All RLS policies and RPC functions (join_couple, get_prayer_streak, get_couple_prayer_days_this_week)
- Auth configuration (Apple Sign In + email)
- Existing user accounts and data

## Supabase Backend Changes Needed
- Add web redirect URL to Auth settings: `https://<domain>/auth/callback` + `http://localhost:3000/auth/callback`
- Register Apple **Services ID** (separate from App ID) for web OAuth in Apple Developer portal
- Configure Services ID credentials in Supabase Apple provider
- Add `couples` table to realtime publication: `ALTER PUBLICATION supabase_realtime ADD TABLE public.couples;`

## Project Structure

```
app/
├── layout.tsx                     # Root: providers, fonts, metadata
├── auth/
│   └── callback/route.ts          # OAuth callback handler (Apple Sign In)
├── (auth)/
│   ├── login/page.tsx
│   └── partner-invite/page.tsx
├── (app)/                         # Protected shell with bottom tabs
│   ├── layout.tsx                 # Tab bar + auth guard
│   ├── home/
│   │   ├── page.tsx               # Dashboard
│   │   └── saint/page.tsx         # Saint Detail
│   ├── tasks/page.tsx
│   ├── faith/
│   │   ├── page.tsx               # Faith Home
│   │   └── prayers/[category]/page.tsx  # Prayer list by category
│   └── more/page.tsx
components/
├── ui/                            # shadcn primitives (Button, Drawer, Card, Input, Tabs)
└── app/                           # SaintCard, TaskRow, PrayButton, etc.
    ├── saint-card.tsx
    ├── task-row.tsx
    ├── pray-button.tsx
    ├── couple-pulse-badge.tsx
    ├── stats-row.tsx
    ├── add-task-drawer.tsx         # Drawer (vaul), not Dialog — mobile-first
    ├── prayer-detail-drawer.tsx    # Prayer detail as Drawer
    ├── edit-profile-drawer.tsx     # Edit profile as Drawer
    ├── gender-chip.tsx             # Reusable gender selection chip
    ├── category-card.tsx           # Prayer category grid card
    └── tab-bar.tsx                 # Bottom tab navigation
lib/
├── supabase/
│   ├── client.ts                  # Browser client
│   ├── server.ts                  # Server Component client (cookie-based)
│   ├── middleware.ts              # Auth session refresh helper
│   └── realtime.ts                # Shared realtime + TanStack Query invalidation pattern
├── strings.ts                     # S object — all Croatian strings
├── constants.ts                   # Colors, spacing, radius, design tokens
├── types.ts                       # DB types (generated via supabase gen types)
├── utils.ts                       # categoryLabel(), date formatting, Web Share wrapper
└── hooks/
    ├── use-auth.ts                # signIn, signUp, signInWithApple, signOut, resetPassword, user, error
    ├── use-couple.ts              # createCouple, joinCouple, updateProfile, partnerJoined (realtime)
    ├── use-tasks.ts               # CRUD, realtime, filtered/segmented, completedTodayCount
    ├── use-saint.ts               # saintOfTheDay
    ├── use-prayers.ts             # byCategory, search, byId
    ├── use-prayer-streak.ts       # streak (RPC), couplePrayerDays (RPC), hasPrayedToday (realtime)
    └── use-pray.ts                # prayForSaint mutation + invalidation
public/
├── manifest.json                  # PWA manifest (lang: 'hr')
└── icons/                         # 192px + 512px app icons
middleware.ts                      # Auth redirect guard
tailwind.config.ts                 # Full design tokens
```

## Supabase Integration

Three Supabase client variants for Next.js:
- **Browser client** (`client.ts`): Used in Client Components
- **Server client** (`server.ts`): Used in Server Components, reads cookies
- **Middleware client** (`middleware.ts`): Refreshes auth session on each request

### Auth Flow
- `middleware.ts` at project root checks session cookie, redirects unauthenticated users to `/login`
- `app/auth/callback/route.ts` handles OAuth redirect — exchanges code for session, sets cookie
- Apple Sign In: `supabase.auth.signInWithOAuth({ provider: 'apple' })` → redirect to Apple → callback
- Email/password: `signInWithPassword` / `signUp`

### Realtime + TanStack Query Pattern
Shared pattern in `lib/supabase/realtime.ts` — every hook that needs live data follows this:
```ts
// 1. useQuery for initial fetch + cache
const { data } = useQuery({ queryKey: ['tasks', coupleId], queryFn: fetchTasks });

// 2. useEffect subscribes to realtime channel, invalidates query on changes
useEffect(() => {
  const channel = supabase.channel('tasks-changes')
    .on('postgres_changes',
      { event: '*', schema: 'public', table: 'tasks', filter: `couple_id=eq.${coupleId}` },
      () => queryClient.invalidateQueries({ queryKey: ['tasks', coupleId] })
    ).subscribe();
  return () => { supabase.removeChannel(channel); };
}, [coupleId]);
```
This invalidation-based approach causes a re-fetch on each change — acceptable for a 2-person app.

### Query Key Hierarchy
```ts
['auth', 'user']                    // current user profile
['couple', coupleId]                // couple data
['tasks', coupleId]                 // all couple tasks (realtime)
['tasks', coupleId, 'completed']    // completed today count
['saint', dateString]               // saint of the day
['prayers', category]               // prayers by category
['prayers', 'search', query]        // prayer search results
['prayer', prayerId]                // single prayer
['prayer-streak', userId]           // prayer streak (RPC)
['couple-prayer-days', coupleId]    // couple prayer days this week (RPC)
['prayed-today', userId, saintId]   // has prayed today (realtime)
```

## Design System

### Colors (Tailwind Config)
```ts
colors: {
  bg: '#F8F9FA',
  card: '#FFFFFF',
  brand: '#1A1A2E',
  accent: '#4A90D9',
  success: '#34C759',
  pulse: '#FF6B6B',
  faith: { gold: '#C4993D', bg: '#FDF6EF', warm: '#F5EDE3' },
  his: '#5B8DEF',
  hers: '#E991B6',
  gray: { DEFAULT: '#8E8E93', light: '#E5E5EA', divider: '#F2F2F7' },
  // Gradient endpoints (not in original AppColors)
  'pulse-end': '#FF8E8E',       // CouplePulseBadge gradient end
  'faith-gold-end': '#D4A843',  // PrayButton gradient end
  'faith-body': '#2C2C2E',      // Faith body text color
}
```

### Spacing (Tailwind Config)
```ts
spacing: {
  xs: '4px',
  sm: '8px',
  md: '12px',
  base: '16px',
  lg: '20px',
  xl: '24px',
  xxl: '28px',
}
```

### Border Radius (Tailwind Config)
```ts
borderRadius: {
  sm: '8px',
  md: '12px',
  lg: '14px',
  xl: '16px',
  card: '14px',
  button: '20px',
}
```

### Typography
Three font families via `next/font/google`:
- **Inter** → `font-sans` — UI, tasks, tabs
- **Lora** → `font-serif` — prayer text, faith body, labels
- **Playfair Display** → `font-display` — faith headings, "Nesst" logo

Type scale (CSS classes or Tailwind utilities):
- **Productivity**: headlineLarge(26/700), headlineMedium(22/700), titleLarge(17/700), titleMedium(15/600), bodyLarge(15/500), bodyMedium(14), bodySmall(12/gray), labelLarge(13/600/accent), labelSmall(11/600/1.2 ls)
- **Faith**: faithHeading(Playfair, 28/700), faithSubheading(Lora, 18/700), faithBody(Lora, 16/400/1.7lh/#2C2C2E), faithPrayer(Lora, 17/400/italic/1.8lh), faithLabel(Lora, 11/600/1.5ls/gold), faithPatronage(Lora, 14/400/italic/gold)

### Key UI Patterns
- Partner tasks: `opacity-70`
- Task assignee circle: `w-[18px] h-[18px] rounded-full` with his/hers colors
- Priority borders: `border-l-4 border-pulse` / `border-accent` / `border-gray-light`
- Faith tab: gold when active, other tabs accent blue
- Swipe gestures: touch events on mobile via `@use-gesture/react`, action buttons on desktop
- Bottom sheets → shadcn Drawer (vaul-based) for mobile-first feel
- Toasts via `sonner` for auth errors, success confirmations
- Web Share API with clipboard fallback for invite code sharing
- Form validation via `react-hook-form`
- HTML `autocomplete` attributes on email/password fields

## Component Mapping

| Component | File | Notes |
|---|---|---|
| `<SaintCard />` | `saint-card.tsx` | Warm bg, serif title |
| `<TaskRow />` | `task-row.tsx` | Touch swipe on mobile, action buttons on desktop |
| `<PrayButton />` | `pray-button.tsx` | Gold gradient, visual feedback on press |
| `<CouplePulseBadge />` | `couple-pulse-badge.tsx` | Heart + score, gradient |
| `<StatsRow />` | `stats-row.tsx` | 3-column layout |
| `<AddTaskDrawer />` | `add-task-drawer.tsx` | Drawer (vaul), not Dialog |
| `<PrayerDetailDrawer />` | `prayer-detail-drawer.tsx` | Full prayer text, title, source |
| `<EditProfileDrawer />` | `edit-profile-drawer.tsx` | Name + gender edit |
| `<GenderChip />` | `gender-chip.tsx` | Reusable gender selection |
| `<CategoryCard />` | `category-card.tsx` | Prayer category grid item |
| `<TabBar />` | `tab-bar.tsx` | Bottom tabs in (app)/layout.tsx |

## Hook Mapping

| Hook | Responsibilities |
|---|---|
| `useAuth()` | signInWithApple, signInWithEmail, signUpWithEmail, signOut, resetPassword, user, errorMessage (Croatian) |
| `useCouple()` | createCouple, joinCouple, updateProfile, partnerJoined (realtime listener) |
| `useTasks()` | allCoupleTasks (realtime), filteredTasks (derived via useMemo), createTask, toggleComplete, deleteTask, completedTodayCount, taskSegment (useState) |
| `useSaint()` | saintOfTheDay query |
| `usePrayers()` | byCategory, search, byId |
| `usePrayerStreak()` | streak (RPC), couplePrayerDays (RPC), hasPrayedToday (realtime) |
| `usePray()` | prayForSaint mutation + invalidation of hasPrayedToday + streak |

## Croatian Strings

All ~100 strings in `lib/strings.ts` as a TS object. Includes:
- All string constants from the Flutter `S` class
- 6 hardcoded strings found outside `S` that must be added:
  - `'SVETAC DANA'` (saint card label)
  - `'BLAGDAN'` (feast day label)
  - `'MOLITVA'` (prayer label)
  - `'$streak dana zaredom'` → `daysInRow: (n: number) => \`${n} dana zaredom\``
  - `'Greška pri učitavanju.'` (loading error — with proper diacritics)
  - `'$weekNumber. tjedan'` → `weekNumber: (n: number) => \`${n}. tjedan\``
- Gendered helpers: `prayedStatus(isMale)`, `partnerTasks(partnerIsMale)`
- Time-based greeting: `greeting()`

## Error Handling

Auth errors mapped to Croatian strings (from auth_provider.dart pattern):
```ts
function mapAuthError(error: AuthError): string {
  const msg = error.message.toLowerCase();
  if (msg.includes('invalid login credentials')) return S.authInvalidCredentials;
  if (msg.includes('email not confirmed')) return S.authEmailNotConfirmed;
  if (msg.includes('user already registered')) return S.authUserAlreadyExists;
  if (msg.includes('weak password')) return S.authWeakPassword;
  if (msg.includes('rate limit')) return S.authTooManyRequests;
  return S.authError;
}
```

Loading states: TanStack Query `isPending` / `isFetching` flags → skeleton loaders or spinners with brand colors.

## PWA Configuration

- `manifest.json`: name "Nesst", short_name "Nesst", theme_color `#1A1A2E`, lang `hr`, display `standalone`
- Service worker via `next-pwa`: cache static assets, stale-while-revalidate for saints/prayers
- No offline task editing (online-only for MVP, matching current behavior)
- Add-to-homescreen on mobile Safari/Chrome

## Implementation Order

### Step 0: Architecture Review ✅ COMPLETE
Verdict: **GO WITH CONDITIONS** — all conditions incorporated into this plan.

### Step 1: Scaffold + Supabase Setup
- Delete Flutter app files (lib/, test/, pubspec.yaml, ios/, android/, macos/, etc.)
- Init Next.js project with TypeScript at repo root
- Tailwind config with full design tokens (colors, spacing, radius)
- shadcn/ui init (Button, Drawer, Card, Input, Tabs)
- Three Supabase clients (browser, server, middleware)
- Auth middleware (redirect guard)
- Auth callback route (`app/auth/callback/route.ts`)
- PWA manifest + next-pwa setup
- Generated Supabase types
- `lib/strings.ts` — all Croatian strings
- `lib/constants.ts` — design tokens
- `lib/supabase/realtime.ts` — shared realtime pattern
- Supabase config: add web redirect URLs, add couples to realtime publication
- Apple Services ID registration (manual step — documented)

### Step 2: Auth
- Login screen (Apple OAuth + email/password + react-hook-form)
- `useAuth()` hook with Croatian error mapping
- Auth callback handler
- Partner invite screen (4-step flow: initial/created/joining/profileSetup)
- `useCouple()` hook with realtime partner join detection
- Gender selection with `<GenderChip />`
- Web Share API for invite code + clipboard fallback
- Toast notifications via sonner

### Step 3: Dashboard
- Greeting (time-based, Croatian, date-fns with hr locale)
- `<SaintCard />` with link to saint detail
- Today's tasks summary (my tasks + partner tasks at 0.7 opacity)
- `<StatsRow />` (my tasks count, done today, prayer streak)
- `<CouplePulseBadge />` with gradient

### Step 4: Tasks
- `useTasks()` hook with realtime
- Task list with segmented control (Svi / Moji / Gotovo)
- `<TaskRow />` with swipe-to-complete (mobile) + action buttons
- `<AddTaskDrawer />` (assignee, due date, priority, category)
- Realtime sync between partners
- Task completion with visual feedback
- Overdue indicator + filtering

### Step 5: Faith
- `useSaint()`, `usePrayers()`, `usePrayerStreak()`, `usePray()` hooks
- Faith Home: saint card, prayer `<CategoryCard />` grid, search
- Saint Detail: warm reading layout, `<PrayButton />` with gradient, streak
- Prayer list by category (`/faith/prayers/[category]`)
- `<PrayerDetailDrawer />` for full prayer view
- Prayer streak tracking

### Step 6: Settings
- Profile display
- `<EditProfileDrawer />` (name, gender)
- Logout with confirmation dialog
- "Coming soon" items (budget, grocery, meal planning)

## Data Fetching Strategy
- Saints and prayers (public data): can use Server Components for initial render
- All user-specific data (tasks, profile, couple, streaks): Client Components with TanStack Query
- Auth-dependent routes: all Client Components (session is cookie-based but state is client-side)

## Testing Strategy
- **Vitest**: Unit tests for hooks (useAuth, useTasks), utility functions (mapAuthError, greeting, categoryLabel)
- **Playwright**: E2E for auth flow (login, sign up, OAuth callback) and critical paths (create task, pray)
- **Accessibility**: Semantic HTML, ARIA labels, keyboard navigation (web advantage over Flutter)
