"use client";

import { useState, useRef, useEffect } from "react";
import { addDays, addWeeks, format } from "date-fns";
import {
  Drawer,
  DrawerContent,
  DrawerHeader,
  DrawerTitle,
  DrawerFooter,
} from "@/components/ui/drawer";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { S } from "@/lib/strings";
import { cn } from "@/lib/utils";
import type { Task } from "@/lib/types";

type Priority = Task["priority"];
type Category = Task["category"];
type DueOption = "today" | "tomorrow" | "nextWeek" | "none";

interface TaskFormDrawerProps {
  open: boolean;
  onClose: () => void;
  onSave: (updates: Partial<Task>) => void;
  onDelete?: () => void;
  userId: string | null;
  coupleId: string | null;
  task?: Task; // if provided → edit mode
}

const PRIORITIES: { key: Priority; label: string; dot: string }[] = [
  { key: "high",   label: S.priorityHigh,   dot: "bg-pulse" },
  { key: "medium", label: S.priorityMedium, dot: "bg-accent" },
  { key: "low",    label: S.priorityLow,    dot: "bg-gray-light" },
];

const CATEGORIES: { key: Category; label: string }[] = [
  { key: "general",   label: S.categoryGeneral },
  { key: "household", label: S.categoryHousehold },
  { key: "errands",   label: S.categoryErrands },
  { key: "bills",     label: S.categoryBills },
  { key: "shopping",  label: S.categoryShopping },
];

const DUE_OPTIONS: { key: DueOption; label: string }[] = [
  { key: "today",    label: S.today },
  { key: "tomorrow", label: S.tomorrow },
  { key: "nextWeek", label: S.nextWeek },
  { key: "none",     label: S.noDate },
];

function resolveDueDate(opt: DueOption): string | null {
  const now = new Date();
  if (opt === "today")    return format(now, "yyyy-MM-dd");
  if (opt === "tomorrow") return format(addDays(now, 1), "yyyy-MM-dd");
  if (opt === "nextWeek") return format(addWeeks(now, 1), "yyyy-MM-dd");
  return null;
}

function dueDateToOption(dateStr: string | null): DueOption {
  if (!dateStr) return "none";
  const now = new Date();
  if (dateStr === format(now, "yyyy-MM-dd")) return "today";
  if (dateStr === format(addDays(now, 1), "yyyy-MM-dd")) return "tomorrow";
  if (dateStr === format(addWeeks(now, 1), "yyyy-MM-dd")) return "nextWeek";
  return "none";
}

export function TaskFormDrawer({
  open, onClose, onSave, onDelete, userId, coupleId, task,
}: TaskFormDrawerProps) {
  const isEdit = !!task;
  const [title, setTitle]         = useState("");
  const [assignee, setAssignee]   = useState<string | null>(null);
  const [priority, setPriority]   = useState<Priority>("medium");
  const [dueOption, setDueOption] = useState<DueOption>("none");
  const [category, setCategory]   = useState<Category>("general");
  const [notes, setNotes]         = useState("");
  const inputRef = useRef<HTMLInputElement>(null);

  useEffect(() => {
    if (open) {
      if (task) {
        setTitle(task.title);
        setAssignee(task.assigned_to);
        setPriority(task.priority);
        setDueOption(dueDateToOption(task.due_date));
        setCategory(task.category);
        setNotes(task.description ?? "");
      } else {
        setTitle(""); setAssignee(null); setPriority("medium");
        setDueOption("none"); setCategory("general"); setNotes("");
        setTimeout(() => inputRef.current?.focus(), 150);
      }
    }
  }, [open, task]);

  function handleSave() {
    if (!title.trim()) return;
    onSave({
      title: title.trim(),
      description: notes.trim() || null,
      assigned_to: assignee,
      priority,
      due_date: resolveDueDate(dueOption),
      category,
      ...(isEdit ? {} : {
        couple_id: coupleId ?? undefined,
        created_by: userId ?? undefined,
      }),
    } as Partial<Task>);
  }

  return (
    <Drawer open={open} onOpenChange={(v) => { if (!v) onClose(); }}>
      <DrawerContent className="max-h-[92dvh]">
        <DrawerHeader className="pb-2">
          <DrawerTitle className="text-center text-base font-semibold text-brand">
            {isEdit ? S.editTask : S.newTask}
          </DrawerTitle>
        </DrawerHeader>

        <div className="flex-1 overflow-y-auto px-base pb-2">
          <Input
            ref={isEdit ? undefined : inputRef}
            value={title}
            onChange={(e) => setTitle(e.target.value)}
            placeholder={S.taskPlaceholder}
            className="mb-5 h-11 rounded-2xl border border-gray-divider bg-bg text-sm placeholder:text-gray focus-visible:border-accent focus-visible:ring-accent/20"
            onKeyDown={(e) => { if (e.key === "Enter" && title.trim()) handleSave(); }}
          />

          <ChipSection label={S.assignTo}>
            <Chip selected={assignee === null}   onClick={() => setAssignee(null)}>{S.either}</Chip>
            <Chip selected={assignee === userId} onClick={() => setAssignee(userId)}>{S.me}</Chip>
          </ChipSection>

          <ChipSection label={S.priority}>
            {PRIORITIES.map(({ key, label, dot }) => (
              <Chip key={key} selected={priority === key} onClick={() => setPriority(key)}>
                <span className={cn("mr-1.5 inline-block h-2 w-2 rounded-full", dot)} />
                {label}
              </Chip>
            ))}
          </ChipSection>

          <ChipSection label={S.due}>
            {DUE_OPTIONS.map(({ key, label }) => (
              <Chip key={key} selected={dueOption === key} onClick={() => setDueOption(key)}>
                {label}
              </Chip>
            ))}
          </ChipSection>

          <ChipSection label={S.category}>
            {CATEGORIES.map(({ key, label }) => (
              <Chip key={key} selected={category === key} onClick={() => setCategory(key)}>
                {label}
              </Chip>
            ))}
          </ChipSection>

          <div className="mb-3 mt-1">
            <textarea
              value={notes}
              onChange={(e) => setNotes(e.target.value)}
              placeholder={S.addNotes}
              rows={2}
              className="w-full resize-none rounded-2xl border border-gray-divider bg-bg px-3 py-2.5 text-sm text-brand placeholder:text-gray outline-none transition-all duration-200 focus:border-accent focus:ring-2 focus:ring-accent/20"
            />
          </div>

          {isEdit && onDelete && (
            <button
              type="button"
              onClick={onDelete}
              className="mb-2 w-full rounded-2xl border border-pulse/30 py-2.5 text-sm font-medium text-pulse transition-colors hover:bg-pulse/5 cursor-pointer"
            >
              {S.deleteTask}
            </button>
          )}
        </div>

        <DrawerFooter className="pb-[calc(8px+env(safe-area-inset-bottom))] pt-2">
          <Button
            onClick={handleSave}
            disabled={!title.trim()}
            className="h-11 w-full rounded-full bg-accent text-sm font-semibold text-white hover:bg-accent/90 disabled:opacity-40 press-scale"
          >
            {S.save}
          </Button>
        </DrawerFooter>
      </DrawerContent>
    </Drawer>
  );
}

function ChipSection({ label, children }: { label: string; children: React.ReactNode }) {
  return (
    <div className="mb-4">
      <p className="mb-2 text-xs font-semibold uppercase tracking-wide text-gray">{label}</p>
      <div className="flex flex-wrap gap-2">{children}</div>
    </div>
  );
}

function Chip({ selected, onClick, children }: { selected: boolean; onClick: () => void; children: React.ReactNode }) {
  return (
    <button
      type="button"
      onClick={onClick}
      className={cn(
        "flex cursor-pointer items-center rounded-full px-4 py-1.5 text-xs font-medium transition-all duration-200 press-scale",
        selected
          ? "bg-accent text-white"
          : "border border-gray-divider bg-card text-brand hover:border-accent/40"
      )}
    >
      {children}
    </button>
  );
}
