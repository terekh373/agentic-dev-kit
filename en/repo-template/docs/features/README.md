# Feature map

What the product can do, where it is in the code and how to verify it. The map by folders and state owners is in
`CLAUDE.md`.

## How to use it
1. Find the affected features in the index.
2. Read only their files.
3. Open only the code they list; big files — by ranges or through `scout`.
4. Whatever is not in the map — find it by search, then add it to the map.

## Feature file format
`docs/features/<name>.md` (Latin letters, kebab-case), up to ~60 lines, sections in this order:
"What it does", "How the user gets there", "Where in the code" (paths, types, methods; no line numbers),
"How to verify" (no check — say so and add a backlog line),
"Pitfalls" (each with a link to a contract or ADR; not written without a source),
"Owners" (a link to `CLAUDE.md`, no retelling).

## Rules
- Paths are written from the repository root and must exist (a verify step checks this).
- A task that changes a feature's behavior, files or check updates its file (and the index) in the same branch.
- The check only catches broken paths and gaps in the index, not outdated meaning.

## Index
| feature | file | about |
|---|---|---|
| <Feature> | `docs/features/<name>.md` | <one line> |
