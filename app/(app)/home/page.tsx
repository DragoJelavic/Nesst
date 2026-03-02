"use client";

import { useQuery } from "@tanstack/react-query";
import { format } from "date-fns";
import { hr } from "date-fns/locale";
import { toast } from "sonner";
import { useAuth } from "@/lib/hooks/use-auth";
import { useTasks } from "@/lib/hooks/use-tasks";
import { useSaint } from "@/lib/hooks/use-saint";
import { usePray } from "@/lib/hooks/use-pray";
import { useHasPrayedToday, usePrayerStreak, useCouplePrayerDays } from "@/lib/hooks/use-prayer-streak";
import { createClient } from "@/lib/supabase/client";
import { S } from "@/lib/strings";
import type { Couple } from "@/lib/types";
import { SaintCard } from "@/components/app/saint-card";
import { PrayButton } from "@/components/app/pray-button";
import { CouplePulseBadge } from "@/components/app/couple-pulse-badge";
import { StatsRow } from "@/components/app/stats-row";
import { TaskRow } from "@/components/app/task-row";

export default function HomePage() {
  const { user, profile, profileLoading } = useAuth();
  const supabase = createClient();

  const { data: couple } = useQuery<Couple | null>({
    queryKey: ["couple", profile?.couple_id],
    queryFn: async () => {
      if (!profile?.couple_id) return null;
      const { data } = await supabase.from("couples").select("*").eq("id", profile.couple_id).single();
      return data as Couple | null;
    },
    enabled: !!profile?.couple_id,
  });

  const { myTasksToday, partnerTasksToday, completedTodayCount, toggleComplete } =
    useTasks(couple?.id ?? null, user?.id ?? null);

  const saintQ      = useSaint();
  const hasPrayedQ  = useHasPrayedToday(user?.id ?? null);
  const prayMut     = usePray(user?.id ?? null, couple?.id ?? null);
  const streakQ     = usePrayerStreak(user?.id ?? null);
  const coupleWeekQ = useCouplePrayerDays(couple?.id ?? null);

  if (profileLoading) {
    return (
      <div className="flex min-h-dvh items-center justify-center">
        <div className="h-8 w-8 animate-spin rounded-full border-2 border-accent border-t-transparent" />
      </div>
    );
  }

  const firstName    = profile?.name?.split(" ")[0] ?? "";
  const dateStr      = format(new Date(), "EEEE, d. MMMM", { locale: hr });
  const hasPartner   = !!couple?.partner2_id;

  return (
    <div className="space-y-base px-base pb-6 pt-[max(env(safe-area-inset-top),16px)]">
      <div className="relative flex flex-col pt-4">
        <div className="pr-14">
          <h1 className="text-xl font-bold text-brand">{S.greeting()}{firstName ? `, ${firstName}` : ""}</h1>
          <p className="mt-0.5 text-sm capitalize text-gray">{dateStr}</p>
        </div>
        <div className="absolute right-0 top-4">
          <CouplePulseBadge score={coupleWeekQ.data ?? 0} />
        </div>
      </div>

      <SaintCard saint={saintQ.data} loading={saintQ.isPending} />

      <PrayButton
        hasPrayed={hasPrayedQ.data ?? false}
        loading={prayMut.isPending}
        onPray={() => prayMut.mutate(undefined, { onSuccess: () => toast.success(S.prayedBlessing) })}
      />

      <div>
        <h2 className="mb-2 text-base font-semibold text-brand">{S.myTasks}</h2>
        <div className="overflow-hidden rounded-card bg-card">
          {myTasksToday.length === 0 ? (
            <p className="px-base py-3 text-sm text-gray">{S.allDone}</p>
          ) : (
            <ul>
              {myTasksToday.map((task, i) => (
                <li key={task.id} className={i < myTasksToday.length - 1 ? "border-b border-gray-divider" : ""}>
                  <TaskRow task={task} userId={user?.id ?? null} onToggle={(id, c) => toggleComplete.mutate({ taskId: id, completing: c })} />
                </li>
              ))}
            </ul>
          )}
        </div>
      </div>

      {hasPartner && (
        <div className="opacity-70">
          <h2 className="mb-2 text-base font-semibold text-brand">{S.partnerTasks(true)}</h2>
          <div className="overflow-hidden rounded-card bg-card">
            {partnerTasksToday.length === 0 ? (
              <p className="px-base py-3 text-sm text-gray">{S.allDone}</p>
            ) : (
              <ul>
                {partnerTasksToday.map((task, i) => (
                  <li key={task.id} className={i < partnerTasksToday.length - 1 ? "border-b border-gray-divider" : ""}>
                    <TaskRow task={task} userId={user?.id ?? null} isPartnerTask onToggle={(id, c) => toggleComplete.mutate({ taskId: id, completing: c })} />
                  </li>
                ))}
              </ul>
            )}
          </div>
        </div>
      )}

      <StatsRow stats={[
        { value: completedTodayCount,   label: S.doneToday },
        { value: streakQ.data ?? 0,     label: S.prayerStreak },
        { value: coupleWeekQ.data ?? 0, label: S.thisWeek },
      ]} />
    </div>
  );
}
