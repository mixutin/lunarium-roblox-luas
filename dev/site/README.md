# Docs site generator (GitBook-style)

The documentation website in `docs/` is generated from the markdown files in `dev/site/content/`:

```powershell
node dev/site/build_docs.mjs
```

What the generator does:

- Converts markdown to HTML (headings with anchors, tables, lists, code blocks, callouts, inline links/code/bold).
- Wraps every page in a GitBook-style layout: fixed top bar with search, collapsible left sidebar with grouped navigation, content column with right-hand "On this page" table of contents, previous/next pager and footer.
- Generates light and dark themes (`data-theme` + localStorage toggle), responsive mobile sidebar, live sidebar search (`/` focuses it).
- Rewrites site-internal `/...` links to relative paths so the site works from the GitHub Pages project base URL.
- Writes `docs/index.html`, per-page `docs/<slug>/index.html`, `docs/404.html`, `docs/sitemap.xml`, `docs/robots.txt` and `docs/.nojekyll`.
- Uses the static assets in `docs/assets/style.css` and `docs/assets/app.js`.

To add or edit documentation, change the markdown under `dev/site/content/` (and update `PAGES` in `build_docs.mjs` if you add a new page), run the generator and commit the result.

Markdown copies of the development docs live in `dev/docs/` and the blog is mirrored at the repository root as `BLOG.md`.
