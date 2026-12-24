import AccessControl "mo:caffeineai-authorization/access-control";
import Map "mo:core/Map";
import Nat "mo:core/Nat";
import Principal "mo:core/Principal";

module {
  type Character = { name : Text; personality : Text; role : Text };
  type Universe = {
    id : Nat;
    owner : Principal;
    name : Text;
    logline : Text;
    characters : [Character];
    powerSystem : Text;
    worldRules : [Text];
    createdAt : Int;
  };
  type ArcBeat = { episodeNumber : Nat; title : Text; premise : Text };
  type Arc = {
    id : Nat;
    owner : Principal;
    universeId : Nat;
    title : Text;
    summary : Text;
    beats : [ArcBeat];
    createdAt : Int;
  };
  type EpisodeStatus = { #draft; #scripted; #inProduction; #complete };
  type Episode = {
    id : Nat;
    owner : Principal;
    universeId : Nat;
    number : Nat;
    title : Text;
    summary : Text;
    script : Text;
    characterNotes : Text;
    scenes : [Text];
    status : EpisodeStatus;
    createdAt : Int;
    updatedAt : Int;
  };

  public type OldActor = {};

  public type NewActor = {
    accessControlState : AccessControl.AccessControlState;
    universes : Map.Map<Nat, Universe>;
    arcs : Map.Map<Nat, Arc>;
    episodes : Map.Map<Nat, Episode>;
    state : { var nextUniverseId : Nat; var nextArcId : Nat; var nextEpisodeId : Nat };
  };

  public func migration(_old : OldActor) : NewActor {
    {
      accessControlState = AccessControl.initState();
      universes = Map.empty();
      arcs = Map.empty();
      episodes = Map.empty();
      state = { var nextUniverseId = 0; var nextArcId = 0; var nextEpisodeId = 0 };
    };
  };
};
