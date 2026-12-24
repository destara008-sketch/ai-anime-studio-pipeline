import type { Universe } from "@/backend";
import { ErrorNotice } from "@/components/studio/ErrorNotice";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { useGenerateUniverse } from "@/hooks/useQueries";
import { Loader2, Sparkles } from "lucide-react";
import { useState } from "react";

export function UniversePanel({ universe }: { universe: Universe | null }) {
  const generate = useGenerateUniverse();
  const [seed, setSeed] = useState("");

  if (universe) {
    return <UniverseDetail universe={universe} />;
  }

  const handleSubmit = (event: React.FormEvent) => {
    event.preventDefault();
    const value = seed.trim();
    if (!value || generate.isPending) return;
    generate.mutate(value);
  };

  return (
    <section
      aria-labelledby="universe-heading"
      data-ocid="universe.section"
      className="animate-fade-up rounded-xl border border-border bg-card p-5 shadow-subtle md:p-6"
    >
      <h2
        id="universe-heading"
        className="font-display text-2xl font-bold md:text-3xl"
      >
        Story universe
      </h2>
      <div className="mt-4 rounded-lg border border-dashed border-border p-6">
        <p className="font-display text-lg font-semibold">No universe yet</p>
        <p className="mt-1 text-sm text-foreground/70">
          Seed a genre or theme and generate your story universe to begin.
        </p>
        <form onSubmit={handleSubmit} className="mt-5 flex flex-col gap-3">
          <div className="flex flex-col gap-2">
            <Label htmlFor="universe-seed">Genre or theme seed</Label>
            <Input
              id="universe-seed"
              data-ocid="universe.seed_input"
              value={seed}
              onChange={(event) => setSeed(event.target.value)}
              placeholder="e.g. a cyberpunk academy where memories are currency"
              disabled={generate.isPending}
              autoComplete="off"
            />
          </div>
          <div>
            <Button
              type="submit"
              data-ocid="universe.generate_button"
              disabled={generate.isPending || seed.trim().length === 0}
            >
              {generate.isPending ? (
                <>
                  <Loader2 className="animate-spin" aria-hidden="true" />
                  Building your universe…
                </>
              ) : (
                <>
                  <Sparkles aria-hidden="true" />
                  Generate universe
                </>
              )}
            </Button>
          </div>
        </form>
        {generate.isPending && (
          <p
            data-ocid="universe.loading_state"
            className="mt-3 text-sm text-muted-foreground"
          >
            Building your universe…
          </p>
        )}
        {generate.isError && (
          <div className="mt-4">
            <ErrorNotice
              ocid="universe.error_state"
              message={
                generate.error instanceof Error
                  ? generate.error.message
                  : "Generation failed. Please try again."
              }
              onRetry={() => generate.mutate(seed.trim())}
            />
          </div>
        )}
        {generate.data?.__kind__ === "err" && (
          <div className="mt-4">
            <ErrorNotice
              ocid="universe.error_state"
              message={generate.data.err}
              onRetry={() => generate.mutate(seed.trim())}
            />
          </div>
        )}
      </div>
    </section>
  );
}

function UniverseDetail({ universe }: { universe: Universe }) {
  return (
    <section
      aria-labelledby="universe-heading"
      data-ocid="universe.section"
      className="animate-fade-up rounded-xl border border-border bg-card p-5 shadow-subtle md:p-6"
    >
      <h2
        id="universe-heading"
        className="font-display text-2xl font-bold md:text-3xl"
      >
        Story universe
      </h2>
      <p className="mt-1 font-display text-xl font-semibold text-gradient-primary">
        {universe.name}
      </p>

      <div className="mt-5">
        <p className="text-xs font-semibold uppercase tracking-[0.18em] text-muted-foreground">
          Logline
        </p>
        <p className="mt-1 text-base text-foreground/80">{universe.logline}</p>
      </div>

      <div className="mt-6 grid gap-6 md:grid-cols-2">
        <div>
          <p className="text-xs font-semibold uppercase tracking-[0.18em] text-muted-foreground">
            Characters
          </p>
          <ul className="mt-2 space-y-3">
            {universe.characters.map((character) => (
              <li
                key={character.name}
                className="rounded-lg border border-border/70 bg-background/40 p-3"
              >
                <p className="font-display font-semibold">
                  {character.name}
                  <span className="ml-2 text-xs font-normal uppercase tracking-wider text-primary">
                    {character.role}
                  </span>
                </p>
                <p className="mt-1 text-sm text-foreground/70">
                  {character.personality}
                </p>
              </li>
            ))}
          </ul>
        </div>

        <div className="space-y-6">
          <div>
            <p className="text-xs font-semibold uppercase tracking-[0.18em] text-muted-foreground">
              Power system
            </p>
            <p className="mt-1 text-sm text-foreground/80">
              {universe.powerSystem}
            </p>
          </div>
          <div>
            <p className="text-xs font-semibold uppercase tracking-[0.18em] text-muted-foreground">
              World rules
            </p>
            <ul className="mt-2 space-y-1.5">
              {universe.worldRules.map((rule) => (
                <li
                  key={rule}
                  className="flex gap-2 text-sm text-foreground/80"
                >
                  <span aria-hidden="true" className="text-primary">
                    —
                  </span>
                  <span>{rule}</span>
                </li>
              ))}
            </ul>
          </div>
        </div>
      </div>
    </section>
  );
}
