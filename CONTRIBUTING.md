# Contributing to Lunarium

Thanks for wanting to help! **Pull requests are welcome** — add features to existing scripts, contribute a script for a new game, improve the docs/website, add dev tools or fix bugs. Everything in this repository is free software under **0BSD** (copy, modify, redistribute, no attribution needed).

## Ways to contribute

- **Request a game or suggest a feature** on the [community board](https://mixutin.github.io/lunarium-roblox-luas/board/) (powered by GitHub Issues). Vote on existing requests with 👍, or pick up an `accepted` issue and open a PR.
- **Add features** to a script in `games/` (for example new automation, better notifications or quality-of-life toggles).
- **Add a new game**: create `games/<game>.lua` and register it in `hub.lua` with its `PlaceId`, display name and path. Add a docs page for it.
- **Improve the docs site** in `docs/` or the markdown docs in `dev/docs/` (layout, search keywords, accessibility, technical notes).
- **Add development tooling** in `dev/tools/` (publish pipeline, dumpers, decompilers, probe scripts, OpenCode skills).
- **Report bugs** with steps to reproduce, which game/place you were playing and which executor you used.

## Guidelines

1. Keep published scripts comment-free (the repo contains clean, comment-stripped files). Keep source comments in the development source if you work from a separate source file; our publish tool strips them automatically.
2. Follow the existing structure (WindUI menu, top scrollable tabs, wide window, tab/section layout, defaults, presets, config persistence).
3. **Active automation toggles must never auto-start from a saved config** and must never save as active. The one intentional exception in Fisch is the user-requested "auto balance nuke" toggle, which defaults to on because it is a passive guard that only reacts when the Nuke minigame starts.
4. Keep the UI free of "AI" mentions and loading animations.
5. Update `CHANGELOG.md` when you add a feature, a game or a significant doc change.
6. Test your change in the live game using Project Frost (free, https://projectfrost.live/) or Volt (paid, https://volt.rs/) before opening the pull request.
7. Published scripts are loaded from `raw.githubusercontent.com`; the site in `docs/` is served by GitHub Pages. Do not break the raw URLs.

## Pull request

- Describe what changed and why.
- Mention the game and version you tested in.
- One feature or fix per pull request if possible.

## License

By contributing you agree that your contribution is released under the repository's **0BSD** license. Thank you!
