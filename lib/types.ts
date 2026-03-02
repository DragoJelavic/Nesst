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
