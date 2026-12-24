# Project Guidance

## User Preferences

- Dark cinematic studio aesthetic with an electric violet accent, Space Grotesk headings and monospace script text.
- The studio is private to the signed-in owner; no other visitor sees any studio content or controls.

## Accepted Requirements

[Filled after each deployed build — what the user asked for and the build delivered]

## Verified Commands

- **typecheck**: `pnpm typecheck (frontend, from src/frontend); mops check (backend, from src/backend)`
- **fix**: `pnpm fix (frontend, from src/frontend); mops check --fix (backend, from src/backend)`
- **build**: `pnpm build (frontend, from src/frontend); mops build (backend, from src/backend)`

## Learnings

- Motoko: `else return` inside a try block skips code after the try; return a Result value instead so cleanup (like releasing a generation lock) always runs.
- moc 2.3.0 rejects `#predicate Char.isWhitespace`; use `#predicate(func c = Char.isWhitespace(c))`.
- OQL toEntity auto-derive fails on [Record] fields; use toEntityManual with .payload(...) per field, and give every row an owner Principal for .ownedBy + .scopedPerUser().
- jayson decodeField binary-searches sorted fields and is unreliable for custom-lambda decoders; a self-contained string-aware JSON scanner is more robust for model replies.
- Inference backend path: Config.fromEnv<system>() inside a shared method, model "router"; response content is ?Text.
- EpisodeStatus is a value enum in the generated bindings; import it as a value (not `import type`) when keying a lookup table.
