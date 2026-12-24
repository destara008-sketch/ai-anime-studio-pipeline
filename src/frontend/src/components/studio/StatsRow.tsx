import { EpisodeStatus } from "@/backend";
import { STATUS_ORDER, statusLabel } from "@/components/studio/StatusBadge";
import { cn } from "@/lib/utils";

const STATUS_ACCENT: Record<EpisodeStatus, string> = {
  [EpisodeStatus.draft]: "text-foreground",
  [EpisodeStatus.scripted]: "text-primary",
  [EpisodeStatus.inProduction]: "text-warning",
  [EpisodeStatus.complete]: "text-success",
};

export function StatsRow({
  total,
  counts,
}: {
  total: bigint;
  counts: Array<[EpisodeStatus, bigint]>;
}) {
  const countMap = new Map<EpisodeStatus, bigint>(counts);
  return (
    <section
      aria-label="Episode statistics"
      data-ocid="stats.section"
      className="grid grid-cols-2 gap-3 md:grid-cols-5 md:gap-4"
    >
      <StatCard
        label="Episodes"
        value={total}
        accent="text-foreground"
        ocid="stats.card.total"
      />
      {STATUS_ORDER.map((status) => (
        <StatCard
          key={status}
          label={statusLabel(status)}
          value={countMap.get(status) ?? 0n}
          accent={STATUS_ACCENT[status]}
          ocid={`stats.card.${status}`}
        />
      ))}
    </section>
  );
}

function StatCard({
  label,
  value,
  accent,
  ocid,
}: {
  label: string;
  value: bigint;
  accent: string;
  ocid: string;
}) {
  return (
    <div
      data-ocid={ocid}
      className="rounded-xl border border-border bg-card p-5 shadow-subtle transition-smooth hover:border-primary/40"
    >
      <p className="text-xs font-semibold uppercase tracking-[0.18em] text-muted-foreground">
        {label}
      </p>
      <p className={cn("mt-2 font-display text-3xl font-bold", accent)}>
        {value.toString()}
      </p>
    </div>
  );
}
