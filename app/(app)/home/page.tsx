"use client";

import { useQuery } from "@tanstack/react-query";
import { format } from "date-fns";
import { hr } from "date-fns/locale";
import { toast } from "sonner";
import { useAuth } from "@/lib/hooks/use-auth";
import { useTasks } from "@/lib/hooks/use-tasks";
import { usePartner } from "@/lib/hooks/use-partner";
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
  const { data: partner } = usePartner(user?.id ?? null, couple?.id ?? null);
  const partnerInitial = partner?.name?.charAt(0) ?? "P";
  const partnerIsMale  = partner?.gender === "M";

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

  const firstName  = profile?.name?.split(" ")[0] ?? "";
  const dateStr    = format(new Date(), "EEEE, d. MMMM", { locale: hr });
  const hasPartner = !!couple?.partner2_id;

  return (
    <div className="flex flex-col gap-5 px-base pb-[calc(64px+env(safe-area-inset-bottom))] pt-[max(env(safe-area-inset-top),20px)]">
      {/* Header */}
      <div className="relative flex items-start pt-2">
        <div className="pr-14">
          <h1 className="text-[28px] font-semibold leading-tight text-brand">
            {S.greeting()}{firstName ? `, ${firstName}` : ""}
          </h1>
          <p className="mt-1 text-sm capitalize text-gray">{dateStr}</p>
        </div>
        <div className="absolute right-0 top-2">
          <CouplePulseBadge score={coupleWeekQ.data ?? 0} />
        </div>
      </div>

      {/* Saint card */}
      <SaintCard />

      {/* Pray button */}
      <PrayButton
        hasPrayed={hasPrayedQ.data ?? false}
        loading={prayMut.isPending}
        onPray={() => prayMut.mutate(undefined, { onSuccess: () => toast.success(S.prayedBlessing) })}
      />

      {/* My tasks */}
      <div>
        <p className="faith-label mb-3">{S.myTasks}</p>
        {myTasksToday.length === 0 ? (
          <p className="text-sm text-gray">{S.allDone}</p>
        ) : (
          <ul className="flex flex-col gap-3">
            {myTasksToday.slice(0, 3).map((task) => (
              <li key={task.id}>
                <TaskRow task={task} userId={user?.id ?? null} partnerInitial={partnerInitial} onToggle={(id, c) => toggleComplete.mutate({ taskId: id, completing: c })} onEdit={() => {}} />
              </li>
            ))}
          </ul>
        )}
      </div>

      {/* Partner tasks */}
      {hasPartner && (
        <div className="opacity-70">
          <p className="faith-label mb-3">{S.partnerTasks(partnerIsMale)}</p>
          {partnerTasksToday.length === 0 ? (
            <p className="text-sm text-gray">{S.allDone}</p>
          ) : (
            <ul className="flex flex-col gap-3">
              {partnerTasksToday.slice(0, 3).map((task) => (
                <li key={task.id}>
                  <TaskRow task={task} userId={user?.id ?? null} partnerInitial={partnerInitial} isPartnerTask onToggle={(id, c) => toggleComplete.mutate({ taskId: id, completing: c })} onEdit={() => {}} />
                </li>
              ))}
            </ul>
          )}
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
