"use client";

import { useState } from "react";
import { Inbox } from "lucide-react";
import { Plus } from "lucide-react";
import { useAuth } from "@/lib/hooks/use-auth";
import { useTasks } from "@/lib/hooks/use-tasks";
import { usePartner } from "@/lib/hooks/use-partner";
import type { TaskSegment } from "@/lib/hooks/use-tasks";
import { S } from "@/lib/strings";
import { cn } from "@/lib/utils";
import { TaskRow } from "@/components/app/task-row";
import { TaskFormDrawer } from "@/components/app/task-form-drawer";
import type { Task } from "@/lib/types";

const SEGMENTS: { key: TaskSegment; label: string }[] = [
  { key: "today",   label: S.today },
  { key: "overdue", label: S.dospijeva },
  { key: "all",     label: S.all },
  { key: "mine",    label: S.mine },
  { key: "done",    label: S.done },
];

export default function TasksPage() {
  const { user, profile } = useAuth();
  const coupleId = profile?.couple_id ?? null;
  const userId   = user?.id ?? null;

  const { tasks, isLoading, segment, setSegment, toggleComplete, deleteTask, createTask, updateTask } =
    useTasks(coupleId, userId);
  const { data: partner } = usePartner(userId, coupleId);
  const partnerInitial = partner?.name?.charAt(0) ?? "P";

  const [addOpen, setAddOpen]       = useState(false);
  const [editTask, setEditTask]     = useState<Task | null>(null);

  function handleAdd(taskData: Partial<Task>) {
    createTask.mutate(taskData);
    setAddOpen(false);
  }

  function handleEdit(updates: Partial<Task>) {
    if (!editTask) return;
    updateTask.mutate({ taskId: editTask.id, updates });
    setEditTask(null);
  }

  function handleDelete() {
    if (!editTask) return;
    deleteTask.mutate(editTask.id);
    setEditTask(null);
  }

  return (
    <div className="flex min-h-dvh flex-col bg-bg pb-[calc(64px+env(safe-area-inset-bottom))]">
      <header className="sticky top-0 z-20 bg-bg px-base pt-[max(env(safe-area-inset-top),20px)] pb-3">
        <h1 className="text-xl font-bold text-brand">{S.tasks}</h1>
        <div className="mt-3 flex gap-2 overflow-x-auto pb-1">
          {SEGMENTS.map(({ key, label }) => (
            <button
              key={key}
              type="button"
              onClick={() => setSegment(key)}
              className={cn(
                "shrink-0 rounded-full px-base py-1.5 text-sm font-medium transition-all duration-200 press-scale cursor-pointer",
                segment === key
                  ? "bg-brand text-white"
                  : "border border-gray-divider bg-card text-gray hover:border-brand/30"
              )}
            >
              {label}
            </button>
          ))}
        </div>
      </header>

      <main className="flex-1 px-base py-3">
        {isLoading ? (
          <div className="flex items-center justify-center py-20">
            <div className="h-8 w-8 animate-spin rounded-full border-2 border-accent border-t-transparent" />
          </div>
        ) : tasks.length === 0 ? (
          <div className="flex flex-col items-center justify-center gap-3 py-20 text-gray">
            <Inbox size={40} strokeWidth={1.5} className="text-gray-light" />
            <p className="text-base font-medium">{segment === "today" ? S.allDone : S.noTasks}</p>
          </div>
        ) : (
          <ul className="flex flex-col gap-3">
            {tasks.map((task) => (
              <li key={task.id}>
                <TaskRow
                  task={task}
                  userId={userId}
                  partnerInitial={partnerInitial}
                  isPartnerTask={!!task.assigned_to && task.assigned_to !== userId}
                  onToggle={(taskId, completing) => toggleComplete.mutate({ taskId, completing })}
                  onEdit={setEditTask}
                />
              </li>
            ))}
          </ul>
        )}
      </main>

      <button
        type="button"
        aria-label="Novi zadatak"
        onClick={() => setAddOpen(true)}
        className="fixed bottom-[calc(72px+env(safe-area-inset-bottom))] right-4 z-30 flex h-14 w-14 cursor-pointer items-center justify-center rounded-full bg-accent text-white shadow-lg press-scale transition-all duration-200"
      >
        <Plus size={26} strokeWidth={2.5} />
      </button>

      {/* Add drawer */}
      <TaskFormDrawer
        open={addOpen}
        onClose={() => setAddOpen(false)}
        onSave={handleAdd}
        userId={userId}
        coupleId={coupleId}
        partnerId={partner?.id ?? null}
        partnerName={partner?.name ?? null}
      />

      {/* Edit drawer */}
      <TaskFormDrawer
        open={!!editTask}
        onClose={() => setEditTask(null)}
        onSave={handleEdit}
        onDelete={handleDelete}
        userId={userId}
        coupleId={coupleId}
        partnerId={partner?.id ?? null}
        partnerName={partner?.name ?? null}
        task={editTask ?? undefined}
      />
    </div>
  );
}
