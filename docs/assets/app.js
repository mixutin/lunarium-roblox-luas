(function () {
  var doc = document.documentElement;
  var themeBtn = document.getElementById("themeBtn");

  // Theme toggle (persisted in localStorage; initial value applied inline in <head>).
  if (themeBtn) {
    themeBtn.addEventListener("click", function () {
      var next = doc.getAttribute("data-theme") === "dark" ? "light" : "dark";
      doc.setAttribute("data-theme", next);
      try { localStorage.setItem("lunarium-theme", next); } catch (e) {}
    });
  }

  // Mobile sidebar.
  var menuBtn = document.getElementById("menuBtn");
  var backdrop = document.getElementById("sidebarBackdrop");
  function closeSidebar() { document.body.classList.remove("sidebar-open"); }
  if (menuBtn) {
    menuBtn.addEventListener("click", function () {
      document.body.classList.toggle("sidebar-open");
    });
  }
  if (backdrop) backdrop.addEventListener("click", closeSidebar);
  document.querySelectorAll(".sidebar a").forEach(function (a) {
    a.addEventListener("click", closeSidebar);
  });

  // Sidebar search: filters navigation links live.
  var search = document.getElementById("navSearch");
  var noResults = document.getElementById("noResults");
  if (search) {
    var links = Array.prototype.slice.call(document.querySelectorAll(".nav-link"));
    var sections = Array.prototype.slice.call(document.querySelectorAll(".nav-section"));
    function applyFilter() {
      var q = search.value.trim().toLowerCase();
      var visibleTotal = 0;
      sections.forEach(function (section) {
        var visible = 0;
        section.querySelectorAll(".nav-link").forEach(function (link) {
          var match = !q || link.textContent.toLowerCase().indexOf(q) !== -1;
          link.style.display = match ? "" : "none";
          if (match) visible++;
        });
        section.style.display = visible > 0 ? "" : "none";
        visibleTotal += visible;
      });
      if (noResults) noResults.hidden = visibleTotal > 0;
    }
    search.addEventListener("input", applyFilter);
    document.addEventListener("keydown", function (ev) {
      if (ev.key === "/" && document.activeElement !== search && !/^(INPUT|TEXTAREA)$/.test((document.activeElement || {}).tagName || "")) {
        ev.preventDefault();
        search.focus();
      } else if (ev.key === "Escape" && document.activeElement === search) {
        search.value = "";
        applyFilter();
        search.blur();
      }
    });
  }
})();
