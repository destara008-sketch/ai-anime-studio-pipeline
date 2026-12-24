/// Domain logic for the owner-only anime story & script studio.
///
/// Pure helpers: prompt construction, robust JSON parsing of model replies,
/// and record construction. No actor state lives here; the mixin owns storage.
import Array "mo:core/Array";
import Char "mo:core/Char";
import List "mo:core/List";
import Nat "mo:core/Nat";
import Nat32 "mo:core/Nat32";
import Principal "mo:core/Principal";
import Text "mo:core/Text";
import Types "../types/studio";
import Common "../types/common";

module {
  // ── Prompt construction ────────────────────────────────────────────────

  public func universePrompt(seed : Text) : Text {
    "You are an original anime story architect. Invent a completely ORIGINAL anime universe. "
    # "Never copy, reference, or reuse the name, characters, or plot of any existing anime. "
    # "The user's seed idea is: \"" # seed # "\".\n\n"
    # "Respond with a SINGLE JSON object and nothing else: no prose, no explanation, "
    # "no markdown, and no code fences. The object must match exactly this shape:\n"
    # "{\"name\": string, \"logline\": string, "
    # "\"characters\": [{\"name\": string, \"personality\": string, \"role\": string}], "
    # "\"powerSystem\": string, \"worldRules\": [string]}\n"
    # "Provide 3 to 5 characters and 3 to 6 world rules. Output only the JSON object.";
  };

  public func arcPrompt(u : Types.Universe) : Text {
    "You are an original anime story architect planning a multi-episode arc for this universe.\n"
    # "Universe: " # u.name # "\n"
    # "Logline: " # u.logline # "\n"
    # "Characters: " # charactersText(u.characters) # "\n"
    # "Power system: " # u.powerSystem # "\n"
    # "World rules: " # u.worldRules.values().join("; ") # "\n\n"
    # "Respond with a SINGLE JSON object and nothing else: no prose, no explanation, "
    # "no markdown, and no code fences. The object must match exactly this shape:\n"
    # "{\"title\": string, \"summary\": string, "
    # "\"beats\": [{\"episodeNumber\": number, \"title\": string, \"premise\": string}]}\n"
    # "Provide 3 to 6 beats with ascending episodeNumber starting at 1. Output only the JSON object.";
  };

  public func episodePrompt(
    u : Types.Universe,
    arc : ?Types.Arc,
    priorEpisodes : [Types.Episode],
    nextNumber : Nat,
  ) : Text {
    let arcText = switch (arc) {
      case (?a) {
        "Arc: " # a.title # " — " # a.summary # "\n"
        # "Arc beats: " # a.beats.values().map(func b = b.episodeNumber.toText() # ". " # b.title # ": " # b.premise).join(" | ") # "\n"
      };
      case null { "No arc planned yet; write a self-contained episode.\n" };
    };
    let priorText = if (priorEpisodes.size() == 0) {
      "This is the first episode; there are no prior events.\n";
    } else {
      "Previously, in earlier episodes (keep continuity and reference these events):\n"
      # priorEpisodes.values().map(func e = "Episode " # e.number.toText() # " — " # e.title # ": " # e.summary).join("\n") # "\n";
    };
    "You are an original anime scriptwriter writing episode " # nextNumber.toText() # " of this universe.\n"
    # "Universe: " # u.name # "\n"
    # "Logline: " # u.logline # "\n"
    # "Characters: " # charactersText(u.characters) # "\n"
    # "Power system: " # u.powerSystem # "\n"
    # "World rules: " # u.worldRules.values().join("; ") # "\n"
    # arcText # priorText # "\n"
    # "Write the episode as FIRST-PERSON PROTAGONIST NARRATION. It must open with a hook, "
    # "include dialogue, build suspense, and end on a cliffhanger.\n"
    # "Respond with a SINGLE JSON object and nothing else: no prose, no explanation, "
    # "no markdown, and no code fences. The object must match exactly this shape:\n"
    # "{\"title\": string, \"summary\": string, \"script\": string, "
    # "\"characterNotes\": string, \"scenes\": [string]}\n"
    # "Output only the JSON object.";
  };

  func charactersText(cs : [Types.Character]) : Text {
    cs.values().map(func c = c.name # " (" # c.role # ", " # c.personality # ")").join("; ");
  };

  // ── Robust JSON extraction ─────────────────────────────────────────────

  /// A minimal JSON value tree, parsed by a string-aware scanner so that
  /// braces, brackets and quotes inside string values (dialogue, narration)
  /// never confuse the structure.
  type JValue = {
    #JNull;
    #JBool : Bool;
    #JNum : Text; // raw numeric lexeme, converted on demand
    #JStr : Text;
    #JArr : [JValue];
    #JObj : [(Text, JValue)];
  };

  /// Strip markdown code fences and surrounding prose, returning the first
  /// balanced JSON object substring, or null when none is found.
  public func extractJsonObject(raw : Text) : ?Text {
    let chars = raw.chars().toArray();
    let n = chars.size();
    // Find the first '{' that begins a balanced object.
    var i = 0;
    while (i < n) {
      if (chars[i] == '{') {
        switch (matchBrace(chars, i)) {
          case (?e) {
            let buf = List.empty<Char>();
            var k = i;
            while (k <= e) {
              buf.add(chars[k]);
              k += 1;
            };
            return ?Text.fromIter(buf.values());
          };
          case null {};
        };
      };
      i += 1;
    };
    null;
  };

  /// Given the index of an opening '{', return the index of its matching '}'
  /// (string-aware: tracks in-string state and backslash escapes), or null.
  func matchBrace(chars : [Char], openIdx : Nat) : ?Nat {
    var depth = 0;
    var i = openIdx;
    var inStr = false;
    var escaped = false;
    let n = chars.size();
    while (i < n) {
      let c = chars[i];
      if (inStr) {
        if (escaped) { escaped := false }
        else if (c == '\\') { escaped := true }
        else if (c == '\"') { inStr := false };
      } else {
        if (c == '\"') { inStr := true }
        else if (c == '{') { depth += 1 }
        else if (c == '}') {
          depth -= 1;
          if (depth == 0) { return ?i };
        };
      };
      i += 1;
    };
    null;
  };

  // ── JSON value parser ──────────────────────────────────────────────────

  /// Parse a JSON document into a `JValue`, or null when it is malformed.
  func parseJson(text : Text) : ?JValue {
    let chars = text.chars().toArray();
    let n = chars.size();
    var pos = 0;
    let result = parseValue(chars, n, pos);
    switch (result) {
      case null { null };
      case (?(v, next)) {
        pos := skipWs(chars, n, next);
        if (pos != n) { null } else { ?v };
      };
    };
  };

  func skipWs(chars : [Char], n : Nat, start : Nat) : Nat {
    var i = start;
    while (i < n and chars[i].isWhitespace()) { i += 1 };
    i;
  };

  func parseValue(chars : [Char], n : Nat, start : Nat) : ?(JValue, Nat) {
    let i = skipWs(chars, n, start);
    if (i >= n) { return null };
    switch (chars[i]) {
      case '{' { parseObject(chars, n, i) };
      case '[' { parseArray(chars, n, i) };
      case '\"' {
        switch (parseString(chars, n, i)) {
          case (?(s, next)) { ?(#JStr(s), next) };
          case null { null };
        };
      };
      case 't' { if (matchWord(chars, n, i, "true")) { ?(#JBool(true), i + 4) } else { null } };
      case 'f' { if (matchWord(chars, n, i, "false")) { ?(#JBool(false), i + 5) } else { null } };
      case 'n' { if (matchWord(chars, n, i, "null")) { ?(#JNull, i + 4) } else { null } };
      case _ { parseNumber(chars, n, i) };
    };
  };

  func matchWord(chars : [Char], n : Nat, start : Nat, word : Text) : Bool {
    let w = word.chars().toArray();
    if (start + w.size() > n) { return false };
    var k = 0;
    while (k < w.size()) {
      if (chars[start + k] != w[k]) { return false };
      k += 1;
    };
    true;
  };

  func parseObject(chars : [Char], n : Nat, openIdx : Nat) : ?(JValue, Nat) {
    var i = skipWs(chars, n, openIdx + 1);
    let fields = List.empty<(Text, JValue)>();
    if (i < n and chars[i] == '}') { return ?(#JObj(fields.toArray()), i + 1) };
    loop {
      i := skipWs(chars, n, i);
      if (i >= n or chars[i] != '\"') { return null };
      let ?(key, afterKey) = parseString(chars, n, i) else return null;
      i := skipWs(chars, n, afterKey);
      if (i >= n or chars[i] != ':') { return null };
      let ?(value, afterVal) = parseValue(chars, n, i + 1) else return null;
      fields.add((key, value));
      i := skipWs(chars, n, afterVal);
      if (i >= n) { return null };
      if (chars[i] == ',') { i += 1 }
      else if (chars[i] == '}') { return ?(#JObj(fields.toArray()), i + 1) }
      else { return null };
    };
  };

  func parseArray(chars : [Char], n : Nat, openIdx : Nat) : ?(JValue, Nat) {
    var i = skipWs(chars, n, openIdx + 1);
    let items = List.empty<JValue>();
    if (i < n and chars[i] == ']') { return ?(#JArr(items.toArray()), i + 1) };
    loop {
      let ?(value, afterVal) = parseValue(chars, n, i) else return null;
      items.add(value);
      i := skipWs(chars, n, afterVal);
      if (i >= n) { return null };
      if (chars[i] == ',') { i += 1 }
      else if (chars[i] == ']') { return ?(#JArr(items.toArray()), i + 1) }
      else { return null };
    };
  };

  /// Parse a JSON string starting at the opening quote; returns the decoded
  /// text and the index just past the closing quote.
  func parseString(chars : [Char], n : Nat, openIdx : Nat) : ?(Text, Nat) {
    var i = openIdx + 1;
    let buf = List.empty<Char>();
    while (i < n) {
      let c = chars[i];
      if (c == '\"') { return ?(Text.fromIter(buf.values()), i + 1) };
      if (c == '\\') {
        if (i + 1 >= n) { return null };
        let e = chars[i + 1];
        switch (e) {
          case '\"' { buf.add('\"'); i += 2 };
          case '\\' { buf.add('\\'); i += 2 };
          case '/' { buf.add('/'); i += 2 };
          case 'b' { buf.add('\u{08}'); i += 2 };
          case 'f' { buf.add('\u{0C}'); i += 2 };
          case 'n' { buf.add('\n'); i += 2 };
          case 'r' { buf.add('\r'); i += 2 };
          case 't' { buf.add('\t'); i += 2 };
          case 'u' {
            if (i + 5 >= n) { return null };
            let code = hex4(chars, i + 2);
            switch (code) {
              case null { return null };
              case (?cp) {
                // Encode the code point as UTF-8 characters.
                if (cp < 0x80) {
                  buf.add(cp.toChar());
                } else if (cp < 0x800) {
                  buf.add(Nat32.toChar(0xC0 + (cp / 0x40)));
                  buf.add(Nat32.toChar(0x80 + (cp % 0x40)));
                } else {
                  buf.add(Nat32.toChar(0xE0 + (cp / 0x1000)));
                  buf.add(Nat32.toChar(0x80 + ((cp / 0x40) % 0x40)));
                  buf.add(Nat32.toChar(0x80 + (cp % 0x40)));
                };
                i += 6;
              };
            };
          };
          case _ { return null };
        };
      } else {
        buf.add(c);
        i += 1;
      };
    };
    null;
  };

  func hex4(chars : [Char], start : Nat) : ?Nat32 {
    var value : Nat32 = 0;
    var k = 0;
    while (k < 4) {
      let d = hexDigit(chars[start + k]);
      switch (d) {
        case null { return null };
        case (?v) { value := value * 16 + v };
      };
      k += 1;
    };
    ?value;
  };

  func hexDigit(c : Char) : ?Nat32 {
    let code = c.toNat32();
    if (code >= 0x30 and code <= 0x39) { ?(code - 0x30) }
    else if (code >= 0x41 and code <= 0x46) { ?(code - 0x41 + 10) }
    else if (code >= 0x61 and code <= 0x66) { ?(code - 0x61 + 10) }
    else { null };
  };

  func parseNumber(chars : [Char], n : Nat, start : Nat) : ?(JValue, Nat) {
    var i = start;
    let buf = List.empty<Char>();
    while (i < n) {
      let c = chars[i];
      if (c.isDigit() or c == '-' or c == '+' or c == '.' or c == 'e' or c == 'E') {
        buf.add(c);
        i += 1;
      } else {
        break;
      };
    };
    if (buf.size() == 0) { return null };
    ?(#JNum(Text.fromIter(buf.values())), i);
  };

  // ── Field extraction helpers ───────────────────────────────────────────

  func findField(fields : [(Text, JValue)], names : [Text]) : ?JValue {
    for (name in names.values()) {
      for ((k, v) in fields.values()) {
        if (k == name) { return ?v };
      };
    };
    null;
  };

  /// Text under the first present key among `names`, defaulting to `fallback`.
  func textOr(fields : [(Text, JValue)], names : [Text], fallback : Text) : Text {
    switch (findField(fields, names)) {
      case (?#JStr(s)) { s };
      case (?#JNum(num)) { num };
      case _ { fallback };
    };
  };

  /// Array of text under the first present key among `names`.
  func textArrayOr(fields : [(Text, JValue)], names : [Text]) : [Text] {
    switch (findField(fields, names)) {
      case (?#JArr(items)) {
        items.filterMap(func (item) : ?Text {
          switch (item) {
            case (#JStr(s)) { ?s };
            case (#JNum(num)) { ?num };
            case _ { null };
          };
        });
      };
      case _ { [] };
    };
  };

  /// Array of objects under the first present key among `names`.
  func objectArrayOr(fields : [(Text, JValue)], names : [Text]) : [[(Text, JValue)]] {
    switch (findField(fields, names)) {
      case (?#JArr(items)) {
        items.filterMap(func (item) : ?[(Text, JValue)] {
          switch (item) {
            case (#JObj(fs)) { ?fs };
            case _ { null };
          };
        });
      };
      case _ { [] };
    };
  };

  /// Nat under the first present key among `names`, accepting JSON numbers or
  /// numeric strings.
  func natOr(fields : [(Text, JValue)], names : [Text], fallback : Nat) : Nat {
    switch (findField(fields, names)) {
      case (?#JNum(num)) { num.toNat() ?? fallback };
      case (?#JStr(s)) { s.trim(#predicate(func c = c.isWhitespace())).toNat() ?? fallback };
      case _ { fallback };
    };
  };

  // ── Parsers ────────────────────────────────────────────────────────────

  public type UniverseData = {
    name : Text;
    logline : Text;
    characters : [Types.Character];
    powerSystem : Text;
    worldRules : [Text];
  };

  public func parseUniverse(raw : Text) : ?UniverseData {
    let ?jsonText = extractJsonObject(raw) else return null;
    let ?(#JObj(fields)) = parseJson(jsonText) else return null;
    let name = textOr(fields, ["name", "title", "universe"], "");
    let logline = textOr(fields, ["logline", "summary", "description"], "");
    let powerSystem = textOr(fields, ["powerSystem", "power_system", "powers", "power"], "");
    let worldRules = textArrayOr(fields, ["worldRules", "world_rules", "rules"]);
    let characters = objectArrayOr(fields, ["characters", "cast"]).map(
      func (cf) : Types.Character {
        {
          name = textOr(cf, ["name", "character"], "");
          personality = textOr(cf, ["personality", "description", "traits"], "");
          role = textOr(cf, ["role", "archetype"], "");
        };
      }
    );
    if (characters.size() == 0) { return null };
    ?{ name; logline; characters; powerSystem; worldRules };
  };

  public type ArcData = {
    title : Text;
    summary : Text;
    beats : [Types.ArcBeat];
  };

  public func parseArc(raw : Text) : ?ArcData {
    let ?jsonText = extractJsonObject(raw) else return null;
    let ?(#JObj(fields)) = parseJson(jsonText) else return null;
    let title = textOr(fields, ["title", "arc", "name"], "");
    let summary = textOr(fields, ["summary", "logline", "description"], "");
    let parsedBeats = objectArrayOr(fields, ["beats", "episodes", "arcBeats", "arc_beats"]).map(
      func (bf) : Types.ArcBeat {
        {
          episodeNumber = natOr(bf, ["episodeNumber", "episode_number", "number", "episode", "ep"], 0);
          title = textOr(bf, ["title", "name"], "");
          premise = textOr(bf, ["premise", "summary", "description"], "");
        };
      }
    );
    // Never fail when a JSON object with at least a title was recovered: fall
    // back to a single beat derived from the title/summary.
    if (title == "" and summary == "" and parsedBeats.size() == 0) { return null };
    let beats = if (parsedBeats.size() == 0) {
      [{
        episodeNumber = 1;
        title = if (title == "") { "Episode 1" } else { title };
        premise = summary;
      }];
    } else {
      parsedBeats;
    };
    ?{ title; summary; beats };
  };

  public type EpisodeData = {
    title : Text;
    summary : Text;
    script : Text;
    characterNotes : Text;
    scenes : [Text];
  };

  public func parseEpisode(raw : Text) : ?EpisodeData {
    let ?jsonText = extractJsonObject(raw) else return null;
    let ?(#JObj(fields)) = parseJson(jsonText) else return null;
    let title = textOr(fields, ["title", "name", "episodeTitle"], "");
    let summary = textOr(fields, ["summary", "logline", "description"], "");
    let script = textOr(fields, ["script", "narration", "body", "text"], "");
    let characterNotes = textOr(fields, ["characterNotes", "character_notes", "characters", "notes"], "");
    let parsedScenes = textArrayOr(fields, ["scenes", "sceneDescriptions", "scene_descriptions"]);
    // Never fail when a JSON object with at least a title was recovered: fall
    // back to a single scene derived from the title/summary.
    if (title == "" and summary == "" and script == "") { return null };
    let scenes = if (parsedScenes.size() == 0) {
      [if (summary == "") { title } else { summary }];
    } else {
      parsedScenes;
    };
    ?{ title; summary; script; characterNotes; scenes };
  };

  // ── Record construction ────────────────────────────────────────────────

  public func newUniverse(id : Common.Id, owner : Principal, d : UniverseData, now : Common.Timestamp) : Types.Universe {
    {
      id; owner;
      name = d.name; logline = d.logline; characters = d.characters;
      powerSystem = d.powerSystem; worldRules = d.worldRules;
      createdAt = now;
    };
  };

  public func newArc(id : Common.Id, owner : Principal, universeId : Common.Id, d : ArcData, now : Common.Timestamp) : Types.Arc {
    { id; owner; universeId; title = d.title; summary = d.summary; beats = d.beats; createdAt = now };
  };

  public func newEpisode(
    id : Common.Id,
    owner : Principal,
    universeId : Common.Id,
    number : Nat,
    d : EpisodeData,
    now : Common.Timestamp,
  ) : Types.Episode {
    {
      id; owner; universeId; number;
      title = d.title; summary = d.summary; script = d.script;
      characterNotes = d.characterNotes; scenes = d.scenes;
      status = #scripted;
      createdAt = now; updatedAt = now;
    };
  };
};
