# Design Brief

## Direction

Anime Story Studio — a cinematic, dark-first private writing room where the owner architects a universe and drafts episode scripts.

## Tone

Refined cinematic dark: deep charcoal surfaces, generous breathing room, one electric-violet accent. Calm and readable, never neon or garish.

## Differentiation

A film-credits feel — oversized display headings, hairline-bordered panels that stack like production cards, and script text set in monospace like a shooting script on a director's desk.

## Color Palette

| Token      | OKLCH (dark)     | Role                              |
| ---------- | ---------------- | --------------------------------- |
| background | 0.145 0.006 300  | Near-black studio canvas          |
| foreground | 0.94 0.008 300  | Primary text                      |
| card       | 0.185 0.008 300  | Panel / card surfaces             |
| primary    | 0.66 0.24 300    | Electric-violet accent (CTAs)     |
| accent     | 0.66 0.24 300    | Active states, highlights         |
| muted      | 0.24 0.01 300    | Secondary fills, quiet sections   |
| success    | 0.7 0.16 155     | Complete / Scripted status        |
| warning    | 0.8 0.15 72      | In production status              |
| destructive| 0.63 0.2 22      | Errors, retry states              |

## Typography

- Display: Space Grotesk — app title, section headings, episode titles, stat numbers
- Body: General Sans — labels, descriptions, buttons, UI copy
- Mono: JetBrains Mono — full script text, principal short-form, scene markers
- Scale: hero `text-4xl md:text-6xl font-bold tracking-tight`; h2 `text-2xl md:text-3xl font-bold`; label `text-xs font-semibold uppercase tracking-[0.18em] text-muted-foreground`; body `text-base text-foreground/80`

## Elevation & Depth

Layered surfaces: background < card < popover, separated by hairline borders (`border-border`) and soft `shadow-subtle`; `shadow-elevated` only for expanded detail panels and the sign-in card.

## Structural Zones

| Zone    | Background            | Border                  | Notes                                              |
| ------- | --------------------- | ----------------------- | -------------------------------------------------- |
| Header  | bg-card               | border-b                | Sticky; app name left, principal + sign-out right  |
| Content | bg-background         | —                       | Max-w-6xl centered; sections separated by space-y-8 |
| Stats   | bg-card panels        | border                  | 4-up grid on desktop, 2-up mobile                   |
| Footer  | bg-muted/40           | border-t                | Quiet ownership note, muted text                    |

## Spacing & Rhythm

Sections gap `space-y-8 md:space-y-10`; card padding `p-5 md:p-6`; micro-spacing `gap-2`/`gap-3`; page padding `px-4 md:px-8 py-8`.

## Component Patterns

- Buttons: primary = violet `bg-primary text-primary-foreground rounded-md px-4 py-2 font-medium`, hover `bg-primary/90`; secondary = `variant="outline"` hairline; ghost for row actions.
- Cards: `rounded-xl bg-card border shadow-subtle`; empty states use dashed `border-dashed` inside.
- Badges: pill `rounded-full px-2.5 py-0.5 text-xs font-medium`; Draft = muted, Scripted = primary/violet, In production = warning, Complete = success.

## Motion

- Entrance: sections `animate-fade-up` 0.4s on mount.
- Hover: cards lift border to `border-primary/40`, buttons transition-smooth 0.3s.
- Decorative: `animate-pulse-soft` on the "Generating…" status dot; spinner on pending generation.

## Copy (exact)

- Gate title: "Anime Story Studio" · subtitle: "A private studio for the owner — architect a universe and write its episodes."
- Gate button: "Sign in to your studio"
- Header: "Anime Story Studio" · "Signed in" · "Sign out"
- Stats: "Episodes" · "Draft" · "Scripted" · "In production" · "Complete"
- Universe empty: "No universe yet" / "Seed a genre or theme and generate your story universe to begin." · input placeholder "e.g. a cyberpunk academy where memories are currency" · button "Generate universe"
- Universe headings: "Story universe" · "Logline" · "Characters" · "Power system" · "World rules" · "Arc plan"
- Arc empty: "No arc planned yet" · button "Plan arc"
- Episodes heading: "Episodes" · empty "No episodes yet" / "Generate your first episode once your universe exists."
- Episode row action: "View script" / "Hide script"
- Detail labels: "Story summary" · "Character notes" · "Scenes" · "Script"
- Controls: "Generate next episode" · pending "Generating…" · progress "Writing episode {n}…" · error "Generation failed. Please try again." · retry "Retry"
- Sign-in error: "Sign-in failed. Please try again."

## Constraints

- Dark-first only; do not build a light theme toggle.
- No upload, scheduling, analytics, voice, video, or thumbnail surfaces.
- Accent is reserved for primary actions, active states, and the Scripted badge — not decoration.

## Signature Detail

The full script renders in a monospace "shooting script" block on a subtly darker inset surface with a violet left rule — the one place the studio feels like a real production document.
