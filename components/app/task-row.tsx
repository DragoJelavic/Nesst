"use client";

import { cn } from "@/lib/utils";
import { format, addDays, parseISO, isToday, isBefore, startOfToday } from "date-fns";
import { hr } from "date-fns/locale/hr";
import { Repeat2 } from "lucide-react";
import { S } from "@/lib/strings";
import { haptic } from "@/lib/utils/haptics";
import type { Task } from "@/lib/types";

interface TaskRowProps {
  task: Task;
  userId: string | null;
  partnerInitial?: string;
  isPartnerTask?: boolean;
  onToggle: (taskId: string, completing: boolean) => void;
  onEdit: (task: Task) => void;
}

const PRIORITY_BORDER: Record<Task["priority"], string> = {
  high:   "border-l-4 border-l-pulse",
  medium: "border-l-4 border-l-accent",
  low:    "border-l-4 border-l-gray-light",
};

function formatDueLabel(dateStr: string): { label: string; overdue: boolean } {
  const date = parseISO(dateStr);
  const today = startOfToday();
  const tomorrow = addDays(today, 1);
  if (isToday(date)) return { label: S.dueDateToday, overdue: false };
  if (date.getTime() === tomorrow.getTime()) return { label: S.dueDateTomorrow, overdue: false };
  if (isBefore(date, today)) return { label: S.dueDateOverdue, overdue: true };
  return { label: format(date, "EEE, d. MMM", { locale: hr }), overdue: false };
}

export function TaskRow({
  task,
  userId,
  partnerInitial = "P",
  isPartnerTask = false,
  onToggle,
  onEdit,
}: TaskRowProps) {
  const isOwnTask      = task.assigned_to === userId;
  const hasAssignee    = !!task.assigned_to;
  const displayInitial = hasAssignee ? (isOwnTask ? "J" : partnerInitial) : null;
  const dueLabel       = task.due_date ? formatDueLabel(task.due_date) : null;

  return (
    <div
      role="button"
      tabIndex={0}
      onClick={() => onEdit(task)}
      onKeyDown={(e) => { if (e.key === "Enter" || e.key === " ") onEdit(task); }}
      className={cn(
        "flex items-center gap-3 rounded-2xl border border-gray-divider bg-card px-4 py-3 shadow-sm transition-all duration-200 cursor-pointer hover:shadow-md active:scale-[0.99]",
        PRIORITY_BORDER[task.priority],
        isPartnerTask && "opacity-70"
      )}
    >
      {/* Checkbox — stops propagation so clicking it doesn't open edit */}
      <button
        type="button"
        aria-label={task.is_completed ? "Označi kao nedovršeno" : "Označi kao dovršeno"}
        onClick={(e) => { e.stopPropagation(); haptic("medium"); onToggle(task.id, !task.is_completed); }}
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

      {/* Title + due date */}
      <div className="min-w-0 flex-1">
        <p className={cn(
          "text-sm",
          task.is_completed ? "text-gray line-through" : "font-medium text-brand"
        )}>
          {task.title}
        </p>
        {dueLabel && !task.is_completed && (
          <p className={cn(
            "mt-0.5 text-xs",
            dueLabel.overdue ? "font-medium text-pulse" : "text-gray"
          )}>
            {dueLabel.label}
          </p>
        )}
        {task.is_recurring && !task.is_completed && (
          <span className="mt-0.5 inline-flex items-center gap-1 text-xs text-gray">
            <Repeat2 size={12} />
          </span>
        )}
        {task.description && !task.is_completed && (
          <p className="mt-0.5 truncate text-xs text-gray">{task.description}</p>
        )}
      </div>

      {/* Assignee chip */}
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
    </div>
  );
}
