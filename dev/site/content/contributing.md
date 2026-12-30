# Contributing

**Pull requests are welcome!** Lunarium is free software (0BSD) and contributions of any size are appreciated — new features, new games, docs, tools, OpenCode skills or bug fixes.

## Ways to contribute

- **Request a game or suggest a feature** on the [community board](/board/) (powered by GitHub Issues). Vote on existing requests with 👍, or pick up an `accepted` issue and open a PR.
- **Add features** to a script in `games/` (new automation, notifications, quality-of-life options).
- **Add a new game:** create `games/<game>.lua`, register it in `hub.lua` (`GAMES[placeId] = { Name = "...", Path = "/games/<game>.lua" }`) and add a docs page.
- **Improve the docs site** in `docs/` or the markdown sources in `dev/site/content/` and `dev/docs/`.
- **Add dev tooling** in `dev/tools/` (publish helpers, dumpers, decompilers, probes, skills).
- **Report bugs** with steps to reproduce, game/place, executor and logs if possible.

## Guidelines

1. **Published scripts are comment-free.** The repo contains the clean files; the publish tool strips comments automatically from the development source.
2. **Follow the existing script structure:** WindUI menu, wider window, top scrollable tabs, tab/section layout, status paragraphs updated from dedicated loops, per-game config name, public API under `getgenv().LunariumSpace`.
3. **Active automation toggles never auto-start from a saved config** and never save as active. (The single intentional exception is Fisch's `nukeAutoBalance`, a default-on passive guard requested by users.)
4. **No loading animations and no "AI" mentions** in the scripts or website.
5. **Update `CHANGELOG.md`** when you add a feature, a game or significant docs/tools.
6. **Test live** in the real game with [Project Frost](https://projectfrost.live/) (free) or [Volt](https://volt.rs/) (paid) before opening the PR.
7. **Raw URLs matter:** published scripts load from `raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/...`; the site in `docs/` is served by GitHub Pages. Do not break those paths.
8. **Decompilation docs:** publish mechanics, payload formats and explanations — never paste or redistribute third-party game source code.

## Pull request

- Describe what changed and why.
- Mention the game and version you tested in.
- One feature or fix per pull request if possible.

By contributing you agree that your contribution is released under the repository's **0BSD** license. Thank you!
