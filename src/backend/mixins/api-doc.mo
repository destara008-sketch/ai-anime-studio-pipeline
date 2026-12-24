/// Static behavioral API documentation for the studio backend.
mixin () {
  public query func getApiDoc() : async Text {
    "# Anime Story & Script Studio API\n\n"
    # "## Purpose\n"
    # "An owner-only studio that AI-generates an original anime universe, plans a multi-episode arc, and writes episode scripts with continuity. All content is generated on the backend via Caffeine Inference and persisted.\n\n"
    # "## Authentication\n"
    # "Every generation method requires a signed-in (non-anonymous) caller. The frontend pins an Internet Identity derivation origin published at `/.well-known/ii-derivation-origin`; an agent holding the user's II authorization derives the correct per-app principal against that origin (e.g. `icp identity link web <name> --app <host>`). Such a delegation acts with the user's full authority until it expires.\n\n"
    # "## Authorization / owner scoping\n"
    # "All data is scoped to the caller principal. `getUniverse`, `getArc`, `listEpisodes`, `getEpisode`, `getEpisodeCount`, `getEpisodeStatusCounts` return only the caller's own records; anonymous callers receive `null`, `[]`, or `0`. Generation methods trap for anonymous callers.\n\n"
    # "## Units and encoding\n"
    # "Timestamps (`createdAt`, `updatedAt`) are `Int` nanoseconds since the Unix epoch (`Time.now()`). IDs (`id`, `universeId`) are `Nat`. `EpisodeStatus` is a variant: `#draft`, `#scripted`, `#inProduction`, `#complete`.\n\n"
    # "## Methods\n"
    # "- `generateUniverse(seed : Text) : Result<Nat, Text>` — generates and saves a universe; returns its id.\n"
    # "- `getUniverse() : ?Universe` — the caller's universe.\n"
    # "- `generateArc() : Result<Nat, Text>` — plans an arc for the caller's universe; returns its id.\n"
    # "- `getArc() : ?Arc` — the caller's arc.\n"
    # "- `generateEpisode() : Result<Nat, Text>` — writes the next episode (first-person narration, hook, dialogue, suspense, cliffhanger), referencing prior episodes and arc beats; saves with status `#scripted`; returns its id.\n"
    # "- `listEpisodes() : [Episode]` — caller's episodes ordered by `number` ascending.\n"
    # "- `getEpisode(id : Nat) : ?Episode` — one episode or `null`.\n"
    # "- `getEpisodeCount() : Nat` — number of episodes.\n"
    # "- `getEpisodeStatusCounts() : [(EpisodeStatus, Nat)]` — counts per status.\n\n"
    # "## Lifecycle and polling\n"
    # "Generation is synchronous: the update call returns only after the model reply is parsed and saved. There is no separate job to poll; the returned `#ok(id)` means the record is persisted. A failed generation returns `#err(message)` and saves nothing.\n\n"
    # "## Retry safety\n"
    # "Generation is not idempotent: each successful call creates a new record. A concurrent duplicate generation for the same caller is rejected with `#err`. Retrying after `#err` is safe because nothing was saved.\n\n"
    # "## Errors and gotchas\n"
    # "Generation returns `#err` when the model reply cannot be parsed as strict JSON; content is never fabricated. `generateArc` and `generateEpisode` require a universe first. Inference credential failures surface as traps.\n";
  };
};
