"use client";

import { cn } from "@/lib/utils";
import type { Task } from "@/lib/types";

interface TaskRowProps {
  task: Task;
  userId: string | null;
  partnerInitial?: string;
  isPartnerTask?: boolean;
  onToggle: (taskId: string, completing: boolean) => void;
  onDelete?: (taskId: string) => void;
}

const PRIORITY_BORDER: Record<Task["priority"], string> = {
  high:   "border-l-4 border-l-pulse",
  medium: "border-l-4 border-l-accent",
  low:    "border-l-4 border-l-gray-light",
};

export function TaskRow({
  task,
  userId,
  partnerInitial = "P",
  isPartnerTask = false,
  onToggle,
  onDelete,
}: TaskRowProps) {
  const isOwnTask      = task.assigned_to === userId;
  const hasAssignee    = !!task.assigned_to;
  const displayInitial = hasAssignee ? (isOwnTask ? "J" : partnerInitial) : null;

  return (
    <div
      className={cn(
        "flex items-center gap-3 rounded-2xl border border-gray-divider bg-card px-4 py-3 shadow-sm transition-all duration-200",
        PRIORITY_BORDER[task.priority],
        isPartnerTask && "opacity-70"
      )}
    >
      {/* Checkbox */}
      <button
        type="button"
        aria-label={task.is_completed ? "Označi kao nedovršeno" : "Označi kao dovršeno"}
        onClick={() => onToggle(task.id, !task.is_completed)}
        className={cn(
          "flex h-6 w-6 shrink-0 cursor-pointer items-center justify-center rounded-full transition-all duration-200 press-scale",
          task.is_completed ? "bg-success" : "border-2 border-gray-light bg-transparent"
        )}
      >
        {task.is_completed && (
          <svg width="12" height="9" viewBox="0 0 12 9" fill="none" aria-hidden="true">
            <path d="M1 4.5L4.2 7.5L11 1" stroke="white" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" />
          </svg>
        )}
      </button>

      {/* Title */}
      <span
        className={cn(
          "flex-1 text-sm",
          task.is_completed ? "text-gray line-through" : "font-medium text-brand"
        )}
      >
        {task.title}
      </span>

      {/* Assignee + delete */}
      <div className="flex items-center gap-2">
        {hasAssignee && displayInitial && (
          <span
            className={cn(
              "flex h-7 w-7 shrink-0 items-center justify-center rounded-full text-[11px] font-bold text-white",
              isOwnTask ? "bg-his" : "bg-hers"
            )}
          >
            {displayInitial}
          </span>
        )}
        {onDelete && (
          <button
            type="button"
            aria-label="Obriši zadatak"
            onClick={() => onDelete(task.id)}
            className="flex h-7 w-7 shrink-0 cursor-pointer items-center justify-center rounded-full text-gray transition-all duration-200 hover:bg-pulse/10 hover:text-pulse press-scale"
          >
            <svg width="10" height="10" viewBox="0 0 10 10" fill="none" aria-hidden="true">
              <path d="M1 1L9 9M9 1L1 9" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" />
            </svg>
          </button>
        )}
      </div>
    </div>
  );
}
