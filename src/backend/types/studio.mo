/// Shared types for the owner-only anime story & script studio.
///
/// Every record is owner-scoped by `Principal`. The backend filters all reads
/// and writes by the caller principal, so one user can never read or mutate
/// another user's universe, arc or episodes.
///
/// ## Public method contract (implemented by the implementation task)
///
/// All methods require a signed-in (non-anonymous) caller. Anonymous callers
/// are rejected (trap) or receive an empty result. Only the caller's own
/// records are ever returned or mutated.
///
/// ```motoko
/// // Story architect
/// public shared ({ caller }) func generateUniverse(seed : Text) : async Result.Result<Nat, Text>;
/// public query func getUniverse() : async ?Universe;
/// public shared ({ caller }) func generateArc() : async Result.Result<Nat, Text>;
/// public query func getArc() : async ?Arc;
///
/// // Episode scriptwriter
/// public shared ({ caller }) func generateEpisode() : async Result.Result<Nat, Text>;
/// public query func listEpisodes() : async [Episode];
/// public query func getEpisode(id : Nat) : async ?Episode;
/// public query func getEpisodeCount() : async Nat;
/// public query func getEpisodeStatusCounts() : async [(EpisodeStatus, Nat)];
///
/// // API documentation (static Markdown)
/// public query func getApiDoc() : async Text;
/// ```
///
/// ### Rules
/// - `generateUniverse` AI-generates an original anime universe (name, logline,
///   characters with personalities, power system, world rules) from `seed` and
///   saves it for the caller; returns the new universe id.
/// - `generateArc` AI-plans a multi-episode arc (title, summary, beats with
///   episode numbers/premises) for the caller's universe, referencing the
///   universe's characters and rules; returns the new arc id.
/// - `generateEpisode` AI-writes the next episode for the caller's universe:
///   title, story summary, first-person protagonist narration script with an
///   opening hook, dialogue, suspense and a closing cliffhanger, character notes
///   and scene descriptions. It references prior episodes' events and the arc
///   beats to keep continuity. Saves the episode and returns its id.
/// - `listEpisodes` returns the caller's episodes ordered by `number` ascending
///   (newest number last).
/// - `getEpisode` returns one of the caller's episodes, or `null`.
/// - `getEpisodeCount` returns the caller's episode count.
/// - `getEpisodeStatusCounts` returns counts per status for the caller's
///   episodes.
/// - AI generation uses the Caffeine Inference extension on the BACKEND path
///   (canister HTTPS outcall) because the generated content is persisted and
///   must be trusted. No API key, no model picker, no key settings surface.
/// - Generation failures return `#err` with a readable message and never
///   fabricate content or mark an episode complete.
/// - OQL entities for universes, arcs and episodes are declared with owner
///   scoping so the `schema` / `execute` query methods expose them.
import Common "../types/common";

module {
  /// A character in the universe.
  public type Character = {
    name : Text;
    personality : Text;
    role : Text;
  };

  /// The owner's anime universe: the continuity root for arcs and episodes.
  public type Universe = {
    id : Common.Id;
    owner : Principal;
    name : Text;
    logline : Text;
    characters : [Character];
    powerSystem : Text;
    worldRules : [Text];
    createdAt : Common.Timestamp;
  };

  /// One beat of a multi-episode arc.
  public type ArcBeat = {
    episodeNumber : Nat;
    title : Text;
    premise : Text;
  };

  /// A multi-episode story arc planned for a universe.
  public type Arc = {
    id : Common.Id;
    owner : Principal;
    universeId : Common.Id;
    title : Text;
    summary : Text;
    beats : [ArcBeat];
    createdAt : Common.Timestamp;
  };

  /// Production status of an episode. A failed generation must never be marked
  /// `#complete`.
  public type EpisodeStatus = {
    #draft;
    #scripted;
    #inProduction;
    #complete;
  };

  /// A generated episode belonging to a universe.
  public type Episode = {
    id : Common.Id;
    owner : Principal;
    universeId : Common.Id;
    number : Nat;
    title : Text;
    summary : Text;
    script : Text;
    characterNotes : Text;
    scenes : [Text];
    status : EpisodeStatus;
    createdAt : Common.Timestamp;
    updatedAt : Common.Timestamp;
  };
};
