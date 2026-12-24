import type { Episode } from "@/backend";
import { EpisodeList } from "@/components/studio/EpisodeList";
import { ErrorNotice } from "@/components/studio/ErrorNotice";
import { Button } from "@/components/ui/button";
import { useGenerateEpisode } from "@/hooks/useQueries";
import { Loader2, Plus } from "lucide-react";

export function EpisodesSection({
  episodes,
  hasUniverse,
}: {
  episodes: Episode[];
  hasUniverse: boolean;
}) {
  const generate = useGenerateEpisode();
  const nextNumber = episodes.length + 1;

  return (
    <section
      aria-labelledby="episodes-heading"
      data-ocid="episodes.section"
      className="animate-fade-up space-y-4"
    >
      <div className="flex flex-wrap items-center justify-between gap-3">
        <h2
          id="episodes-heading"
          className="font-display text-2xl font-bold md:text-3xl"
        >
          Episodes
        </h2>
        <Button
          type="button"
          data-ocid="episodes.generate_button"
          disabled={generate.isPending || !hasUniverse}
          onClick={() => generate.mutate()}
        >
          {generate.isPending ? (
            <>
              <Loader2 className="animate-spin" aria-hidden="true" />
              Writing episode {nextNumber}…
            </>
          ) : (
            <>
              <Plus aria-hidden="true" />
              Generate next episode
            </>
          )}
        </Button>
      </div>

      {generate.isPending && (
        <p
          data-ocid="episodes.loading_state"
          className="text-sm text-muted-foreground"
        >
          Writing episode {nextNumber}…
        </p>
      )}
      {generate.isError && (
        <ErrorNotice
          ocid="episodes.error_state"
          message={
            generate.error instanceof Error
              ? generate.error.message
              : "Generation failed. Please try again."
          }
          onRetry={() => generate.mutate()}
        />
      )}
      {generate.data?.__kind__ === "err" && (
        <ErrorNotice
          ocid="episodes.error_state"
          message={generate.data.err}
          onRetry={() => generate.mutate()}
        />
      )}

      {episodes.length === 0 ? (
        <div
          data-ocid="episodes.empty_state"
          className="rounded-xl border border-dashed border-border bg-card p-8 text-center"
        >
          <p className="font-display text-lg font-semibold">No episodes yet</p>
          <p className="mt-1 text-sm text-foreground/70">
            Generate your first episode once your universe exists.
          </p>
        </div>
      ) : (
        <EpisodeList episodes={episodes} />
      )}
    </section>
  );
}
