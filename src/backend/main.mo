import AccessControl "mo:caffeineai-authorization/access-control";
import MixinAuthorization "mo:caffeineai-authorization/MixinAuthorization";
import Map "mo:core/Map";
import Nat "mo:core/Nat";
import Principal "mo:core/Principal";
import OQL "mo:caffeineai-oql";
import Expose "mo:caffeineai-oql/Expose";
import Entity "mo:caffeineai-oql/Entity";
import MapEntity "mo:caffeineai-oql/MapEntity";
import NatValue "mo:caffeineai-oql/NatValue";
import TextValue "mo:caffeineai-oql/TextValue";
import PrincipalValue "mo:caffeineai-oql/PrincipalValue";
import Types "types/studio";
import StudioApi "mixins/studio-api";
import ApiDocMixin "mixins/api-doc";

actor {
  let accessControlState : AccessControl.AccessControlState;
  let universes : Map.Map<Nat, Types.Universe>;
  let arcs : Map.Map<Nat, Types.Arc>;
  let episodes : Map.Map<Nat, Types.Episode>;
  let state : { var nextUniverseId : Nat; var nextArcId : Nat; var nextEpisodeId : Nat };

  include MixinAuthorization(accessControlState, null);
  include StudioApi(universes, arcs, episodes, state);
  include ApiDocMixin();

  transient let anyP = Principal.fromText("aaaaa-aa");

  include Expose({
    entities = [
      universes.toEntityManual("universe", "Universe", "id")
        .sample({
          id = 0; owner = anyP; name = ""; logline = "";
          characters = [{ name = ""; personality = ""; role = "" }];
          powerSystem = ""; worldRules = [""]; createdAt = 0;
        })
        .payload("id", func u = u.id)
        .payload("owner", func u = u.owner)
        .payload("name", func u = u.name)
        .payload("logline", func u = u.logline)
        .payload("characters", func u = u.characters.values().map(func c = c.name # " (" # c.role # ", " # c.personality # ")").join(" | "))
        .payload("powerSystem", func u = u.powerSystem)
        .payload("worldRules", func u = u.worldRules.values().join(" | "))
        .payload("createdAt", func u = u.createdAt)
        .ownedBy("owner")
        .scopedPerUser()
        .build(),
      arcs.toEntityManual("arc", "Arc", "id")
        .sample({
          id = 0; owner = anyP; universeId = 0; title = ""; summary = "";
          beats = [{ episodeNumber = 0; title = ""; premise = "" }]; createdAt = 0;
        })
        .payload("id", func a = a.id)
        .payload("owner", func a = a.owner)
        .payload("universeId", func a = a.universeId)
        .payload("title", func a = a.title)
        .payload("summary", func a = a.summary)
        .payload("beats", func a = a.beats.values().map(func b = b.episodeNumber.toText() # ". " # b.title # ": " # b.premise).join(" | "))
        .payload("createdAt", func a = a.createdAt)
        .ownedBy("owner")
        .scopedPerUser()
        .build(),
      OQL.Entity.manual<Types.Episode>("episode", func () = episodes.values(), "Episode", "id")
        .sample({
          id = 0; owner = anyP; universeId = 0; number = 0; title = ""; summary = ""; script = "";
          characterNotes = ""; scenes = [""]; status = #draft; createdAt = 0; updatedAt = 0;
        })
        .payload("id", func e = e.id)
        .payload("owner", func e = e.owner)
        .payload("universeId", func e = e.universeId)
        .payload("number", func e = e.number)
        .payload("title", func e = e.title)
        .payload("summary", func e = e.summary)
        .payload("script", func e = e.script)
        .payload("characterNotes", func e = e.characterNotes)
        .payload("scenes", func e = e.scenes.values().join(" | "))
        .payload("status", func e = switch e.status {
          case (#draft) "draft";
          case (#scripted) "scripted";
          case (#inProduction) "inProduction";
          case (#complete) "complete";
        })
        .payload("createdAt", func e = e.createdAt)
        .payload("updatedAt", func e = e.updatedAt)
        .ownedBy("owner")
        .scopedPerUser()
        .build(),
    ];
  });
};
