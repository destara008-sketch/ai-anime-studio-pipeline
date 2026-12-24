import type { Episode } from "@/backend";
import { StatusBadge } from "@/components/studio/StatusBadge";
import { Button } from "@/components/ui/button";
import { ChevronDown } from "lucide-react";
import { useState } from "react";

export function EpisodeList({ episodes }: { episodes: Episode[] }) {
  const [openId, setOpenId] = useState<string | null>(null);
  const sorted = [...episodes].sort((a, b) =>
    a.number < b.number ? -1 : a.number > b.number ? 1 : 0,
  );

  return (
    <ul data-ocid="episodes.list" className="space-y-3">
      {sorted.map((episode, index) => {
        const id = episode.id.toString();
        const isOpen = openId === id;
        return (
          <li
            key={id}
            data-ocid={`episodes.item.${index + 1}`}
            className="rounded-xl border border-border bg-card shadow-subtle transition-smooth hover:border-primary/40"
          >
            <div className="flex flex-wrap items-center gap-3 p-4 md:p-5">
              <p className="font-display text-lg font-semibold">
                Episode {episode.number.toString()}
              </p>
              <p className="min-w-0 flex-1 truncate text-foreground/80">
                {episode.title}
              </p>
              <StatusBadge status={episode.status} />
              <Button
                type="button"
                variant="ghost"
                size="sm"
                data-ocid={`episodes.view_script_button.${index + 1}`}
                aria-expanded={isOpen}
                onClick={() => setOpenId(isOpen ? null : id)}
              >
                {isOpen ? "Hide script" : "View script"}
                <ChevronDown
                  aria-hidden="true"
                  className={
                    isOpen
                      ? "rotate-180 transition-transform"
                      : "transition-transform"
                  }
                />
              </Button>
            </div>
            {isOpen && <EpisodeDetail episode={episode} />}
          </li>
        );
      })}
    </ul>
  );
}

function EpisodeDetail({ episode }: { episode: Episode }) {
  return (
    <div
      data-ocid="episodes.detail"
      className="animate-fade-up border-t border-border p-4 md:p-5"
    >
      <div className="grid gap-5 md:grid-cols-2">
        <div>
          <p className="text-xs font-semibold uppercase tracking-[0.18em] text-muted-foreground">
            Story summary
          </p>
          <p className="mt-1 text-sm text-foreground/80">{episode.summary}</p>
        </div>
        <div>
          <p className="text-xs font-semibold uppercase tracking-[0.18em] text-muted-foreground">
            Character notes
          </p>
          <p className="mt-1 text-sm text-foreground/80">
            {episode.characterNotes}
          </p>
        </div>
      </div>

      <div className="mt-5">
        <p className="text-xs font-semibold uppercase tracking-[0.18em] text-muted-foreground">
          Scenes
        </p>
        <ul className="mt-2 space-y-1.5">
          {episode.scenes.map((scene) => (
            <li key={scene} className="flex gap-2 text-sm text-foreground/80">
              <span aria-hidden="true" className="text-primary">
                ▸
              </span>
              <span>{scene}</span>
            </li>
          ))}
        </ul>
      </div>

      <div className="mt-5">
        <p className="text-xs font-semibold uppercase tracking-[0.18em] text-muted-foreground">
          Script
        </p>
        <div className="mt-2 rounded-lg border border-border bg-background/60 p-4 shadow-elevated">
          <div className="border-l-2 border-primary pl-4">
            <pre className="script-body">{episode.script}</pre>
          </div>
        </div>
      </div>
    </div>
  );
}
