# Nesst Next.js Rewrite — Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Replace the Flutter frontend with a Next.js 15 TypeScript web app (PWA) while preserving the existing Supabase backend.

**Architecture:** Next.js App Router with route groups — `(auth)` for login/invite, `(app)` for the protected tab shell. Three Supabase client variants (browser, server, middleware). TanStack Query for data fetching + Supabase realtime channels for live updates. shadcn/ui Drawer components for mobile-first bottom sheets.

**Tech Stack:** Next.js 15, TypeScript, Tailwind CSS, shadcn/ui, @supabase/ssr, TanStack Query, react-hook-form, sonner, date-fns, Playfair Display + Lora + Inter fonts, next-pwa, Vitest, Playwright

---

## Task 1: Delete Flutter App & Init Next.js Project

**Files:**
- Delete: `lib/`, `test/`, `ios/`, `macos/`, `web/`, `build/`, `.dart_tool/`, `assets/`, `.idea/`, `integration_test/`
- Delete: `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml`, `.metadata`, `.flutter-plugins-dependencies`, `nesst.iml`, `README.md`
- Keep: `docs/`, `supabase/`, `.git/`, `.claude/`, `CLAUDE.md`, `.env`, `.mcp.json`
- Create: Next.js project at repo root

**Step 1: Delete all Flutter files and directories**

```bash
rm -rf lib/ test/ ios/ macos/ web/ build/ .dart_tool/ assets/ .idea/ integration_test/
rm -f pubspec.yaml pubspec.lock analysis_options.yaml .metadata .flutter-plugins-dependencies nesst.iml README.md .gitignore .DS_Store
```

**Step 2: Init Next.js project at repo root**

```bash
npx create-next-app@latest . --typescript --tailwind --eslint --app --src-dir=false --import-alias="@/*" --use-npm --no-turbopack
```

Select defaults when prompted. This creates `app/`, `public/`, `next.config.ts`, `tailwind.config.ts`, `tsconfig.json`, `package.json`, `.gitignore`.

**Step 3: Install all dependencies**

```bash
npm install @supabase/ssr @supabase/supabase-js @tanstack/react-query sonner react-hook-form date-fns vaul @use-gesture/react
npm install -D @ducanh2912/next-pwa vitest @testing-library/react @testing-library/jest-dom @playwright/test jsdom
```

**Step 4: Set up environment variables**

Create `.env.local` (the existing `.env` has the values):
```
NEXT_PUBLIC_SUPABASE_URL=https://zbuapxeohiuowujcdheo.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=sb_publishable_eRVVcx_iJrY79f-kLfmRhA_Y42vEq9w
```

**Step 5: Verify the project runs**

```bash
npm run dev
```

Open `http://localhost:3000` — should show default Next.js page.

**Step 6: Commit**

```bash
git add -A
git commit -m "chore: delete Flutter app, init Next.js project with dependencies"
```

---

## Task 2: Tailwind Design Tokens & Fonts

**Files:**
- Modify: `tailwind.config.ts`
- Modify: `app/layout.tsx`
- Create: `app/globals.css` (replace default)

**Step 1: Configure Tailwind with full design tokens**

Replace `tailwind.config.ts`:

```typescript
import type { Config } from "tailwindcss";

const config: Config = {
  content: [
    "./app/**/*.{js,ts,jsx,tsx,mdx}",
    "./components/**/*.{js,ts,jsx,tsx,mdx}",
    "./lib/**/*.{js,ts,jsx,tsx,mdx}",
  ],
  theme: {
    extend: {
      colors: {
        bg: "#F8F9FA",
        card: "#FFFFFF",
        brand: "#1A1A2E",
        accent: "#4A90D9",
        success: "#34C759",
        pulse: "#FF6B6B",
        "pulse-end": "#FF8E8E",
        faith: {
          gold: "#C4993D",
          "gold-end": "#D4A843",
          bg: "#FDF6EF",
          warm: "#F5EDE3",
          body: "#2C2C2E",
        },
        his: "#5B8DEF",
        hers: "#E991B6",
        gray: {
          DEFAULT: "#8E8E93",
          light: "#E5E5EA",
          divider: "#F2F2F7",
        },
      },
      spacing: {
        xs: "4px",
        sm: "8px",
        md: "12px",
        base: "16px",
        lg: "20px",
        xl: "24px",
        xxl: "28px",
      },
      borderRadius: {
        sm: "8px",
        md: "12px",
        lg: "14px",
        xl: "16px",
        card: "14px",
        button: "20px",
      },
      fontFamily: {
        sans: ["var(--font-inter)", "system-ui", "sans-serif"],
        serif: ["var(--font-lora)", "Georgia", "serif"],
        display: ["var(--font-playfair)", "Georgia", "serif"],
      },
    },
  },
  plugins: [],
};
export default config;
```

**Step 2: Set up fonts in root layout**

Replace `app/layout.tsx`:

```tsx
import type { Metadata, Viewport } from "next";
import { Inter, Lora, Playfair_Display } from "next/font/google";
import "./globals.css";

const inter = Inter({ subsets: ["latin", "latin-ext"], variable: "--font-inter" });
const lora = Lora({ subsets: ["latin", "latin-ext"], variable: "--font-lora" });
const playfair = Playfair_Display({ subsets: ["latin", "latin-ext"], variable: "--font-playfair" });

export const metadata: Metadata = {
  applicationName: "Nesst",
  title: { default: "Nesst", template: "%s — Nesst" },
  description: "Za parove u vjeri",
  manifest: "/manifest.json",
  appleWebApp: {
    capable: true,
    statusBarStyle: "default",
    title: "Nesst",
  },
};

export const viewport: Viewport = {
  themeColor: "#1A1A2E",
  width: "device-width",
  initialScale: 1,
  maximumScale: 1,
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="hr" className={`${inter.variable} ${lora.variable} ${playfair.variable}`}>
      <body className="bg-bg font-sans text-brand antialiased">{children}</body>
    </html>
  );
}
```

**Step 3: Set up globals.css**

Replace `app/globals.css`:

```css
@import "tailwindcss";

@theme {
  --color-bg: #F8F9FA;
  --color-card: #FFFFFF;
  --color-brand: #1A1A2E;
  --color-accent: #4A90D9;
  --color-success: #34C759;
  --color-pulse: #FF6B6B;
  --color-pulse-end: #FF8E8E;
  --color-faith-gold: #C4993D;
  --color-faith-gold-end: #D4A843;
  --color-faith-bg: #FDF6EF;
  --color-faith-warm: #F5EDE3;
  --color-faith-body: #2C2C2E;
  --color-his: #5B8DEF;
  --color-hers: #E991B6;
  --color-gray: #8E8E93;
  --color-gray-light: #E5E5EA;
  --color-gray-divider: #F2F2F7;
}

/* Faith typography utilities */
.faith-heading {
  font-family: var(--font-playfair), Georgia, serif;
  font-size: 28px;
  font-weight: 700;
}

.faith-subheading {
  font-family: var(--font-lora), Georgia, serif;
  font-size: 18px;
  font-weight: 700;
}

.faith-body {
  font-family: var(--font-lora), Georgia, serif;
  font-size: 16px;
  font-weight: 400;
  line-height: 1.7;
  color: #2C2C2E;
}

.faith-prayer {
  font-family: var(--font-lora), Georgia, serif;
  font-size: 17px;
  font-weight: 400;
  font-style: italic;
  line-height: 1.8;
}

.faith-label {
  font-family: var(--font-lora), Georgia, serif;
  font-size: 11px;
  font-weight: 600;
  letter-spacing: 1.5px;
  text-transform: uppercase;
  color: #C4993D;
}

.faith-patronage {
  font-family: var(--font-lora), Georgia, serif;
  font-size: 14px;
  font-weight: 400;
  font-style: italic;
  color: #C4993D;
}
```

**Step 4: Verify fonts render**

```bash
npm run dev
```

Check `http://localhost:3000` renders with correct fonts (inspect element, check `--font-inter` applies).

**Step 5: Commit**

```bash
git add tailwind.config.ts app/layout.tsx app/globals.css
git commit -m "feat: configure Tailwind design tokens and Google Fonts"
```

---

## Task 3: shadcn/ui Init & Core Components

**Files:**
- Create: `components.json`
- Create: `components/ui/` (auto-generated by shadcn)
- Create: `lib/utils.ts` (auto-generated by shadcn)

**Step 1: Init shadcn/ui**

```bash
npx shadcn@latest init
```

When prompted: style=default, base color=neutral, CSS variables=yes.

**Step 2: Add required components**

```bash
npx shadcn@latest add button card input tabs drawer dialog separator
```

**Step 3: Verify components installed**

```bash
ls components/ui/
```

Should show: `button.tsx`, `card.tsx`, `input.tsx`, `tabs.tsx`, `drawer.tsx`, `dialog.tsx`, `separator.tsx`.

**Step 4: Commit**

```bash
git add -A
git commit -m "feat: init shadcn/ui with core components"
```

---

## Task 4: Supabase Clients & Auth Middleware

**Files:**
- Create: `lib/supabase/client.ts`
- Create: `lib/supabase/server.ts`
- Create: `lib/supabase/middleware.ts`
- Create: `middleware.ts`
- Create: `app/auth/callback/route.ts`

**Step 1: Create browser client**

Create `lib/supabase/client.ts`:

```typescript
import { createBrowserClient } from "@supabase/ssr";

export function createClient() {
  return createBrowserClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!
  );
}
```

**Step 2: Create server client**

Create `lib/supabase/server.ts`:

```typescript
import { createServerClient } from "@supabase/ssr";
import { cookies } from "next/headers";

export async function createClient() {
  const cookieStore = await cookies();

  return createServerClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
    {
      cookies: {
        getAll() {
          return cookieStore.getAll();
        },
        setAll(cookiesToSet) {
          try {
            cookiesToSet.forEach(({ name, value, options }) =>
              cookieStore.set(name, value, options)
            );
          } catch {
            // Called from a Server Component — safe to ignore.
          }
        },
      },
    }
  );
}
```

**Step 3: Create middleware helper**

Create `lib/supabase/middleware.ts`:

```typescript
import { createServerClient } from "@supabase/ssr";
import { NextResponse, type NextRequest } from "next/server";

export async function updateSession(request: NextRequest) {
  let supabaseResponse = NextResponse.next({ request });

  const supabase = createServerClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
    {
      cookies: {
        getAll() {
          return request.cookies.getAll();
        },
        setAll(cookiesToSet) {
          cookiesToSet.forEach(({ name, value }) =>
            request.cookies.set(name, value)
          );
          supabaseResponse = NextResponse.next({ request });
          cookiesToSet.forEach(({ name, value, options }) =>
            supabaseResponse.cookies.set(name, value, options)
          );
        },
      },
    }
  );

  const {
    data: { user },
  } = await supabase.auth.getUser();

  // Not authenticated — redirect to login (allow /login and /auth/* through)
  if (
    !user &&
    !request.nextUrl.pathname.startsWith("/login") &&
    !request.nextUrl.pathname.startsWith("/auth")
  ) {
    const url = request.nextUrl.clone();
    url.pathname = "/login";
    return NextResponse.redirect(url);
  }

  // Authenticated user on /login — redirect to partner invite
  if (user && request.nextUrl.pathname === "/login") {
    const url = request.nextUrl.clone();
    url.pathname = "/partner-invite";
    return NextResponse.redirect(url);
  }

  return supabaseResponse;
}
```

**Step 4: Create root middleware**

Create `middleware.ts`:

```typescript
import { updateSession } from "@/lib/supabase/middleware";
import type { NextRequest } from "next/server";

export async function middleware(request: NextRequest) {
  return await updateSession(request);
}

export const config = {
  matcher: [
    "/((?!_next/static|_next/image|favicon.ico|manifest.json|icons/|.*\\.(?:svg|png|jpg|jpeg|gif|webp)$).*)",
  ],
};
```

**Step 5: Create OAuth callback route**

Create `app/auth/callback/route.ts`:

```typescript
import { NextResponse } from "next/server";
import { createClient } from "@/lib/supabase/server";

export async function GET(request: Request) {
  const { searchParams, origin } = new URL(request.url);
  const code = searchParams.get("code");
  let next = searchParams.get("next") ?? "/partner-invite";

  if (!next.startsWith("/")) {
    next = "/partner-invite";
  }

  if (code) {
    const supabase = await createClient();
    const { error } = await supabase.auth.exchangeCodeForSession(code);
    if (!error) {
      const forwardedHost = request.headers.get("x-forwarded-host");
      const isLocalEnv = process.env.NODE_ENV === "development";
      if (isLocalEnv) {
        return NextResponse.redirect(`${origin}${next}`);
      } else if (forwardedHost) {
        return NextResponse.redirect(`https://${forwardedHost}${next}`);
      } else {
        return NextResponse.redirect(`${origin}${next}`);
      }
    }
  }

  return NextResponse.redirect(`${origin}/login?error=auth`);
}
```

**Step 6: Verify middleware works**

```bash
npm run dev
```

Visit `http://localhost:3000/home` — should redirect to `/login` (no session). Visit `http://localhost:3000/login` — should render (no redirect loop).

**Step 7: Commit**

```bash
git add lib/supabase/ middleware.ts app/auth/
git commit -m "feat: add Supabase clients, auth middleware, OAuth callback"
```

---

## Task 5: Croatian Strings, Constants & Utilities

**Files:**
- Create: `lib/strings.ts`
- Create: `lib/constants.ts`
- Create: `lib/utils/dates.ts`
- Create: `lib/utils/share.ts`
- Create: `lib/utils/auth-errors.ts`

**Step 1: Create all Croatian strings**

Create `lib/strings.ts`:

```typescript
export const S = {
  // Tab bar
  home: "Početna",
  tasks: "Zadaci",
  faith: "Vjera",
  more: "Više",

  // Dashboard
  goodMorning: "Dobro jutro",
  goodAfternoon: "Dobar dan",
  goodEvening: "Dobra večer",
  myTasks: "Moji zadaci",
  remaining: "preostalo",
  doneToday: "Gotovo danas",
  prayerStreak: "Molitveni niz",
  thisWeek: "Ovaj tjedan",

  // Saint
  saintOfTheDay: "Svetac dana",
  saintOfTheDayLabel: "SVETAC DANA",
  readPrayer: "Čitaj molitvu →",
  readBioPrayer: "Čitaj životopis i molitvu →",
  prayedToday: "Izmoljeno",
  iPrayedToday: "Molio/la sam danas",
  prayedBlessing: "Izmoljeno — Bog te blagoslovio",
  feastDay: "Blagdan",
  feastDayLabel: "BLAGDAN",
  prayer: "Molitva",
  prayerLabel: "MOLITVA",
  swipeForTomorrow: "Povuci za sutrašnjeg sveca →",

  // Tasks
  all: "Svi",
  mine: "Moji",
  done: "Gotovo",
  overdue: "Zaostatak",
  newTask: "Novi zadatak",
  save: "Spremi",
  taskPlaceholder: "Što treba napraviti?",
  assignTo: "Dodijeli",
  me: "Ja",
  either: "Bilo tko",
  due: "Rok",
  noDate: "Bez roka",
  today: "Danas",
  tomorrow: "Sutra",
  nextWeek: "Sljedeći tjedan",
  priority: "Prioritet",
  priorityHigh: "Visok",
  priorityMedium: "Srednji",
  priorityLow: "Nizak",
  category: "Kategorija",
  categoryGeneral: "Općenito",
  categoryHousehold: "Kućanstvo",
  categoryErrands: "Obveze",
  categoryBills: "Računi",
  categoryShopping: "Kupovina",
  addNotes: "Dodaj bilješku...",
  discardTitle: "Odbaciti?",
  discardChanges: "Odbaci promjene",
  keepEditing: "Nastavi uređivanje",
  noTasks: "Nema zadataka",
  allDone: "Sve je gotovo!",

  // Faith
  whatToPrayFor: "Za što želite moliti?",
  searchPlaceholder: "npr. strpljivost, teška vremena, brak...",
  browsePrayers: "Pretraži molitve",
  prayButton: "Moli",
  ordinaryTime: "Vrijeme kroz godinu",
  advent: "Došašće",
  lent: "Korizma",
  easter: "Uskrs",
  christmas: "Božić",

  // Prayer categories
  catDailyLife: "Svakodnevica",
  catHardTimes: "Teška vremena",
  catMarriage: "Brak",
  catFamily: "Obitelj",
  catBySaint: "Po svecu",
  catNovenas: "Devetnice",
  catSeasonal: "Liturgijska doba",
  catHealing: "Ozdravljenje",
  catGratitude: "Zahvalnost",
  catWork: "Posao",

  // Auth errors
  authError: "Došlo je do greške. Pokušajte ponovno.",
  authInvalidCredentials: "Neispravna e-mail adresa ili lozinka.",
  authEmailNotConfirmed: "E-mail adresa nije potvrđena. Provjerite sandučić.",
  authUserAlreadyExists: "Korisnik s ovom e-mail adresom već postoji.",
  authWeakPassword: "Lozinka je preslaba. Koristite najmanje 6 znakova.",
  authTooManyRequests: "Previše pokušaja. Pričekajte i pokušajte ponovno.",
  networkError: "Nema internetske veze. Provjerite mrežu.",
  passwordResetSent: "Poveznica za obnovu lozinke poslana na e-mail.",
  signUpSuccess: "Račun stvoren! Provjerite e-mail za potvrdu, pa se prijavite.",
  authAppleSignInFailed: "Prijava putem Applea nije uspjela. Pokušajte ponovno.",
  fieldRequiredEmail: "Unesite e-mail adresu",
  fieldRequiredPassword: "Unesite lozinku",
  fieldRequiredName: "Unesite ime",

  // Auth form
  name: "Ime",
  signInWithApple: "Prijavi se s Appleom",
  appSubtitle: "Za parove u vjeri",
  signIn: "Prijavi se",
  createAccount: "Stvori račun",
  forgotPassword: "Zaboravljena lozinka?",
  orContinueWithEmail: "ili nastavi s e-mailom",
  email: "E-mail",
  password: "Lozinka",

  // Partner invite
  connectPartner: "Poveži se s partnerom",
  createNestSubtitle: "Stvori kod za par i podijeli ga",
  createNest: "Stvori naše gnijezdo",
  shareCode: "Podijeli kod",
  waitingForPartner: "Čekam partnera...",
  joinHere: "Imaš kod? Pridruži se ovdje",
  join: "Pridruži se",
  invalidCode: "Neispravni kod.",
  codeUsed: "Ovaj kod je već iskorišten.",
  shareMessage: "Pridruži mi se na Nesstu!",
  enterCode: "Unesi ovaj kod:",

  // Settings
  budgetExpenses: "Budžet i troškovi",
  groceryList: "Popis za kupovinu",
  mealPlanning: "Planiranje obroka",
  profileSettings: "Profil i postavke",
  comingSoon: "Uskoro",
  logOut: "Odjavi se",
  profileSetup: "Postavi profil",
  selectGender: "Odaberi spol",
  male: "Muški",
  female: "Ženski",
  yourInviteCode: "Tvoj kod za par",
  profileSaved: "Profil spremljen!",
  profile: "Profil",
  editProfile: "Uredi profil",
  gender: "Spol",
  logOutConfirm: "Jeste li sigurni da se želite odjaviti?",
  cancel: "Odustani",
  confirm: "Potvrdi",

  // Dynamic strings
  daysInRow: (n: number) => `${n} dana zaredom`,
  weekNumber: (n: number) => `${n}. tjedan`,
  loadingError: "Greška pri učitavanju.",
  prayedStatus: (isMale: boolean) =>
    isMale ? "Molio sam danas" : "Molila sam danas",
  partnerTasks: (partnerIsMale: boolean) =>
    partnerIsMale ? "Njegovi zadaci" : "Njezini zadaci",
  greeting: () => {
    const hour = new Date().getHours();
    if (hour < 12) return S.goodMorning;
    if (hour < 18) return S.goodAfternoon;
    return S.goodEvening;
  },
} as const;
```

**Step 2: Create constants**

Create `lib/constants.ts`:

```typescript
export const PRAYER_CATEGORIES = [
  { key: "daily_life", icon: "Sun" },
  { key: "hard_times", icon: "Heart" },
  { key: "marriage", icon: "Users" },
  { key: "family", icon: "Home" },
  { key: "by_saint", icon: "Church" },
  { key: "novenas", icon: "BookOpen" },
  { key: "seasonal", icon: "Calendar" },
  { key: "healing", icon: "Cross" },
  { key: "gratitude", icon: "HandHeart" },
  { key: "work", icon: "Briefcase" },
] as const;

export const CATEGORY_LABELS: Record<string, string> = {
  daily_life: "Svakodnevica",
  hard_times: "Teška vremena",
  marriage: "Brak",
  family: "Obitelj",
  by_saint: "Po svecu",
  novenas: "Devetnice",
  seasonal: "Liturgijska doba",
  healing: "Ozdravljenje",
  gratitude: "Zahvalnost",
  work: "Posao",
};

export const TASK_CATEGORIES = [
  "general",
  "household",
  "errands",
  "bills",
  "shopping",
] as const;

export const PRIORITY_ORDER: Record<string, number> = {
  high: 0,
  medium: 1,
  low: 2,
};
```

**Step 3: Create date utilities**

Create `lib/utils/dates.ts`:

```typescript
import { format } from "date-fns";
import { hr } from "date-fns/locale/hr";

export function formatCroatianDate(date: Date): string {
  return format(date, "EEEE, d. MMMM", { locale: hr });
}

export function formatCroatianShortDate(date: Date): string {
  return format(date, "d. MMM", { locale: hr });
}

export function formatFeastDate(month: number, day: number): string {
  const date = new Date(2024, month - 1, day);
  return format(date, "d. MMMM", { locale: hr });
}

export function isToday(date: Date): boolean {
  const now = new Date();
  return (
    date.getFullYear() === now.getFullYear() &&
    date.getMonth() === now.getMonth() &&
    date.getDate() === now.getDate()
  );
}

export function getWeekNumber(): number {
  const now = new Date();
  const jan1 = new Date(now.getFullYear(), 0, 1);
  return Math.floor((now.getTime() - jan1.getTime()) / (7 * 24 * 60 * 60 * 1000)) + 1;
}

export function todayDateString(): string {
  return format(new Date(), "yyyy-MM-dd");
}
```

**Step 4: Create auth error mapper**

Create `lib/utils/auth-errors.ts`:

```typescript
import { S } from "@/lib/strings";
import type { AuthError } from "@supabase/supabase-js";

export function mapAuthError(error: AuthError): string {
  const msg = error.message.toLowerCase();
  if (msg.includes("invalid login credentials") || msg.includes("invalid_credentials"))
    return S.authInvalidCredentials;
  if (msg.includes("email not confirmed")) return S.authEmailNotConfirmed;
  if (msg.includes("user already registered")) return S.authUserAlreadyExists;
  if (msg.includes("weak password") || msg.includes("password should be"))
    return S.authWeakPassword;
  if (msg.includes("rate limit") || msg.includes("too many requests"))
    return S.authTooManyRequests;
  if (msg.includes("network") || msg.includes("socketexception"))
    return S.networkError;
  return S.authError;
}
```

**Step 5: Create share utility**

Create `lib/utils/share.ts`:

```typescript
import { S } from "@/lib/strings";

export async function shareInviteCode(code: string): Promise<void> {
  const text = `${S.shareMessage}\n${S.enterCode} ${code}`;

  if (navigator.share) {
    await navigator.share({ text });
  } else {
    await navigator.clipboard.writeText(code);
  }
}
```

**Step 6: Commit**

```bash
git add lib/strings.ts lib/constants.ts lib/utils/
git commit -m "feat: add Croatian strings, constants, date/auth/share utilities"
```

---

## Task 6: Supabase Types & Query Providers

**Files:**
- Create: `lib/types.ts`
- Create: `lib/providers.tsx`

**Step 1: Create TypeScript types matching the DB schema**

Create `lib/types.ts`:

```typescript
export interface Profile {
  id: string;
  name: string | null;
  email: string | null;
  avatar_url: string | null;
  gender: "M" | "F" | null;
  couple_id: string | null;
  created_at: string | null;
}

export interface Couple {
  id: string;
  invite_code: string;
  partner1_id: string;
  partner2_id: string | null;
  created_at: string;
}

export interface Task {
  id: string;
  couple_id: string;
  title: string;
  description: string | null;
  assigned_to: string | null;
  created_by: string;
  due_date: string | null;
  priority: "high" | "medium" | "low";
  category: "general" | "household" | "errands" | "bills" | "shopping";
  is_completed: boolean;
  completed_at: string | null;
  completed_by: string | null;
  is_recurring: boolean;
  recurrence_rule: string | null;
  sort_order: number;
  created_at: string;
  updated_at: string;
}

export interface Saint {
  id: string;
  name: string;
  feast_month: number;
  feast_day: number;
  biography: string;
  patronage: string | null;
  prayer: string;
  image_url: string | null;
  liturgical_color: string;
}

export interface Prayer {
  id: string;
  title: string;
  body: string;
  category: string;
  intention_tags: string[];
  source: string | null;
  saint_id: string | null;
  is_traditional: boolean;
  created_at: string;
}

export interface PrayerCompletion {
  id: string;
  user_id: string;
  couple_id: string;
  prayer_type: string;
  prayer_ref: string;
  completed_at: string;
}

// Computed helpers
export function isMale(profile: Profile): boolean {
  return profile.gender === "M";
}

export function isTaskOverdue(task: Task): boolean {
  if (task.is_completed || !task.due_date) return false;
  return new Date(task.due_date) < new Date(new Date().toISOString().split("T")[0]);
}

export function isTaskDueToday(task: Task): boolean {
  if (!task.due_date) return false;
  return task.due_date === new Date().toISOString().split("T")[0];
}
```

**Step 2: Create providers wrapper (TanStack Query + Toaster)**

Create `lib/providers.tsx`:

```tsx
"use client";

import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { useState } from "react";
import { Toaster } from "sonner";

export function Providers({ children }: { children: React.ReactNode }) {
  const [queryClient] = useState(
    () =>
      new QueryClient({
        defaultOptions: {
          queries: {
            staleTime: 60 * 1000,
            retry: 1,
          },
        },
      })
  );

  return (
    <QueryClientProvider client={queryClient}>
      {children}
      <Toaster position="top-center" richColors />
    </QueryClientProvider>
  );
}
```

**Step 3: Wire providers into root layout**

Update `app/layout.tsx` — wrap `{children}` with `<Providers>`:

```tsx
import { Providers } from "@/lib/providers";

// ... existing code ...

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="hr" className={`${inter.variable} ${lora.variable} ${playfair.variable}`}>
      <body className="bg-bg font-sans text-brand antialiased">
        <Providers>{children}</Providers>
      </body>
    </html>
  );
}
```

**Step 4: Commit**

```bash
git add lib/types.ts lib/providers.tsx app/layout.tsx
git commit -m "feat: add DB types, TanStack Query + Toaster providers"
```

---

## Task 7: PWA Manifest & next-pwa Config

**Files:**
- Create: `public/manifest.json`
- Modify: `next.config.ts`

**Step 1: Create PWA manifest**

Create `public/manifest.json`:

```json
{
  "name": "Nesst",
  "short_name": "Nesst",
  "description": "Za parove u vjeri",
  "lang": "hr",
  "start_url": "/",
  "display": "standalone",
  "background_color": "#F8F9FA",
  "theme_color": "#1A1A2E",
  "icons": [
    {
      "src": "/icons/icon-192.png",
      "sizes": "192x192",
      "type": "image/png"
    },
    {
      "src": "/icons/icon-512.png",
      "sizes": "512x512",
      "type": "image/png"
    }
  ]
}
```

**Step 2: Create placeholder icons**

```bash
mkdir -p public/icons
```

(Placeholder — generate real icons later. For now, the manifest is in place.)

**Step 3: Configure next-pwa**

Update `next.config.ts`:

```typescript
import type { NextConfig } from "next";
import withPWAInit from "@ducanh2912/next-pwa";

const withPWA = withPWAInit({
  dest: "public",
  disable: process.env.NODE_ENV === "development",
});

const nextConfig: NextConfig = {};

export default withPWA(nextConfig);
```

**Step 4: Add PWA build artifacts to .gitignore**

Append to `.gitignore`:

```
# PWA
public/sw.js
public/workbox-*.js
public/swe-worker-*.js
```

**Step 5: Commit**

```bash
git add public/manifest.json next.config.ts .gitignore
git commit -m "feat: add PWA manifest and next-pwa configuration"
```

---

## Task 8: Auth Hooks — useAuth & useCouple

**Files:**
- Create: `lib/hooks/use-auth.ts`
- Create: `lib/hooks/use-couple.ts`

**Step 1: Create useAuth hook**

Create `lib/hooks/use-auth.ts`:

```typescript
"use client";

import { useEffect, useState, useCallback } from "react";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import { createClient } from "@/lib/supabase/client";
import { mapAuthError } from "@/lib/utils/auth-errors";
import type { Profile } from "@/lib/types";
import type { User } from "@supabase/supabase-js";

export function useAuth() {
  const supabase = createClient();
  const queryClient = useQueryClient();
  const [user, setUser] = useState<User | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    supabase.auth.getUser().then(({ data }) => {
      setUser(data.user);
      setLoading(false);
    });

    const {
      data: { subscription },
    } = supabase.auth.onAuthStateChange((_event, session) => {
      setUser(session?.user ?? null);
      if (session?.user) {
        queryClient.invalidateQueries({ queryKey: ["auth", "profile"] });
      }
    });

    return () => subscription.unsubscribe();
  }, [supabase, queryClient]);

  const profile = useQuery<Profile | null>({
    queryKey: ["auth", "profile"],
    queryFn: async () => {
      if (!user) return null;
      const { data } = await supabase
        .from("profiles")
        .select("*")
        .eq("id", user.id)
        .single();
      return data;
    },
    enabled: !!user,
  });

  const signInWithEmail = useCallback(
    async (email: string, password: string) => {
      setError(null);
      const { error } = await supabase.auth.signInWithPassword({ email, password });
      if (error) setError(mapAuthError(error));
      return !error;
    },
    [supabase]
  );

  const signUpWithEmail = useCallback(
    async (email: string, password: string, name: string) => {
      setError(null);
      const { error } = await supabase.auth.signUp({
        email,
        password,
        options: { data: { full_name: name } },
      });
      if (error) setError(mapAuthError(error));
      return !error;
    },
    [supabase]
  );

  const signInWithApple = useCallback(async () => {
    setError(null);
    const { error } = await supabase.auth.signInWithOAuth({
      provider: "apple",
      options: {
        redirectTo: `${window.location.origin}/auth/callback`,
      },
    });
    if (error) setError(mapAuthError(error));
  }, [supabase]);

  const signOut = useCallback(async () => {
    await supabase.auth.signOut();
    queryClient.clear();
  }, [supabase, queryClient]);

  const resetPassword = useCallback(
    async (email: string) => {
      setError(null);
      const { error } = await supabase.auth.resetPasswordForEmail(email);
      if (error) setError(mapAuthError(error));
      return !error;
    },
    [supabase]
  );

  return {
    user,
    profile: profile.data ?? null,
    profileLoading: profile.isPending,
    loading,
    error,
    setError,
    signInWithEmail,
    signUpWithEmail,
    signInWithApple,
    signOut,
    resetPassword,
  };
}
```

**Step 2: Create useCouple hook**

Create `lib/hooks/use-couple.ts`:

```typescript
"use client";

import { useCallback, useEffect, useState } from "react";
import { useQueryClient } from "@tanstack/react-query";
import { createClient } from "@/lib/supabase/client";
import { S } from "@/lib/strings";

function generateInviteCode(): string {
  const chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
  let code = "";
  for (let i = 0; i < 6; i++) {
    code += chars[Math.floor(Math.random() * chars.length)];
  }
  return code;
}

export function useCouple(userId: string | undefined) {
  const supabase = createClient();
  const queryClient = useQueryClient();
  const [partnerJoined, setPartnerJoined] = useState(false);

  const createCouple = useCallback(async () => {
    if (!userId) return null;
    const code = generateInviteCode();
    const { data, error } = await supabase
      .from("couples")
      .insert({ invite_code: code, partner1_id: userId })
      .select()
      .single();
    if (error) throw error;

    await supabase
      .from("profiles")
      .update({ couple_id: data.id })
      .eq("id", userId);

    queryClient.invalidateQueries({ queryKey: ["auth", "profile"] });
    return data;
  }, [supabase, userId, queryClient]);

  const joinCouple = useCallback(
    async (code: string) => {
      if (!userId) return;
      const { error } = await supabase.rpc("join_couple", {
        p_invite_code: code.toUpperCase(),
        p_user_id: userId,
      });
      if (error) {
        if (error.message.includes("already") || error.code === "23505") {
          throw new Error(S.codeUsed);
        }
        throw new Error(S.invalidCode);
      }
      queryClient.invalidateQueries({ queryKey: ["auth", "profile"] });
    },
    [supabase, userId, queryClient]
  );

  const updateProfile = useCallback(
    async (name: string, gender: "M" | "F") => {
      if (!userId) return;
      await supabase
        .from("profiles")
        .update({ name, gender })
        .eq("id", userId);
      queryClient.invalidateQueries({ queryKey: ["auth", "profile"] });
    },
    [supabase, userId, queryClient]
  );

  // Realtime listener for partner joining
  const watchForPartner = useCallback(
    (coupleId: string) => {
      const channel = supabase
        .channel(`couple-${coupleId}`)
        .on(
          "postgres_changes",
          {
            event: "UPDATE",
            schema: "public",
            table: "couples",
            filter: `id=eq.${coupleId}`,
          },
          (payload) => {
            if (payload.new.partner2_id) {
              setPartnerJoined(true);
            }
          }
        )
        .subscribe();

      return () => {
        supabase.removeChannel(channel);
      };
    },
    [supabase]
  );

  return {
    createCouple,
    joinCouple,
    updateProfile,
    watchForPartner,
    partnerJoined,
  };
}
```

**Step 3: Commit**

```bash
git add lib/hooks/use-auth.ts lib/hooks/use-couple.ts
git commit -m "feat: add useAuth and useCouple hooks with realtime partner detection"
```

---

## Task 9: Login Screen

**Files:**
- Create: `app/(auth)/login/page.tsx`
- Create: `app/(auth)/layout.tsx`

**Step 1: Create auth layout (minimal, no tabs)**

Create `app/(auth)/layout.tsx`:

```tsx
export default function AuthLayout({ children }: { children: React.ReactNode }) {
  return <div className="min-h-dvh bg-faith-bg">{children}</div>;
}
```

**Step 2: Create login screen**

Create `app/(auth)/login/page.tsx`:

```tsx
"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { useAuth } from "@/lib/hooks/use-auth";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { S } from "@/lib/strings";
import { toast } from "sonner";

export default function LoginPage() {
  const router = useRouter();
  const { signInWithEmail, signUpWithEmail, signInWithApple, resetPassword, error, setError } =
    useAuth();
  const [isSignUp, setIsSignUp] = useState(false);
  const [name, setName] = useState("");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [loading, setLoading] = useState(false);

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    setLoading(true);
    setError(null);

    if (isSignUp) {
      if (!name.trim()) { setError(S.fieldRequiredName); setLoading(false); return; }
      if (!email.trim()) { setError(S.fieldRequiredEmail); setLoading(false); return; }
      if (!password.trim()) { setError(S.fieldRequiredPassword); setLoading(false); return; }
      const ok = await signUpWithEmail(email, password, name);
      if (ok) {
        toast.success(S.signUpSuccess);
        setIsSignUp(false);
        setPassword("");
      }
    } else {
      if (!email.trim()) { setError(S.fieldRequiredEmail); setLoading(false); return; }
      if (!password.trim()) { setError(S.fieldRequiredPassword); setLoading(false); return; }
      const ok = await signInWithEmail(email, password);
      if (ok) router.push("/partner-invite");
    }

    setLoading(false);
  }

  async function handleForgotPassword() {
    if (!email.trim()) {
      setError(S.fieldRequiredEmail);
      return;
    }
    const ok = await resetPassword(email);
    if (ok) toast.success(S.passwordResetSent);
  }

  return (
    <div className="flex min-h-dvh flex-col items-center justify-center px-base">
      <div className="w-full max-w-sm space-y-xl">
        {/* Logo */}
        <div className="text-center">
          <h1 className="font-display text-[40px] font-bold text-brand">Nesst</h1>
          <p className="faith-patronage">{S.appSubtitle}</p>
        </div>

        {/* Apple Sign In */}
        <Button
          onClick={signInWithApple}
          className="w-full h-[52px] bg-black text-white hover:bg-black/90 rounded-[10px] text-base font-medium"
        >
          {S.signInWithApple}
        </Button>

        {/* Divider */}
        <div className="flex items-center gap-md">
          <div className="h-px flex-1 bg-gray-light" />
          <span className="text-sm text-gray">{S.orContinueWithEmail}</span>
          <div className="h-px flex-1 bg-gray-light" />
        </div>

        {/* Email Form */}
        <form onSubmit={handleSubmit} className="space-y-md">
          {isSignUp && (
            <Input
              placeholder={S.name}
              value={name}
              onChange={(e) => setName(e.target.value)}
              autoComplete="name"
            />
          )}
          <Input
            type="email"
            placeholder={S.email}
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            autoComplete="email"
          />
          <div className="relative">
            <Input
              type={showPassword ? "text" : "password"}
              placeholder={S.password}
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              autoComplete={isSignUp ? "new-password" : "current-password"}
            />
            <button
              type="button"
              onClick={() => setShowPassword(!showPassword)}
              className="absolute right-3 top-1/2 -translate-y-1/2 text-gray text-sm"
            >
              {showPassword ? "🙈" : "👁"}
            </button>
          </div>

          {error && (
            <p className="text-sm text-pulse text-center">{error}</p>
          )}

          <Button type="submit" disabled={loading} className="w-full bg-accent hover:bg-accent/90 rounded-button">
            {isSignUp ? S.createAccount : S.signIn}
          </Button>
        </form>

        {/* Footer links */}
        <div className="flex flex-col items-center gap-sm text-sm">
          {!isSignUp && (
            <button
              type="button"
              onClick={handleForgotPassword}
              className="text-accent"
            >
              {S.forgotPassword}
            </button>
          )}
          <button
            type="button"
            onClick={() => { setIsSignUp(!isSignUp); setError(null); }}
            className="text-accent font-medium"
          >
            {isSignUp ? S.signIn : S.createAccount}
          </button>
        </div>
      </div>
    </div>
  );
}
```

**Step 3: Verify login renders**

```bash
npm run dev
```

Visit `http://localhost:3000/login` — should show the login form with Croatian text.

**Step 4: Commit**

```bash
git add app/\(auth\)/
git commit -m "feat: add login screen with Apple OAuth and email auth"
```

---

## Task 10: Partner Invite Screen

**Files:**
- Create: `app/(auth)/partner-invite/page.tsx`
- Create: `components/app/gender-chip.tsx`

**Step 1: Create GenderChip component**

Create `components/app/gender-chip.tsx`:

```tsx
"use client";

import { cn } from "@/lib/utils";

interface GenderChipProps {
  label: string;
  selected: boolean;
  color: string;
  onSelect: () => void;
}

export function GenderChip({ label, selected, color, onSelect }: GenderChipProps) {
  return (
    <button
      type="button"
      onClick={onSelect}
      className={cn(
        "rounded-full px-xl py-sm text-sm font-medium transition-all duration-200 border-2",
        selected
          ? "text-white"
          : "bg-white text-brand border-gray-light"
      )}
      style={selected ? { backgroundColor: color, borderColor: color } : undefined}
    >
      {label}
    </button>
  );
}
```

**Step 2: Create partner invite screen**

Create `app/(auth)/partner-invite/page.tsx`:

```tsx
"use client";

import { useState, useEffect, useCallback } from "react";
import { useRouter } from "next/navigation";
import { useAuth } from "@/lib/hooks/use-auth";
import { useCouple } from "@/lib/hooks/use-couple";
import { GenderChip } from "@/components/app/gender-chip";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { S } from "@/lib/strings";
import { shareInviteCode } from "@/lib/utils/share";
import { toast } from "sonner";
import type { Couple } from "@/lib/types";

type Step = "initial" | "created" | "joining" | "profileSetup";

export default function PartnerInvitePage() {
  const router = useRouter();
  const { user, profile, profileLoading } = useAuth();
  const { createCouple, joinCouple, updateProfile, watchForPartner, partnerJoined } =
    useCouple(user?.id);

  const [step, setStep] = useState<Step>("initial");
  const [couple, setCouple] = useState<Couple | null>(null);
  const [joinCode, setJoinCode] = useState("");
  const [name, setName] = useState("");
  const [gender, setGender] = useState<"M" | "F" | null>(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  // Auto-redirect if profile is complete
  useEffect(() => {
    if (profile && profile.couple_id && profile.name && profile.gender) {
      router.push("/home");
    }
  }, [profile, router]);

  // Pre-fill name from profile
  useEffect(() => {
    if (profile?.name) setName(profile.name);
    if (profile?.gender) setGender(profile.gender);
  }, [profile]);

  // Watch for partner joining
  useEffect(() => {
    if (couple?.id && step === "created") {
      const cleanup = watchForPartner(couple.id);
      return cleanup;
    }
  }, [couple, step, watchForPartner]);

  // Partner joined — advance to profile setup
  useEffect(() => {
    if (partnerJoined && step === "created") {
      setStep("profileSetup");
    }
  }, [partnerJoined, step]);

  async function handleCreate() {
    setLoading(true);
    const data = await createCouple();
    if (data) {
      setCouple(data);
      setStep("created");
    }
    setLoading(false);
  }

  async function handleJoin() {
    setLoading(true);
    setError(null);
    try {
      await joinCouple(joinCode);
      setStep("profileSetup");
    } catch (e) {
      setError(e instanceof Error ? e.message : S.invalidCode);
    }
    setLoading(false);
  }

  async function handleProfileSave() {
    if (!name.trim() || !gender) return;
    setLoading(true);
    await updateProfile(name.trim(), gender);
    toast.success(S.profileSaved);
    setLoading(false);
    router.push("/home");
  }

  if (profileLoading) {
    return (
      <div className="flex min-h-dvh items-center justify-center">
        <div className="h-8 w-8 animate-spin rounded-full border-2 border-accent border-t-transparent" />
      </div>
    );
  }

  // If user already has couple but no name/gender, go straight to profile setup
  if (profile?.couple_id && (!profile.name || !profile.gender) && step === "initial") {
    return renderProfileSetup();
  }

  return (
    <div className="flex min-h-dvh flex-col items-center justify-center px-base">
      <div className="w-full max-w-sm space-y-xl">
        <div className="text-center">
          <h1 className="font-display text-[28px] font-bold text-brand">{S.connectPartner}</h1>
          <p className="mt-sm text-sm text-gray">{S.createNestSubtitle}</p>
        </div>

        {step === "initial" && (
          <div className="space-y-md">
            <Button onClick={handleCreate} disabled={loading} className="w-full bg-accent hover:bg-accent/90 rounded-button">
              {S.createNest}
            </Button>
            <Button
              variant="outline"
              onClick={() => setStep("joining")}
              className="w-full rounded-button"
            >
              {S.joinHere}
            </Button>
          </div>
        )}

        {step === "created" && couple && (
          <div className="space-y-lg text-center">
            <p className="faith-label">{S.yourInviteCode}</p>
            <p className="font-mono text-[28px] font-bold tracking-[4px] text-brand">
              {couple.invite_code}
            </p>
            <Button onClick={() => shareInviteCode(couple.invite_code)} className="bg-accent hover:bg-accent/90 rounded-button">
              {S.shareCode}
            </Button>
            <div className="flex items-center justify-center gap-sm">
              <div className="h-4 w-4 animate-spin rounded-full border-2 border-accent border-t-transparent" />
              <span className="text-sm text-gray">{S.waitingForPartner}</span>
            </div>
          </div>
        )}

        {step === "joining" && (
          <div className="space-y-md">
            <Input
              placeholder="ABC123"
              value={joinCode}
              onChange={(e) => setJoinCode(e.target.value.toUpperCase())}
              maxLength={6}
              className="text-center font-mono text-xl tracking-[4px] uppercase"
            />
            {error && <p className="text-sm text-pulse text-center">{error}</p>}
            <Button
              onClick={handleJoin}
              disabled={loading || joinCode.length < 6}
              className="w-full bg-accent hover:bg-accent/90 rounded-button"
            >
              {S.join}
            </Button>
            <Button variant="ghost" onClick={() => { setStep("initial"); setError(null); }} className="w-full">
              ←
            </Button>
          </div>
        )}

        {step === "profileSetup" && renderProfileSetup()}
      </div>
    </div>
  );

  function renderProfileSetup() {
    return (
      <div className="flex min-h-dvh flex-col items-center justify-center px-base">
        <div className="w-full max-w-sm space-y-xl">
          <h2 className="text-center text-xl font-bold text-brand">{S.profileSetup}</h2>

          <Input
            placeholder={S.name}
            value={name}
            onChange={(e) => setName(e.target.value)}
            autoComplete="name"
          />

          <div className="space-y-sm">
            <p className="text-sm font-medium text-gray">{S.selectGender}</p>
            <div className="flex gap-md">
              <GenderChip label={S.male} selected={gender === "M"} color="#5B8DEF" onSelect={() => setGender("M")} />
              <GenderChip label={S.female} selected={gender === "F"} color="#E991B6" onSelect={() => setGender("F")} />
            </div>
          </div>

          <Button
            onClick={handleProfileSave}
            disabled={loading || !name.trim() || !gender}
            className="w-full bg-accent hover:bg-accent/90 rounded-button"
          >
            {S.save}
          </Button>
        </div>
      </div>
    );
  }
}
```

**Step 3: Verify partner invite flow**

```bash
npm run dev
```

Log in, should redirect to `/partner-invite`. Verify all 4 steps render.

**Step 4: Commit**

```bash
git add components/app/gender-chip.tsx app/\(auth\)/partner-invite/
git commit -m "feat: add partner invite screen with 4-step flow and realtime"
```

---

## Task 11: App Shell — Tab Bar Layout

**Files:**
- Create: `app/(app)/layout.tsx`
- Create: `components/app/tab-bar.tsx`
- Create: `app/(app)/home/page.tsx` (placeholder)
- Create: `app/(app)/tasks/page.tsx` (placeholder)
- Create: `app/(app)/faith/page.tsx` (placeholder)
- Create: `app/(app)/more/page.tsx` (placeholder)

**Step 1: Create tab bar component**

Create `components/app/tab-bar.tsx`:

```tsx
"use client";

import { usePathname } from "next/navigation";
import Link from "next/link";
import { Home, CheckCircle, Church, MoreHorizontal } from "lucide-react";
import { S } from "@/lib/strings";
import { cn } from "@/lib/utils";

const tabs = [
  { href: "/home", icon: Home, label: S.home },
  { href: "/tasks", icon: CheckCircle, label: S.tasks },
  { href: "/faith", icon: Church, label: S.faith, useFaithGold: true },
  { href: "/more", icon: MoreHorizontal, label: S.more },
];

export function TabBar() {
  const pathname = usePathname();

  return (
    <nav className="fixed bottom-0 left-0 right-0 z-50 border-t border-gray-divider bg-white/95 backdrop-blur-sm">
      <div className="mx-auto flex h-14 max-w-lg items-center justify-around">
        {tabs.map(({ href, icon: Icon, label, useFaithGold }) => {
          const isActive = pathname.startsWith(href);
          const activeColor = useFaithGold && isActive ? "text-faith-gold" : "text-accent";

          return (
            <Link
              key={href}
              href={href}
              className={cn(
                "flex w-16 flex-col items-center gap-0.5",
                isActive ? activeColor : "text-gray/40"
              )}
            >
              <Icon size={24} />
              <span className={cn("text-[10px]", isActive && "font-semibold")}>
                {label}
              </span>
            </Link>
          );
        })}
      </div>
      {/* Safe area padding for PWA standalone mode */}
      <div className="h-[env(safe-area-inset-bottom)]" />
    </nav>
  );
}
```

**Step 2: Create app shell layout**

Create `app/(app)/layout.tsx`:

```tsx
import { TabBar } from "@/components/app/tab-bar";

export default function AppLayout({ children }: { children: React.ReactNode }) {
  return (
    <div className="min-h-dvh bg-bg pb-[calc(56px+env(safe-area-inset-bottom))]">
      {children}
      <TabBar />
    </div>
  );
}
```

**Step 3: Create placeholder pages**

Create `app/(app)/home/page.tsx`:

```tsx
export default function HomePage() {
  return <div className="p-base"><h1 className="text-xl font-bold">Početna</h1></div>;
}
```

Create `app/(app)/tasks/page.tsx`:

```tsx
export default function TasksPage() {
  return <div className="p-base"><h1 className="text-xl font-bold">Zadaci</h1></div>;
}
```

Create `app/(app)/faith/page.tsx`:

```tsx
export default function FaithPage() {
  return <div className="p-base"><h1 className="text-xl font-bold">Vjera</h1></div>;
}
```

Create `app/(app)/more/page.tsx`:

```tsx
export default function MorePage() {
  return <div className="p-base"><h1 className="text-xl font-bold">Više</h1></div>;
}
```

**Step 4: Delete the default app/page.tsx**

Remove the default Next.js landing page so `/` redirects via middleware to `/login` or `/home`.

**Step 5: Create root redirect**

Replace `app/page.tsx`:

```tsx
import { redirect } from "next/navigation";

export default function RootPage() {
  redirect("/home");
}
```

**Step 6: Verify tab navigation works**

```bash
npm run dev
```

Log in → partner invite → (complete setup) → `/home` with bottom tabs.

**Step 7: Commit**

```bash
git add app/\(app\)/ components/app/tab-bar.tsx app/page.tsx
git commit -m "feat: add app shell with bottom tab navigation"
```

---

## Task 12: Data Hooks — useTasks, useSaint, usePrayers, usePrayerStreak, usePray

**Files:**
- Create: `lib/hooks/use-tasks.ts`
- Create: `lib/hooks/use-saint.ts`
- Create: `lib/hooks/use-prayers.ts`
- Create: `lib/hooks/use-prayer-streak.ts`
- Create: `lib/hooks/use-pray.ts`

**Step 1: Create useTasks hook**

Create `lib/hooks/use-tasks.ts`:

```typescript
"use client";

import { useEffect, useMemo, useState } from "react";
import { useQuery, useMutation, useQueryClient } from "@tanstack/react-query";
import { createClient } from "@/lib/supabase/client";
import { PRIORITY_ORDER } from "@/lib/constants";
import { todayDateString } from "@/lib/utils/dates";
import type { Task } from "@/lib/types";

export type TaskSegment = "today" | "all" | "mine" | "done";

export function useTasks(coupleId: string | null, userId: string | null) {
  const supabase = createClient();
  const queryClient = useQueryClient();
  const [segment, setSegment] = useState<TaskSegment>("today");

  // All couple tasks
  const allTasks = useQuery<Task[]>({
    queryKey: ["tasks", coupleId],
    queryFn: async () => {
      if (!coupleId) return [];
      const { data } = await supabase
        .from("tasks")
        .select("*")
        .eq("couple_id", coupleId);
      return (data ?? []) as Task[];
    },
    enabled: !!coupleId,
  });

  // Realtime subscription
  useEffect(() => {
    if (!coupleId) return;
    const channel = supabase
      .channel("tasks-realtime")
      .on(
        "postgres_changes",
        { event: "*", schema: "public", table: "tasks", filter: `couple_id=eq.${coupleId}` },
        () => queryClient.invalidateQueries({ queryKey: ["tasks", coupleId] })
      )
      .subscribe();
    return () => { supabase.removeChannel(channel); };
  }, [coupleId, supabase, queryClient]);

  // Filtered + sorted tasks
  const filteredTasks = useMemo(() => {
    const tasks = allTasks.data ?? [];
    const today = todayDateString();

    const filtered = tasks.filter((t) => {
      switch (segment) {
        case "today":
          return !t.is_completed && (
            (t.due_date && t.due_date <= today) ||
            (!t.due_date && t.created_at.startsWith(today))
          );
        case "all":
          return !t.is_completed;
        case "mine":
          return !t.is_completed && t.assigned_to === userId;
        case "done":
          return t.is_completed;
      }
    });

    return filtered.sort((a, b) => {
      const pa = PRIORITY_ORDER[a.priority] ?? 1;
      const pb = PRIORITY_ORDER[b.priority] ?? 1;
      if (pa !== pb) return pa - pb;
      if (a.due_date && b.due_date) return a.due_date.localeCompare(b.due_date);
      if (a.due_date) return -1;
      if (b.due_date) return 1;
      return 0;
    });
  }, [allTasks.data, segment, userId]);

  // My tasks today (for dashboard)
  const myTasksToday = useMemo(() => {
    const tasks = allTasks.data ?? [];
    const today = todayDateString();
    return tasks
      .filter((t) => !t.is_completed && t.assigned_to === userId && t.due_date && t.due_date <= today)
      .slice(0, 4);
  }, [allTasks.data, userId]);

  // Partner tasks today (for dashboard)
  const partnerTasksToday = useMemo(() => {
    const tasks = allTasks.data ?? [];
    const today = todayDateString();
    return tasks
      .filter((t) => !t.is_completed && t.assigned_to && t.assigned_to !== userId && t.due_date && t.due_date <= today)
      .slice(0, 3);
  }, [allTasks.data, userId]);

  // Completed today count
  const completedTodayCount = useQuery<number>({
    queryKey: ["tasks", coupleId, "completed"],
    queryFn: async () => {
      if (!coupleId) return 0;
      const { count } = await supabase
        .from("tasks")
        .select("id", { count: "exact", head: true })
        .eq("couple_id", coupleId)
        .eq("is_completed", true)
        .gte("completed_at", todayDateString());
      return count ?? 0;
    },
    enabled: !!coupleId,
  });

  // Mutations
  const createTask = useMutation({
    mutationFn: async (task: Partial<Task>) => {
      const { error } = await supabase.from("tasks").insert(task);
      if (error) throw error;
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["tasks", coupleId] });
    },
  });

  const toggleComplete = useMutation({
    mutationFn: async ({ taskId, completing }: { taskId: string; completing: boolean }) => {
      await supabase
        .from("tasks")
        .update({
          is_completed: completing,
          completed_at: completing ? new Date().toISOString() : null,
          completed_by: completing ? userId : null,
        })
        .eq("id", taskId);
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["tasks", coupleId] });
    },
  });

  const deleteTask = useMutation({
    mutationFn: async (taskId: string) => {
      await supabase.from("tasks").delete().eq("id", taskId);
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["tasks", coupleId] });
    },
  });

  return {
    tasks: filteredTasks,
    myTasksToday,
    partnerTasksToday,
    completedTodayCount: completedTodayCount.data ?? 0,
    isLoading: allTasks.isPending,
    segment,
    setSegment,
    createTask,
    toggleComplete,
    deleteTask,
  };
}
```

**Step 2: Create useSaint hook**

Create `lib/hooks/use-saint.ts`:

```typescript
"use client";

import { useQuery } from "@tanstack/react-query";
import { createClient } from "@/lib/supabase/client";
import type { Saint } from "@/lib/types";

export function useSaint() {
  const supabase = createClient();
  const now = new Date();

  return useQuery<Saint | null>({
    queryKey: ["saint", `${now.getMonth() + 1}-${now.getDate()}`],
    queryFn: async () => {
      const { data } = await supabase
        .from("saints")
        .select("*")
        .eq("feast_month", now.getMonth() + 1)
        .eq("feast_day", now.getDate())
        .maybeSingle();
      return data as Saint | null;
    },
  });
}
```

**Step 3: Create usePrayers hook**

Create `lib/hooks/use-prayers.ts`:

```typescript
"use client";

import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { createClient } from "@/lib/supabase/client";
import type { Prayer } from "@/lib/types";

export function usePrayersByCategory(category: string) {
  const supabase = createClient();

  return useQuery<Prayer[]>({
    queryKey: ["prayers", category],
    queryFn: async () => {
      const { data } = await supabase
        .from("prayers")
        .select("*")
        .eq("category", category)
        .order("title");
      return (data ?? []) as Prayer[];
    },
  });
}

export function usePrayerSearch() {
  const supabase = createClient();
  const [query, setQuery] = useState("");

  const results = useQuery<Prayer[]>({
    queryKey: ["prayers", "search", query],
    queryFn: async () => {
      if (!query.trim()) return [];
      const { data } = await supabase
        .from("prayers")
        .select("*")
        .ilike("title", `%${query}%`)
        .limit(20);
      return (data ?? []) as Prayer[];
    },
    enabled: query.trim().length > 0,
  });

  return { query, setQuery, results: results.data ?? [], isSearching: results.isPending };
}

export function usePrayerById(id: string | null) {
  const supabase = createClient();

  return useQuery<Prayer | null>({
    queryKey: ["prayer", id],
    queryFn: async () => {
      if (!id) return null;
      const { data } = await supabase
        .from("prayers")
        .select("*")
        .eq("id", id)
        .maybeSingle();
      return data as Prayer | null;
    },
    enabled: !!id,
  });
}
```

**Step 4: Create usePrayerStreak hook**

Create `lib/hooks/use-prayer-streak.ts`:

```typescript
"use client";

import { useEffect } from "react";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import { createClient } from "@/lib/supabase/client";
import { todayDateString } from "@/lib/utils/dates";

export function usePrayerStreak(userId: string | null) {
  const supabase = createClient();

  return useQuery<number>({
    queryKey: ["prayer-streak", userId],
    queryFn: async () => {
      if (!userId) return 0;
      const { data } = await supabase.rpc("get_prayer_streak", { p_user_id: userId });
      return (data as number) ?? 0;
    },
    enabled: !!userId,
  });
}

export function useCouplePrayerDays(coupleId: string | null) {
  const supabase = createClient();

  return useQuery<number>({
    queryKey: ["couple-prayer-days", coupleId],
    queryFn: async () => {
      if (!coupleId) return 0;
      const { data } = await supabase.rpc("get_couple_prayer_days_this_week", {
        p_couple_id: coupleId,
      });
      return (data as number) ?? 0;
    },
    enabled: !!coupleId,
  });
}

export function useHasPrayedToday(userId: string | null) {
  const supabase = createClient();
  const queryClient = useQueryClient();
  const today = todayDateString();

  const query = useQuery<boolean>({
    queryKey: ["prayed-today", userId, today],
    queryFn: async () => {
      if (!userId) return false;
      const { count } = await supabase
        .from("prayer_completions")
        .select("id", { count: "exact", head: true })
        .eq("user_id", userId)
        .eq("prayer_type", "saint")
        .gte("completed_at", today);
      return (count ?? 0) > 0;
    },
    enabled: !!userId,
  });

  // Realtime subscription
  useEffect(() => {
    if (!userId) return;
    const channel = supabase
      .channel("prayer-completions-realtime")
      .on(
        "postgres_changes",
        { event: "INSERT", schema: "public", table: "prayer_completions", filter: `user_id=eq.${userId}` },
        () => {
          queryClient.invalidateQueries({ queryKey: ["prayed-today", userId] });
          queryClient.invalidateQueries({ queryKey: ["prayer-streak", userId] });
        }
      )
      .subscribe();
    return () => { supabase.removeChannel(channel); };
  }, [userId, supabase, queryClient]);

  return query;
}
```

**Step 5: Create usePray hook**

Create `lib/hooks/use-pray.ts`:

```typescript
"use client";

import { useMutation, useQueryClient } from "@tanstack/react-query";
import { createClient } from "@/lib/supabase/client";

export function usePray(userId: string | null, coupleId: string | null) {
  const supabase = createClient();
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: async () => {
      if (!userId || !coupleId) return;
      await supabase.from("prayer_completions").insert({
        user_id: userId,
        couple_id: coupleId,
        prayer_type: "saint",
        prayer_ref: "saint_of_the_day",
      });
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["prayed-today", userId] });
      queryClient.invalidateQueries({ queryKey: ["prayer-streak", userId] });
      queryClient.invalidateQueries({ queryKey: ["couple-prayer-days", coupleId] });
    },
  });
}
```

**Step 6: Commit**

```bash
git add lib/hooks/
git commit -m "feat: add data hooks — tasks, saint, prayers, streak, pray"
```

---

## Task 13: Dashboard Screen with All Widgets

**Files:**
- Create: `components/app/saint-card.tsx`
- Create: `components/app/pray-button.tsx`
- Create: `components/app/couple-pulse-badge.tsx`
- Create: `components/app/stats-row.tsx`
- Create: `components/app/task-row.tsx`
- Replace: `app/(app)/home/page.tsx`

**Step 1: Create SaintCard, PrayButton, CouplePulseBadge, StatsRow, TaskRow components**

Each component should be created following the exact design tokens from the Flutter source. The full implementations are in the Flutter source code already explored. Translate each widget 1:1 to React + Tailwind.

Key patterns:
- `SaintCard`: gradient bg `bg-gradient-to-r from-faith-bg to-faith-warm`, border `border-faith-gold/15`, `faith-label` for "SVETAC DANA", serif font for saint name
- `PrayButton`: gold gradient when not prayed, solid green when prayed, disabled when prayed
- `CouplePulseBadge`: 48x48 circle, `bg-gradient-to-r from-pulse to-pulse-end`, heart icon + score
- `StatsRow`: 3-column white card with dividers, value 20px bold brand, label 11px gray
- `TaskRow`: priority border on checkbox, assignee circle 18x18, line-through when completed, opacity-50 when completed

(Full JSX for each component follows the same structure as the Flutter widgets — translate the exact layout, colors, and typography 1:1.)

**Step 2: Build the dashboard page**

Replace `app/(app)/home/page.tsx` with the full dashboard implementation:
- Header: greeting + date + CouplePulseBadge
- SaintCard with pray action and link to saint detail
- My tasks section (white card, max 4 TaskRows)
- Partner tasks section (white card, 0.7 opacity, max 3 TaskRows)
- StatsRow at bottom

**Step 3: Verify dashboard renders**

```bash
npm run dev
```

Log in, complete partner setup, arrive at `/home`. Verify greeting, saint card, tasks, stats all render.

**Step 4: Commit**

```bash
git add components/app/ app/\(app\)/home/page.tsx
git commit -m "feat: build dashboard with saint card, tasks, stats, pulse badge"
```

---

## Task 14: Tasks Screen with CRUD & Realtime

**Files:**
- Create: `components/app/add-task-drawer.tsx`
- Replace: `app/(app)/tasks/page.tsx`

**Step 1: Create AddTaskDrawer component**

Uses shadcn Drawer (vaul). Contains:
- Title input (autofocus)
- Assignee chips (Ja / Bilo tko)
- Priority chips with colored dots
- Due date chips (Danas / Sutra / Sljedeći tjedan / Bez roka)
- Category chips
- Notes textarea
- Save button

**Step 2: Build tasks page**

Replace `app/(app)/tasks/page.tsx`:
- Segmented control: 4 pills (Danas / Svi / Moji / Gotovo)
- Task list with TaskRow components
- Empty states: inbox icon + "Nema zadataka" or check icon + "Sve je gotovo!"
- FAB button to open AddTaskDrawer
- Swipe gestures via `@use-gesture/react` on mobile

**Step 3: Verify tasks CRUD works**

Test: create task, see it appear (realtime), toggle complete, delete. Verify segmented control filtering.

**Step 4: Commit**

```bash
git add components/app/add-task-drawer.tsx app/\(app\)/tasks/page.tsx
git commit -m "feat: build tasks screen with CRUD, segmented control, realtime"
```

---

## Task 15: Faith Home & Saint Detail Screens

**Files:**
- Create: `components/app/category-card.tsx`
- Create: `components/app/prayer-detail-drawer.tsx`
- Replace: `app/(app)/faith/page.tsx`
- Create: `app/(app)/home/saint/page.tsx`
- Create: `app/(app)/faith/prayers/[category]/page.tsx`

**Step 1: Create CategoryCard and PrayerDetailDrawer components**

- `CategoryCard`: white card, faith-gold icon, category label, aspect ratio ~2.2
- `PrayerDetailDrawer`: Drawer with drag handle, faith-heading title, faith-prayer body, source badge (gold 10% bg)

**Step 2: Build Faith Home page**

Replace `app/(app)/faith/page.tsx`:
- Faith bg background
- Header: "Vjera" + liturgical season + week number
- SaintCard
- Prayer streak card (faithWarm bg, fire emoji, days in row)
- Search input with results
- "Pretraži molitve" section title
- 2-column category grid

**Step 3: Build Saint Detail page**

Create `app/(app)/home/saint/page.tsx`:
- Back button
- Prayer circle (80x80, faithGold gradient)
- BLAGDAN label + feast date
- Saint name (faithHeading)
- Patronage (faithPatronage) if exists
- Biography (faithBody)
- Gold gradient divider
- MOLITVA label
- Prayer text (faithPrayer)
- PrayButton (full width)

**Step 4: Build Prayer List page**

Create `app/(app)/faith/prayers/[category]/page.tsx`:
- Header with category name
- List of prayer cards
- Tap to open PrayerDetailDrawer

**Step 5: Verify faith screens work**

Test: faith home renders, categories link to prayer lists, saint detail shows prayer, pray button works.

**Step 6: Commit**

```bash
git add components/app/category-card.tsx components/app/prayer-detail-drawer.tsx app/\(app\)/faith/ app/\(app\)/home/saint/
git commit -m "feat: build faith home, saint detail, prayer list with categories"
```

---

## Task 16: Settings Screen

**Files:**
- Create: `components/app/edit-profile-drawer.tsx`
- Replace: `app/(app)/more/page.tsx`

**Step 1: Create EditProfileDrawer**

Drawer with name input, gender chips, save button. Uses `useCouple().updateProfile`.

**Step 2: Build More/Settings page**

Replace `app/(app)/more/page.tsx`:
- "Više" header
- Profile card (colored avatar circle, name, email, edit button)
- Coming soon items with "Uskoro" badge
- Logout button (pulse red) with confirmation dialog

**Step 3: Verify settings work**

Test: edit profile (name, gender), logout with confirmation.

**Step 4: Commit**

```bash
git add components/app/edit-profile-drawer.tsx app/\(app\)/more/page.tsx
git commit -m "feat: build settings screen with profile edit and logout"
```

---

## Task 17: Update CLAUDE.md & Memory

**Files:**
- Modify: `CLAUDE.md`

**Step 1: Update CLAUDE.md for the new stack**

Replace all Flutter references with Next.js/TypeScript equivalents:
- Tech stack section
- Architecture section
- File structure
- Key commands (`npm run dev` instead of `flutter run`)

**Step 2: Update auto-memory**

Update MEMORY.md to reflect the new stack, removing Flutter-specific entries.

**Step 3: Commit**

```bash
git add CLAUDE.md
git commit -m "docs: update CLAUDE.md for Next.js stack"
```

---

## Task 18: Supabase Backend Config (Manual Steps)

This task documents manual configuration steps that require Supabase Dashboard access.

**Step 1: Add web redirect URLs**

In Supabase Dashboard > Authentication > URL Configuration:
- Site URL: `http://localhost:3000`
- Redirect URLs: add `http://localhost:3000/auth/callback`
- (Later, add Vercel domain)

**Step 2: Add couples to realtime**

Run migration:
```sql
ALTER PUBLICATION supabase_realtime ADD TABLE public.couples;
```

**Step 3: Apple Services ID (when ready for production)**

- Register Services ID in Apple Developer portal
- Configure web redirect in Apple Developer
- Add credentials to Supabase Apple provider config

**Step 4: Commit migration**

```bash
git add supabase/
git commit -m "feat: add couples table to realtime publication"
```

---

## Summary

| Task | Description | Depends On |
|------|-------------|------------|
| 1 | Delete Flutter, init Next.js | — |
| 2 | Tailwind design tokens & fonts | 1 |
| 3 | shadcn/ui init | 2 |
| 4 | Supabase clients & auth middleware | 1 |
| 5 | Croatian strings, constants, utilities | 1 |
| 6 | DB types & TanStack Query providers | 4, 5 |
| 7 | PWA manifest & next-pwa config | 1 |
| 8 | Auth hooks (useAuth, useCouple) | 4, 5, 6 |
| 9 | Login screen | 3, 8 |
| 10 | Partner invite screen | 9 |
| 11 | App shell — tab bar layout | 3 |
| 12 | Data hooks (tasks, saint, prayers, streak) | 6 |
| 13 | Dashboard screen | 11, 12 |
| 14 | Tasks screen | 11, 12 |
| 15 | Faith screens | 11, 12 |
| 16 | Settings screen | 11, 8 |
| 17 | Update CLAUDE.md & memory | 16 |
| 18 | Supabase backend config | 4 |
