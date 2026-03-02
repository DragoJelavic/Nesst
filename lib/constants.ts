export const PRAYER_CATEGORIES = [
  { key: "krunica", icon: "CircleDot" },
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
  krunica: "Krunica",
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
