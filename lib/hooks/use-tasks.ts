"use client";

import { useEffect, useMemo, useState } from "react";
import { useQuery, useMutation, useQueryClient } from "@tanstack/react-query";
import { createClient } from "@/lib/supabase/client";
import { PRIORITY_ORDER } from "@/lib/constants";
import { todayDateString } from "@/lib/utils/dates";
import type { Task } from "@/lib/types";

export type TaskSegment = "today" | "all" | "mine" | "done" | "overdue";

export function useTasks(coupleId: string | null, userId: string | null) {
  const supabase = createClient();
  const queryClient = useQueryClient();
  const [segment, setSegment] = useState<TaskSegment>("today");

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
        case "overdue":
          return !t.is_completed && !!t.due_date && t.due_date <= today;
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

  const myTasksToday = useMemo(() => {
    const tasks = allTasks.data ?? [];
    const today = todayDateString();
    return tasks
      .filter((t) => !t.is_completed && t.assigned_to === userId && t.due_date && t.due_date <= today)
      .slice(0, 4);
  }, [allTasks.data, userId]);

  const partnerTasksToday = useMemo(() => {
    const tasks = allTasks.data ?? [];
    const today = todayDateString();
    return tasks
      .filter((t) => !t.is_completed && t.assigned_to && t.assigned_to !== userId && t.due_date && t.due_date <= today)
      .slice(0, 3);
  }, [allTasks.data, userId]);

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

  const updateTask = useMutation({
    mutationFn: async ({ taskId, updates }: { taskId: string; updates: Partial<Task> }) => {
      const { error } = await supabase.from("tasks").update(updates).eq("id", taskId);
      if (error) throw error;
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
    isLoading: allTasks.isLoading,
    segment,
    setSegment,
    createTask,
    toggleComplete,
    deleteTask,
    updateTask,
  };
}
