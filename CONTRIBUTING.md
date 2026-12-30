# Contributing to Lunarium

Thanks for wanting to help! Pull requests are welcome — whether you want to add features to existing scripts, contribute a script for a new game, improve the website or fix a bug.

## Ways to contribute

- **Add features** to an existing script in `games/` (for example new ESP options, combat tools or quality-of-life toggles).
- **Add a new game**: create `games/<game>.lua` and register it in `hub.lua` with its `PlaceId`, display name and path.
- **Improve the site** in `docs/` (layout, pages, search keywords, accessibility).
- **Report bugs** with steps to reproduce and which game you were playing.

## Guidelines

1. Keep scripts comment-free in the published files (the repo contains the clean, published scripts only).
2. Follow the existing structure of the script you are editing (WindUI menu, tab/section layout, defaults, presets, config persistence).
3. Automation toggles must never auto-start from a saved config.
4. Update `CHANGELOG.md` when you add a feature or a new game.
5. Test your change in the live game before opening the pull request.

## Pull request

- Describe what changed and why.
- Mention the game and version you tested in.
- One feature or fix per pull request if possible.

Thank you for contributing!
