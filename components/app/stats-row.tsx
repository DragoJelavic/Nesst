interface Stat {
  value: string | number;
  label: string;
}

interface StatsRowProps {
  stats: Stat[];
}

export function StatsRow({ stats }: StatsRowProps) {
  return (
    <div className="flex rounded-2xl border border-gray-divider bg-card p-4 shadow-sm">
      {stats.map((stat, i) => (
        <div
          key={i}
          className="flex flex-1 flex-col items-center border-r border-gray-divider last:border-r-0"
        >
          <span className="text-[22px] font-bold leading-tight text-brand">{stat.value}</span>
          <span className="mt-0.5 text-[11px] uppercase tracking-wide text-gray">{stat.label}</span>
        </div>
      ))}
    </div>
  );
}
