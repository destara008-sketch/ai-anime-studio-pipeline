import { EpisodeStatus } from "@/backend";
import { cn } from "@/lib/utils";

const STATUS_META: Record<EpisodeStatus, { label: string; className: string }> =
  {
    [EpisodeStatus.draft]: {
      label: "Draft",
      className: "bg-muted text-muted-foreground",
    },
    [EpisodeStatus.scripted]: {
      label: "Scripted",
      className: "bg-primary/15 text-primary",
    },
    [EpisodeStatus.inProduction]: {
      label: "In production",
      className: "bg-warning/15 text-warning",
    },
    [EpisodeStatus.complete]: {
      label: "Complete",
      className: "bg-success/15 text-success",
    },
  };

export function StatusBadge({ status }: { status: EpisodeStatus }) {
  const meta = STATUS_META[status];
  return (
    <span
      className={cn(
        "inline-flex items-center rounded-full px-2.5 py-0.5 text-xs font-medium",
        meta.className,
      )}
    >
      {meta.label}
    </span>
  );
}

export const STATUS_ORDER: EpisodeStatus[] = [
  EpisodeStatus.draft,
  EpisodeStatus.scripted,
  EpisodeStatus.inProduction,
  EpisodeStatus.complete,
];

export function statusLabel(status: EpisodeStatus): string {
  return STATUS_META[status].label;
}
