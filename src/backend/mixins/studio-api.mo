/// Public API for the owner-only anime story & script studio.
///
/// Every method is owner-scoped by the caller principal. Anonymous callers get
/// empty results or `#err`. AI generation runs on the backend path via the
/// Caffeine Inference client; a failed generation never saves or marks an
/// episode complete.
import Map "mo:core/Map";
import Nat "mo:core/Nat";
import Principal "mo:core/Principal";
import Runtime "mo:core/Runtime";
import Time "mo:core/Time";
import Result "mo:core/Result";
import Types "../types/studio";
import Common "../types/common";
import StudioLib "../lib/studio";
import { fromEnv } "mo:caffeineai-inference-client/Config";
import ChatApi "mo:caffeineai-inference-client/Apis/ChatApi";
import ChatCompletionRequest "mo:caffeineai-inference-client/Models/ChatCompletionRequest";
import ChatCompletionRequestMessageOneOf2 "mo:caffeineai-inference-client/Models/ChatCompletionRequestMessageOneOf2";

mixin (
  universes : Map.Map<Nat, Types.Universe>,
  arcs : Map.Map<Nat, Types.Arc>,
  episodes : Map.Map<Nat, Types.Episode>,
  state : { var nextUniverseId : Nat; var nextArcId : Nat; var nextEpisodeId : Nat },
) {
  // Per-caller in-flight guard so a duplicate concurrent generation is rejected
  // instead of producing two records. Transient: rebuilt on every start.
  transient let busy = Map.empty<Principal, Bool>();

  func requireCaller(caller : Principal) {
    if (caller.isAnonymous()) Runtime.trap("Sign in to use the studio");
  };

  func begin(caller : Principal) : Bool {
    if (busy.get(caller) == ?true) return false;
    busy.add(caller, true);
    true;
  };

  func end(caller : Principal) {
    busy.remove(caller);
  };

  func runChat<system>(prompt : Text) : async* Text {
    let config = fromEnv<system>();
    let userMessage = ChatCompletionRequestMessageOneOf2.JSON.init({
      content = #string(prompt);
      role = #user;
    });
    let req = ChatCompletionRequest.JSON.init({
      messages = [#user(userMessage)];
      model = "router";
    });
    let resp = await* ChatApi.createChatCompletion(config, req);
    if (resp.choices.size() == 0) {
      Runtime.trap("Inference returned no choices");
    };
    resp.choices[0].message.content
      ?? Runtime.trap("Inference returned no text content");
  };

  func findUniverse(caller : Principal) : ?Types.Universe {
    universes.values().find(func u = u.owner == caller);
  };

  func findArc(caller : Principal, universeId : Nat) : ?Types.Arc {
    arcs.values().find(func a = a.universeId == universeId);
  };

  func ownedEpisodes(caller : Principal) : [Types.Episode] {
    let own = universes.values().filter(func u = u.owner == caller).map(func u = u.id).toArray();
    episodes.values().filter(func e = own.any(func id = id == e.universeId)).toArray();
  };

  // ── Story architect ────────────────────────────────────────────────────

  public shared ({ caller }) func generateUniverse(seed : Text) : async Result.Result<Nat, Text> {
    requireCaller(caller);
    if (not begin(caller)) return #err("A generation is already running for this account");
    // The lock is released on every exit path: the body returns a Result value
    // (never an early `return`), and `end` runs after the await completes.
    let result = try {
      let raw = await* runChat<system>(StudioLib.universePrompt(seed));
      switch (StudioLib.parseUniverse(raw)) {
        case null { #err("Could not parse the generated universe") };
        case (?data) {
          let id = state.nextUniverseId;
          state.nextUniverseId := id + 1;
          universes.add(id, StudioLib.newUniverse(id, caller, data, Time.now()));
          #ok(id);
        };
      };
    } catch e {
      #err("Universe generation failed: " # e.message());
    };
    end(caller);
    result;
  };

  public query ({ caller }) func getUniverse() : async ?Types.Universe {
    if (caller.isAnonymous()) return null;
    findUniverse(caller);
  };

  public shared ({ caller }) func generateArc() : async Result.Result<Nat, Text> {
    requireCaller(caller);
    let ?u = findUniverse(caller) else return #err("Generate a universe first");
    if (not begin(caller)) return #err("A generation is already running for this account");
    let result = try {
      let raw = await* runChat<system>(StudioLib.arcPrompt(u));
      switch (StudioLib.parseArc(raw)) {
        case null { #err("Could not parse the generated arc") };
        case (?data) {
          let id = state.nextArcId;
          state.nextArcId := id + 1;
          arcs.add(id, StudioLib.newArc(id, caller, u.id, data, Time.now()));
          #ok(id);
        };
      };
    } catch e {
      #err("Arc generation failed: " # e.message());
    };
    end(caller);
    result;
  };

  public query ({ caller }) func getArc() : async ?Types.Arc {
    if (caller.isAnonymous()) return null;
    switch (findUniverse(caller)) {
      case (?u) { findArc(caller, u.id) };
      case null { null };
    };
  };

  // ── Episode scriptwriter ───────────────────────────────────────────────

  public shared ({ caller }) func generateEpisode() : async Result.Result<Nat, Text> {
    requireCaller(caller);
    let ?u = findUniverse(caller) else return #err("Generate a universe first");
    if (not begin(caller)) return #err("A generation is already running for this account");
    let result = try {
      let prior = ownedEpisodes(caller).sort(func (a, b) = Nat.compare(a.number, b.number));
      let nextNumber = prior.size() + 1;
      let arc = findArc(caller, u.id);
      let raw = await* runChat<system>(StudioLib.episodePrompt(u, arc, prior, nextNumber));
      switch (StudioLib.parseEpisode(raw)) {
        case null { #err("Could not parse the generated episode") };
        case (?data) {
          let id = state.nextEpisodeId;
          state.nextEpisodeId := id + 1;
          episodes.add(id, StudioLib.newEpisode(id, caller, u.id, nextNumber, data, Time.now()));
          #ok(id);
        };
      };
    } catch e {
      #err("Episode generation failed: " # e.message());
    };
    end(caller);
    result;
  };

  public query ({ caller }) func listEpisodes() : async [Types.Episode] {
    if (caller.isAnonymous()) return [];
    ownedEpisodes(caller).sort(func (a, b) = Nat.compare(a.number, b.number));
  };

  public query ({ caller }) func getEpisode(id : Nat) : async ?Types.Episode {
    if (caller.isAnonymous()) return null;
    ownedEpisodes(caller).find(func e = e.id == id);
  };

  public query ({ caller }) func getEpisodeCount() : async Nat {
    if (caller.isAnonymous()) return 0;
    ownedEpisodes(caller).size();
  };

  public query ({ caller }) func getEpisodeStatusCounts() : async [(Types.EpisodeStatus, Nat)] {
    if (caller.isAnonymous()) return [];
    let eps = ownedEpisodes(caller);
    let statuses : [Types.EpisodeStatus] = [#draft, #scripted, #inProduction, #complete];
    statuses.map(func s = (s, eps.filter(func e = e.status == s).size()));
  };
};
