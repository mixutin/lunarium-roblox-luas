(function () {
  var root = document.getElementById("boardApp");
  if (!root) return;

  var REPO = "mixutin/lunarium-roblox-luas";
  var API = "https://api.github.com/repos/" + REPO + "/issues?state=open&per_page=100&sort=updated&direction=desc";
  var CACHE_KEY = "lunarium-board-cache-v1";
  var CACHE_TTL = 5 * 60 * 1000;
  var LABEL_GAME = "game-request";
  var LABEL_FEATURE = "feature-suggestion";
  var STATUS_LABELS = ["accepted", "in-progress", "completed", "declined"];

  var listEl = document.getElementById("boardList");
  var statusEl = document.getElementById("boardStatus");
  var refreshBtn = document.getElementById("boardRefresh");
  var tabs = Array.prototype.slice.call(root.querySelectorAll(".board-tab"));
  var state = { filter: "all", issues: [], loading: false, error: null, loadedAt: 0 };

  function esc(value) {
    return String(value == null ? "" : value)
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;");
  }

  function timeAgo(iso) {
    var t = Date.parse(iso);
    if (!t) return "";
    var s = Math.max(0, Math.floor((Date.now() - t) / 1000));
    if (s < 60) return "just now";
    var m = Math.floor(s / 60);
    if (m < 60) return m + "m ago";
    var h = Math.floor(m / 60);
    if (h < 24) return h + "h ago";
    var d = Math.floor(h / 24);
    if (d < 30) return d + "d ago";
    var mo = Math.floor(d / 30);
    if (mo < 12) return mo + "mo ago";
    return Math.floor(mo / 12) + "y ago";
  }

  function stripMarkdown(md) {
    return String(md || "")
      .replace(/<!--[\s\S]*?-->/g, " ")
      .replace(/\r?\n/g, " ")
      .replace(/^#{1,6}\s.*?(?=\s[A-Z])/g, " ")
      .replace(/###\s+[^#]*?(?=(?:###|$))/g, function (section) {
        // keep only the answer part after the heading line if it exists
        var parts = section.replace(/^###\s+/, "").split(/\s{2,}|\n/);
        return parts.length > 1 ? parts[parts.length - 1] : "";
      })
      .replace(/[#>*_`~\-\[\]()!]/g, " ")
      .replace(/\s+/g, " ")
      .trim();
  }

  function normalize(issue) {
    var labels = (issue.labels || []).map(function (l) { return typeof l === "string" ? l : l.name; });
    var kind = labels.indexOf(LABEL_GAME) !== -1 ? "game" : labels.indexOf(LABEL_FEATURE) !== -1 ? "feature" : null;
    if (!kind) return null;
    var status = null;
    for (var i = 0; i < STATUS_LABELS.length; i++) {
      if (labels.indexOf(STATUS_LABELS[i]) !== -1) { status = STATUS_LABELS[i]; break; }
    }
    var body = String(issue.body || "")
      .replace(/<!--[\s\S]*?-->/g, "")
      .replace(/###\s+[^\n]+\n+/g, " ")
      .replace(/^\s*[-*]\s+\[[ xX]\].*$/gm, " ")
      .replace(/\r?\n/g, " ")
      .replace(/[*_`>#]/g, "")
      .replace(/\s+/g, " ")
      .trim();
    return {
      number: issue.number,
      title: issue.title || "(no title)",
      url: issue.html_url,
      user: issue.user && issue.user.login ? issue.user.login : "unknown",
      avatar: issue.user && issue.user.avatar_url ? issue.user.avatar_url : "",
      created: issue.created_at,
      updated: issue.updated_at,
      comments: issue.comments || 0,
      up: (issue.reactions && issue.reactions["+1"]) || 0,
      totalReactions: (issue.reactions && issue.reactions.total_count) || 0,
      kind: kind,
      status: status,
      body: body.slice(0, 190)
    };
  }

  function counts() {
    return {
      all: state.issues.length,
      game: state.issues.filter(function (i) { return i.kind === "game"; }).length,
      feature: state.issues.filter(function (i) { return i.kind === "feature"; }).length
    };
  }

  function setStatus(text, isError) {
    if (!statusEl) return;
    statusEl.textContent = text;
    statusEl.className = "board-status" + (isError ? " error" : "");
  }

  function cardHtml(issue) {
    var kindLabel = issue.kind === "game" ? "Game request" : "Feature suggestion";
    var statusHtml = issue.status
      ? '<span class="board-status-pill status-' + esc(issue.status) + '">' + esc(issue.status.replace("-", " ")) + "</span>"
      : "";
    var excerpt = issue.body ? '<p class="board-excerpt">' + esc(issue.body) + (issue.body.length >= 190 ? "…" : "") + "</p>" : "";
    return (
      '<article class="board-card">' +
        '<div class="board-card-head">' +
          '<div class="board-badges">' +
            '<span class="board-badge ' + issue.kind + '">' + kindLabel + "</span>" +
            statusHtml +
          "</div>" +
          '<span class="board-votes" title="👍 reactions on GitHub">👍 <strong>' + issue.up + "</strong></span>" +
        "</div>" +
        '<h3 class="board-card-title"><a href="' + esc(issue.url) + '" target="_blank" rel="noopener">' + esc(issue.title) + "</a></h3>" +
        excerpt +
        '<div class="board-meta">' +
          (issue.avatar ? '<img class="board-avatar" src="' + esc(issue.avatar) + '&s=40" alt="" loading="lazy" width="18" height="18">' : "") +
          "<span>@" + esc(issue.user) + "</span>" +
          "<span>· opened " + esc(timeAgo(issue.created)) + "</span>" +
          '<span>· <a href="' + esc(issue.url) + '#issuecomment-' + issue.number + '" target="_blank" rel="noopener">💬 ' + issue.comments + " comment" + (issue.comments === 1 ? "" : "s") + "</a></span>" +
          '<a class="board-card-link" href="' + esc(issue.url) + '" target="_blank" rel="noopener">Vote / comment on GitHub ↗</a>' +
        "</div>" +
      "</article>"
    );
  }

  function emptyHtml() {
    return (
      '<div class="board-empty">' +
        "<h3>" + (state.filter === "all" ? "No requests yet" : state.filter === "game" ? "No game requests yet" : "No feature suggestions yet") + "</h3>" +
        "<p>Be the first to post one on GitHub — it will show up here for everyone to vote on.</p>" +
        '<div class="board-empty-actions">' +
          '<a class="board-btn primary" href="https://github.com/' + REPO + '/issues/new?template=game-request.yml" target="_blank" rel="noopener">Request a game</a>' +
          '<a class="board-btn" href="https://github.com/' + REPO + '/issues/new?template=feature-suggestion.yml" target="_blank" rel="noopener">Suggest a feature</a>' +
        "</div>" +
      "</div>"
    );
  }

  function render() {
    var c = counts();
    root.querySelectorAll(".board-count").forEach(function (el) {
      el.textContent = String(c[el.getAttribute("data-count")] || 0);
    });
    tabs.forEach(function (tab) {
      tab.classList.toggle("active", tab.getAttribute("data-filter") === state.filter);
    });

    if (state.loading && !state.issues.length) {
      if (listEl) listEl.innerHTML = '<div class="board-skeleton">Loading requests…</div>';
      return;
    }

    var items = state.issues.filter(function (i) { return state.filter === "all" || i.kind === state.filter; });
    items.sort(function (a, b) {
      if (b.up !== a.up) return b.up - a.up;
      return Date.parse(b.updated || b.created) - Date.parse(a.updated || a.created);
    });

    if (listEl) {
      listEl.innerHTML = items.length ? items.map(cardHtml).join("") : emptyHtml();
    }

    if (state.error) {
      setStatus("Could not load live issues from GitHub (" + state.error + "). You can still browse and submit requests directly on GitHub.", true);
    } else if (state.loading) {
      setStatus("Refreshing from GitHub…", false);
    } else if (state.loadedAt) {
      setStatus(c.all + " open request" + (c.all === 1 ? "" : "s") + " · updated " + timeAgo(new Date(state.loadedAt).toISOString()) + " · sorted by 👍 votes", false);
    }
  }

  function load(force) {
    if (state.loading) return;
    var cached = null;
    try { cached = JSON.parse(localStorage.getItem(CACHE_KEY) || "null"); } catch (e) {}
    if (!force && cached && Array.isArray(cached.issues) && Date.now() - cached.t < CACHE_TTL) {
      state.issues = cached.issues;
      state.loadedAt = cached.t;
      state.error = null;
      render();
      return;
    }
    state.loading = true;
    state.error = null;
    render();
    fetch(API, { headers: { Accept: "application/vnd.github+json" } })
      .then(function (res) {
        if (!res.ok) throw new Error("GitHub API error " + res.status);
        return res.json();
      })
      .then(function (data) {
        if (!Array.isArray(data)) throw new Error("Unexpected response");
        var issues = [];
        data.forEach(function (issue) {
          if (issue.pull_request) return;
          var n = normalize(issue);
          if (n) issues.push(n);
        });
        state.issues = issues;
        state.loading = false;
        state.loadedAt = Date.now();
        try { localStorage.setItem(CACHE_KEY, JSON.stringify({ t: state.loadedAt, issues: issues })); } catch (e) {}
        render();
      })
      .catch(function (err) {
        state.loading = false;
        state.error = (err && err.message) ? err.message : "network error";
        if (!state.issues.length) state.loadedAt = 0;
        render();
        if (!state.issues.length && listEl) {
          listEl.innerHTML =
            '<div class="board-empty"><h3>Could not load the live board</h3>' +
            "<p>Open the requests directly on GitHub:</p>" +
            '<div class="board-empty-actions">' +
              '<a class="board-btn primary" href="https://github.com/' + REPO + '/issues?q=is%3Aissue+is%3Aopen+label%3Agame-request" target="_blank" rel="noopener">Game requests on GitHub</a>' +
              '<a class="board-btn" href="https://github.com/' + REPO + '/issues?q=is%3Aissue+is%3Aopen+label%3Afeature-suggestion" target="_blank" rel="noopener">Feature suggestions on GitHub</a>' +
              '<a class="board-btn ghost" href="https://github.com/' + REPO + '/issues/new/choose" target="_blank" rel="noopener">Submit a request</a>' +
            "</div></div>";
        }
      });
  }

  tabs.forEach(function (tab) {
    tab.addEventListener("click", function () {
      state.filter = tab.getAttribute("data-filter") || "all";
      render();
    });
  });
  if (refreshBtn) {
    refreshBtn.addEventListener("click", function () {
      try { localStorage.removeItem(CACHE_KEY); } catch (e) {}
      load(true);
    });
  }
  load(false);
})();
