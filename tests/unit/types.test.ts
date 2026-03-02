import { describe, it, expect } from "vitest";
import { isMale, isTaskOverdue, isTaskDueToday } from "@/lib/types";
import type { Profile, Task } from "@/lib/types";

// ─── helpers ────────────────────────────────────────────────────────────────

function makeProfile(gender: "M" | "F" | null): Profile {
  return {
    id: "user-1",
    name: "Test",
    email: "test@example.com",
    avatar_url: null,
    gender,
    couple_id: "couple-1",
    created_at: null,
  };
}

function makeTask(overrides: Partial<Task> = {}): Task {
  return {
    id: "task-1",
    couple_id: "couple-1",
    title: "Test task",
    description: null,
    assigned_to: null,
    created_by: "user-1",
    due_date: null,
    priority: "medium",
    category: "general",
    is_completed: false,
    completed_at: null,
    completed_by: null,
    is_recurring: false,
    recurrence_rule: null,
    sort_order: 0,
    created_at: new Date().toISOString(),
    updated_at: new Date().toISOString(),
    ...overrides,
  };
}

function todayString(): string {
  return new Date().toISOString().split("T")[0];
}

function offsetDate(days: number): string {
  const d = new Date();
  d.setDate(d.getDate() + days);
  return d.toISOString().split("T")[0];
}

// ─── isMale ─────────────────────────────────────────────────────────────────

describe("isMale", () => {
  it("returns true when gender is 'M'", () => {
    expect(isMale(makeProfile("M"))).toBe(true);
  });

  it("returns false when gender is 'F'", () => {
    expect(isMale(makeProfile("F"))).toBe(false);
  });

  it("returns false when gender is null", () => {
    expect(isMale(makeProfile(null))).toBe(false);
  });
});

// ─── isTaskOverdue ───────────────────────────────────────────────────────────

describe("isTaskOverdue", () => {
  it("returns true for a task with a past due_date that is not completed", () => {
    const task = makeTask({ due_date: offsetDate(-1) });
    expect(isTaskOverdue(task)).toBe(true);
  });

  it("returns false for a task due today (not past)", () => {
    const task = makeTask({ due_date: todayString() });
    expect(isTaskOverdue(task)).toBe(false);
  });

  it("returns false for a task due in the future", () => {
    const task = makeTask({ due_date: offsetDate(1) });
    expect(isTaskOverdue(task)).toBe(false);
  });

  it("returns false when task is completed even if due_date is past", () => {
    const task = makeTask({ due_date: offsetDate(-3), is_completed: true });
    expect(isTaskOverdue(task)).toBe(false);
  });

  it("returns false when due_date is null", () => {
    const task = makeTask({ due_date: null });
    expect(isTaskOverdue(task)).toBe(false);
  });
});

// ─── isTaskDueToday ──────────────────────────────────────────────────────────

describe("isTaskDueToday", () => {
  it("returns true when due_date equals today", () => {
    const task = makeTask({ due_date: todayString() });
    expect(isTaskDueToday(task)).toBe(true);
  });

  it("returns false when due_date is yesterday", () => {
    const task = makeTask({ due_date: offsetDate(-1) });
    expect(isTaskDueToday(task)).toBe(false);
  });

  it("returns false when due_date is tomorrow", () => {
    const task = makeTask({ due_date: offsetDate(1) });
    expect(isTaskDueToday(task)).toBe(false);
  });

  it("returns false when due_date is null", () => {
    const task = makeTask({ due_date: null });
    expect(isTaskDueToday(task)).toBe(false);
  });
});
