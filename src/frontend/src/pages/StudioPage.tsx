import { SignInButton } from "@/components/InternetIdentity";
import { ArcPanel } from "@/components/studio/ArcPanel";
import { EpisodesSection } from "@/components/studio/EpisodesSection";
import { StatsRow } from "@/components/studio/StatsRow";
import { UniversePanel } from "@/components/studio/UniversePanel";
import {
  useArc,
  useEpisodeCount,
  useEpisodeStatusCounts,
  useEpisodes,
  useUniverse,
} from "@/hooks/useQueries";
import { useInternetIdentity } from "@caffeineai/core-infrastructure";

function shortPrincipal(principal: string): string {
  if (principal.length <= 12) return principal;
  return `${principal.slice(0, 5)}…${principal.slice(-4)}`;
}

export default function StudioPage() {
  const { identity } = useInternetIdentity();
  const principal = identity?.getPrincipal().toText() ?? "";

  const universe = useUniverse();
  const arc = useArc();
  const episodes = useEpisodes();
  const count = useEpisodeCount();
  const statusCounts = useEpisodeStatusCounts();

  return (
    <div className="min-h-dvh bg-background text-foreground">
      <header className="sticky top-0 z-10 border-b border-border bg-card">
        <div className="mx-auto flex max-w-6xl items-center justify-between gap-4 px-4 py-4 md:px-8">
          <h1 className="font-display text-xl font-bold tracking-tight md:text-2xl">
            Anime Story Studio
          </h1>
          <div className="flex items-center gap-3">
            <span
              data-ocid="header.principal"
              className="hidden font-mono text-xs text-muted-foreground sm:inline"
              title={principal}
            >
              {shortPrincipal(principal)}
            </span>
            <SignInButton className="rounded-md border border-input px-3 py-1.5 text-sm font-medium transition-smooth hover:bg-accent hover:text-accent-foreground focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-2" />
          </div>
        </div>
      </header>

      <main
        data-ocid="studio.page"
        className="mx-auto max-w-6xl space-y-8 px-4 py-8 md:space-y-10 md:px-8"
      >
        <StatsRow total={count.data ?? 0n} counts={statusCounts.data ?? []} />

        <div className="grid gap-6 lg:grid-cols-2">
          <UniversePanel universe={universe.data ?? null} />
          {universe.data ? <ArcPanel arc={arc.data ?? null} /> : null}
        </div>

        <EpisodesSection
          episodes={episodes.data ?? []}
          hasUniverse={!!universe.data}
        />
      </main>

      <footer className="border-t border-border bg-muted/40">
        <div className="mx-auto max-w-6xl px-4 py-6 text-xs text-muted-foreground md:px-8">
          <p>
            A private studio for the owner — your universe, arcs and scripts
            stay with your Internet Identity.
          </p>
          <p className="mt-2">
            © {new Date().getFullYear()}. Built with love using{" "}
            <a
              href={`https://caffeine.ai?utm_source=caffeine-footer&utm_medium=referral&utm_content=${encodeURIComponent(window.location.hostname)}`}
              target="_blank"
              rel="noreferrer"
              className="underline underline-offset-2 hover:text-foreground"
            >
              caffeine.ai
            </a>
          </p>
        </div>
      </footer>
    </div>
  );
}
