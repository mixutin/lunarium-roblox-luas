# Requests & Suggestions Board

Want a **new game** added to Lunarium, or a **feature suggestion** for an existing script? This board is powered by **GitHub Issues** right here in the repository — every request is a real issue you can 👍 vote on, comment on and follow.

[[BOARD]]

## How it works

1. **Submit** — click **Request a game** or **Suggest a feature** above. It opens a ready-made GitHub form (you need a free GitHub account). We also accept requests via [GitHub Issues](https://github.com/mixutin/lunarium-roblox-luas/issues/new/choose) directly.
2. **Vote** — open any request and add a 👍 reaction (or any emoji) on GitHub. The board sorts the most-upvoted open requests to the top.
3. **Discuss** — comment on an issue with extra details, mechanics, screenshots, or why you want it.
4. **Status labels** — we manage requests with GitHub labels:
   - `game-request` — a new game request
   - `feature-suggestion` — a script / tool / docs suggestion
   - `accepted` — planned to be built
   - `in-progress` — currently being worked on
   - `completed` — shipped (closed)
   - `declined` — not planned right now
5. Closed requests stay on GitHub; the board shows open requests by default.

## Guidelines

- **Search first** — check the board and GitHub issues so you don't post a duplicate; add a 👍 or comment to the existing issue instead.
- **One request per issue** — it keeps voting and status clear.
- **Be specific** — for game requests include the Roblox link or PlaceId and the features you want (auto farm, auto train, auto equip best, auto buy, upgrades, notifications, AFK loop, ESP, etc.). For features explain what it should do and why it is useful.
- **Keep it legal and respectful** — this project is for **educational purposes and learning only**. No spam, no slurs, no illegal content, no requests targeting games you are not allowed to inspect.
- **Use at your own risk** — Lunarium is not responsible for bans or account penalties; see the [Disclaimer](/disclaimer/).

## For developers

The board reads public issues straight from the GitHub API in your browser:

```
GET https://api.github.com/repos/mixutin/lunarium-roblox-luas/issues?state=open&per_page=100
```

It filters for open, non-pull-request issues with the `game-request` or `feature-suggestion` label, sorts by 👍 reaction count and caches the result for a few minutes so it stays fast and well inside GitHub's unauthenticated rate limit. Everything is static — no server, no database, no tracking. You can fork the repo and reuse the board for your own project (0BSD); see `dev/site/content/board.md`, `docs/assets/board.js` and `.github/ISSUE_TEMPLATE/` in the repository.
