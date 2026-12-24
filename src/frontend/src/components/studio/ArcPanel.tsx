import type { Arc } from "@/backend";
import { ErrorNotice } from "@/components/studio/ErrorNotice";
import { Button } from "@/components/ui/button";
import { useGenerateArc } from "@/hooks/useQueries";
import { Loader2, Route } from "lucide-react";

export function ArcPanel({ arc }: { arc: Arc | null }) {
  const generate = useGenerateArc();

  return (
    <section
      aria-labelledby="arc-heading"
      data-ocid="arc.section"
      className="animate-fade-up rounded-xl border border-border bg-card p-5 shadow-subtle md:p-6"
    >
      <h2
        id="arc-heading"
        className="font-display text-2xl font-bold md:text-3xl"
      >
        Arc plan
      </h2>

      {arc ? (
        <div className="mt-4">
          <p className="font-display text-xl font-semibold">{arc.title}</p>
          <p className="mt-1 text-sm text-foreground/80">{arc.summary}</p>
          <ol className="mt-5 grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
            {arc.beats.map((beat) => (
              <li
                key={beat.episodeNumber.toString()}
                className="rounded-lg border border-border/70 bg-background/40 p-3"
              >
                <p className="text-xs font-semibold uppercase tracking-[0.18em] text-primary">
                  Episode {beat.episodeNumber.toString()}
                </p>
                <p className="mt-1 font-display font-semibold">{beat.title}</p>
                <p className="mt-1 text-sm text-foreground/70">
                  {beat.premise}
                </p>
              </li>
            ))}
          </ol>
        </div>
      ) : (
        <div className="mt-4 rounded-lg border border-dashed border-border p-6">
          <p className="font-display text-lg font-semibold">
            No arc planned yet
          </p>
          <p className="mt-1 text-sm text-foreground/70">
            Plan a multi-episode arc to keep your story continuous.
          </p>
          <div className="mt-4">
            <Button
              type="button"
              data-ocid="arc.plan_button"
              disabled={generate.isPending}
              onClick={() => generate.mutate()}
            >
              {generate.isPending ? (
                <>
                  <Loader2 className="animate-spin" aria-hidden="true" />
                  Planning the arc…
                </>
              ) : (
                <>
                  <Route aria-hidden="true" />
                  Plan arc
                </>
              )}
            </Button>
          </div>
          {generate.isPending && (
            <p
              data-ocid="arc.loading_state"
              className="mt-3 text-sm text-muted-foreground"
            >
              Planning the arc…
            </p>
          )}
          {generate.isError && (
            <div className="mt-4">
              <ErrorNotice
                ocid="arc.error_state"
                message={
                  generate.error instanceof Error
                    ? generate.error.message
                    : "Generation failed. Please try again."
                }
                onRetry={() => generate.mutate()}
              />
            </div>
          )}
          {generate.data?.__kind__ === "err" && (
            <div className="mt-4">
              <ErrorNotice
                ocid="arc.error_state"
                message={generate.data.err}
                onRetry={() => generate.mutate()}
              />
            </div>
          )}
        </div>
      )}
    </section>
  );
}
