// 進度網頁「時間軸」：依日期比例排，可以切換 天／週／月 縮放（切換時有放大縮小的動畫）。
// 線的上面是立案結論的里程碑，下面是每天合併的更新（同一天收成一張卡片，可以展開）。
// 上面的大時間軸有一個框，標出下面時間軸現在看到的日期範圍。
// 資料在 <script id="tl-data">，由 dashboard.py 產生。
(function () {
  var D = JSON.parse(document.getElementById("tl-data").textContent);
  var box = document.getElementById("tl");
  if (!box) return;
  var ZOOM = { day: 260, week: 34, month: 8 };  // 每天幾個像素
  var GAP = 10, STEM = 14;
  var DAY = 86400000;
  var WEEK = ["日", "一", "二", "三", "四", "五", "六"];
  var zoom = localStorage.getItem("tl-zoom") || "day";
  if (!ZOOM[zoom]) zoom = "day";
  var PX = ZOOM[zoom];
  var opened = JSON.parse(sessionStorage.getItem("tl-open") || "[]");
  var reduceMotion = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  function t(s) { return Date.UTC(+s.slice(0, 4), +s.slice(5, 7) - 1, +s.slice(8, 10)); }
  function iso(ms) { return new Date(ms).toISOString().slice(0, 10); }
  function md(s) { var d = new Date(t(s)); return (d.getUTCMonth() + 1) + "/" + d.getUTCDate(); }
  var t0 = t(D.start) - 3 * DAY, t1 = t(D.end) + 4 * DAY;
  function x(s) { return ((t(s) - t0) / DAY + 0.5) * PX; }  // 那一天的正中間
  function compact() { return zoom !== "day"; }  // 週、月：卡片只留標題，點了放大到「天」
  function cardW() { return compact() ? 150 : 236; }
  function el(tag, cls, html) { var e = document.createElement(tag); if (cls) e.className = cls; if (html != null) e.innerHTML = html; return e; }
  function esc(s) { return String(s).replace(/[&<>"]/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]; }); }

  function itemHtml(it) {
    var tag = it.label ? '<span class="badge ' + it.status + '">' + esc(it.label) + "</span>"
      : '<span class="cat ' + it.cat + '">' + (D.catIcons[it.cat] || "") + esc(it.catName) + "</span>";
    return '<li><i class="dot" style="background:' + it.color + '"></i><div><div class="it-top">' +
      '<b style="color:' + it.color + '">' + esc(it.person) + "</b>" + tag + (it.time ? '<span class="soft">' + it.time + "</span>" : "") +
      '</div><a href="' + esc(it.url) + '" class="it-text">' + esc(it.text) + "</a></div></li>";
  }

  function listHtml(items, key) {
    var SHOW = 3, open = opened.indexOf(key) >= 0;
    var html = '<ul class="tl-items">' + items.map(function (it, i) {
      return i < SHOW || open ? itemHtml(it) : "";
    }).join("") + "</ul>";
    if (items.length > SHOW) {
      html += '<button class="more-btn" data-key="' + key + '">' + (open ? "收起" : "再看 " + (items.length - SHOW) + " 則") + "</button>";
    }
    return html;
  }

  function dayCard(g) {
    var d = new Date(t(g.day));
    var who = {};
    g.items.forEach(function (it) { who[it.person] = it.color; });
    var dots = Object.keys(who).map(function (p) { return '<i class="dot" style="background:' + who[p] + '" title="' + esc(p) + '"></i>'; }).join("");
    var c = el("article", "tl-card day" + (compact() ? " compact" : ""),
      '<div class="tc-head"><b>' + md(g.day) + (compact() ? "" : "（" + WEEK[d.getUTCDay()] + "）") + "</b>" +
      '<span class="n">' + g.items.length + " 次更新</span>" + dots + "</div>" + (compact() ? "" : listHtml(g.items, g.day)));
    c.dataset.day = g.day;
    return { el: c, at: g.day };
  }

  function pointCard(p, state) {
    var goal = "";
    if (p.goalStatus) {
      var ok = p.goalStatus.done >= p.goalStatus.total;
      goal = '<p class="goal ' + (ok ? "ok" : "") + '"><a href="#content">內容量 ' + p.goalStatus.done + "/" + p.goalStatus.total + " 項達標</a></p>";
    }
    var mark = state === "next" ? '<svg class="spark-ic" width="14" height="14" viewBox="0 0 24 24"><path d="M12 1C12.6 7.4 16.6 11.4 23 12C16.6 12.6 12.6 16.6 12 23C11.4 16.6 7.4 12.6 1 12C7.4 11.4 11.4 7.4 12 1Z"/></svg>' : "";
    var items = compact() ? "" : '<ul class="pt-items">' + p.items.map(function (s) { return "<li>" + esc(s) + "</li>"; }).join("") + "</ul>";
    var c = el("article", "tl-card point " + state + (compact() ? " compact" : ""),
      '<div class="tc-head">' + mark + "<b>" + esc(p.title) + '</b><span class="n">' + esc(p.when) + "</span></div>" + items + goal);
    c.dataset.day = p.at;
    return { el: c, at: p.at };
  }

  var inner, axisEl, todayLine, live = [];

  // 卡片依位置由左到右放，跟左邊已經放好、會重疊的卡片錯開（往外疊一層）
  function stack(area, cards, up) {
    var placed = [], H = 0;
    cards.forEach(function (c) {
      var cx = x(c.at), left = cx - STEM;
      c.el.style.left = left + "px";
      c.el.style.width = cardW() + "px";
      area.appendChild(c.el);
      var h = c.el.offsetHeight, off = 0;
      placed.forEach(function (p) {
        if (left < p.right + GAP && p.left < left + cardW() + GAP) off = Math.max(off, p.off + p.h + GAP);
      });
      placed.push({ left: left, right: left + cardW(), off: off, h: h, at: c.at, el: c.el });
      H = Math.max(H, off + h);
    });
    H += 18;
    area.style.height = H + "px";
    placed.forEach(function (p) {
      var stem = el("i", "stem");
      stem.style.left = x(p.at) + "px";
      if (up) {
        p.el.style.top = (H - p.off - p.h - 18) + "px";
        stem.style.top = (H - p.off - 18) + "px";
      } else {
        p.el.style.top = (p.off + 18) + "px";
        stem.style.top = "0px";
      }
      stem.style.height = (p.off + 18) + "px";
      area.insertBefore(stem, area.firstChild);
      live.push({ el: p.el, stem: stem, at: p.at });
    });
  }

  function axis() {
    var a = el("div", "tl-axis");
    D.phases.forEach(function (ph) {
      var b = el("div", "band" + (t(ph.end) < t(D.today) ? " done" : (t(ph.start) <= t(D.today) ? " now" : "")), "<span>" + esc(ph.name) + "</span>");
      b.style.left = (x(ph.start) - PX / 2) + "px";
      b.style.width = ((t(ph.end) - t(ph.start)) / DAY + 1) * PX + "px";
      a.appendChild(b);
    });
    a.appendChild(el("div", "line"));
    var past = el("div", "line past");
    past.style.width = x(D.today) + "px";
    a.appendChild(past);
    // 刻度的疏密跟著縮放走（動畫中間也是），日期不會擠在一起
    var mode = PX >= 100 ? "day" : (PX >= 16 ? "week" : "month");
    for (var ms = t0; ms <= t1; ms += DAY) {
      var d = new Date(ms), s = iso(ms), first = d.getUTCDate() === 1;
      var label = "";
      if (mode === "day") label = first ? (d.getUTCMonth() + 1) + " 月" : md(s);
      else if (mode === "week") label = first ? (d.getUTCMonth() + 1) + " 月" : (d.getUTCDay() === 1 ? md(s) : "");
      else label = first ? (d.getUTCMonth() + 1) + " 月" : (d.getUTCDate() === 15 ? "15" : "");
      if (mode === "month" && !label) continue;
      var tick = el("span", "tick" + (first ? " month" : "") + (label ? "" : " minor") + (d.getUTCDay() === 0 || d.getUTCDay() === 6 ? " weekend" : ""), label ? "<b>" + label + "</b>" : "");
      tick.style.left = x(s) + "px";
      a.appendChild(tick);
    }
    D.days.forEach(function (g) {
      var dot = el("i", "day-dot");
      dot.style.left = x(g.day) + "px";
      var size = Math.min(20, 8 + g.items.length);
      dot.style.width = dot.style.height = size + "px";
      a.appendChild(dot);
    });
    D.points.forEach(function (p) {
      var m = el("i", "pt-mark" + (t(p.at) < t(D.today) ? " past" : ""));
      m.style.left = x(p.at) + "px";
      a.appendChild(m);
    });
    var today = el("div", "today-chip", "今天 " + md(D.today));
    today.style.left = x(D.today) + "px";
    a.appendChild(today);
    return a;
  }

  function setButtons(name) {
    document.querySelectorAll(".zoom button").forEach(function (b) { b.classList.toggle("on", b.dataset.zoom === name); });
  }

  function render() {
    var keepTop = box.scrollTop;
    box.innerHTML = "";
    live = [];
    inner = el("div", "tl-inner");
    inner.style.width = ((t1 - t0) / DAY) * PX + "px";
    box.appendChild(inner);
    var top = el("div", "tl-area up"), bottom = el("div", "tl-area down");
    inner.appendChild(top);
    axisEl = axis();
    inner.appendChild(axisEl);
    inner.appendChild(bottom);

    var next = D.points.filter(function (p) { return t(p.at) >= t(D.today); })[0];
    stack(top, D.points.map(function (p) {
      return pointCard(p, t(p.at) < t(D.today) ? "past" : (p === next ? "next" : "later"));
    }), true);

    var cards = D.days.map(dayCard);
    if (D.work.length) {
      cards.push({ el: el("article", "tl-card work", '<div class="tc-head"><b>進行中</b><span class="n">' + D.work.length + " 件</span></div>" +
        '<ul class="tl-items">' + D.work.map(itemHtml).join("") + "</ul>"), at: D.today });
    }
    if (D.older) {
      cards.unshift({ el: el("article", "tl-card older", "更早還有 " + D.older + " 次更新"), at: D.start });
    }
    cards.sort(function (a, b) { return t(a.at) - t(b.at); });
    stack(bottom, cards, false);

    todayLine = el("i", "today-line");
    todayLine.style.left = x(D.today) + "px";
    inner.appendChild(todayLine);
    setButtons(zoom);
    box.scrollTop = keepTop;
    return top.offsetHeight;
  }

  // 上下捲到「線」在框的上半部：上面看得到里程碑，下面看得到更新
  function fitVertical(upH) { box.scrollTop = Math.max(0, upH - box.clientHeight * 0.4); }

  // 動畫的每一格：只移動刻度和卡片位置，不重新排卡片
  function frame() {
    inner.style.width = ((t1 - t0) / DAY) * PX + "px";
    var a = axis();
    inner.replaceChild(a, axisEl);
    axisEl = a;
    live.forEach(function (c) {
      c.el.style.left = (x(c.at) - STEM) + "px";
      c.stem.style.left = x(c.at) + "px";
    });
    todayLine.style.left = x(D.today) + "px";
  }

  // 換縮放：以 anchor（那一天，沒給就是畫面中間）為中心放大或縮小
  function zoomTo(name, anchor, then) {
    if (name === zoom) { if (then) then(); return; }
    var from = PX, to = ZOOM[name], w = box.clientWidth;
    var aDays = (box.scrollLeft + w / 2) / from, aScreen = w / 2;
    if (anchor) {
      var ad = (t(anchor) - t0) / DAY + 0.5, as = ad * from - box.scrollLeft;
      if (as >= 0 && as <= w) { aDays = ad; aScreen = as; }
    }
    setButtons(name);
    function finish() {
      zoom = name;
      PX = to;
      localStorage.setItem("tl-zoom", zoom);
      fitVertical(render());
      box.scrollLeft = aDays * PX - aScreen;
      box.classList.remove("zooming");
      box.classList.add("settle");
      setTimeout(function () { box.classList.remove("settle"); }, 300);
      updateView();
      if (then) then();
    }
    if (reduceMotion) return finish();
    box.classList.add("zooming");
    var start = performance.now(), DUR = 450;
    requestAnimationFrame(function step(now) {
      var p = Math.min(1, (now - start) / DUR);
      var k = p < 0.5 ? 2 * p * p : 1 - Math.pow(-2 * p + 2, 2) / 2;
      PX = from * Math.pow(to / from, k);  // 等比例變化，放大縮小看起來速度一致
      frame();
      box.scrollLeft = aDays * PX - aScreen;
      updateView();
      if (p < 1) requestAnimationFrame(step); else finish();
    });
  }

  function glide(day, offset) {
    box.scrollTo({ left: x(day) - (offset == null ? box.clientWidth / 2 : offset), behavior: reduceMotion ? "auto" : "smooth" });
  }

  // 上面大時間軸上的框：下面現在看到的日期範圍
  var bar = document.querySelector(".ov-bar"), view = null;
  var ovA = t(D.phases[0].start), ovB = t(D.phases[D.phases.length - 1].end) + DAY;
  if (bar) { view = el("i", "ov-view"); bar.appendChild(view); }
  function updateView() {
    if (!view) return;
    function at(X) { return t0 + (X / PX - 0.5) * DAY; }
    function pct(ms) { return Math.max(0, Math.min(100, (ms - ovA) / (ovB - ovA) * 100)); }
    var l = pct(at(box.scrollLeft)), r = pct(at(box.scrollLeft + box.clientWidth));
    view.style.left = l + "%";
    view.style.width = Math.max(0, r - l) + "%";
    view.hidden = r - l <= 0;
  }
  var pending = false;
  box.addEventListener("scroll", function () {
    if (pending) return;
    pending = true;
    requestAnimationFrame(function () { pending = false; updateView(); });
  });

  box.addEventListener("click", function (e) {
    var small = e.target.closest(".tl-card.compact");
    if (small && !e.target.closest("a")) {
      var day = small.dataset.day;
      zoomTo("day", day, function () { glide(day); });
      return;
    }
    var b = e.target.closest(".more-btn");
    if (!b) return;
    var k = b.dataset.key, i = opened.indexOf(k);
    if (i >= 0) opened.splice(i, 1); else opened.push(k);
    sessionStorage.setItem("tl-open", JSON.stringify(opened));
    var keep = box.scrollLeft;
    render();
    box.scrollLeft = keep;
  });
  document.querySelectorAll(".zoom button").forEach(function (b) {
    b.addEventListener("click", function () { zoomTo(b.dataset.zoom); });
  });
  var todayBtn = document.querySelector(".tl-today");
  if (todayBtn) todayBtn.addEventListener("click", function () { glide(D.today); });

  // 上面大時間軸：點一個階段，下面顯示那個階段的內容，細的時間軸也移到那裡
  document.querySelectorAll(".ov-bar .seg").forEach(function (s) {
    s.addEventListener("click", function () {
      document.querySelectorAll(".phase-panel").forEach(function (p) { p.hidden = p.dataset.phase !== s.dataset.phase; });
      document.querySelectorAll(".ov-bar .seg").forEach(function (o) { o.classList.toggle("picked", o === s); });
      // 一個階段好幾週，縮成「月」才看得完整段
      zoomTo("month", null, function () { glide(s.dataset.start, 40); });
    });
  });

  fitVertical(render());
  box.scrollLeft = x(D.today) - box.clientWidth / 2;
  updateView();
  window.tlState = function () {
    return { x: box.scrollLeft, y: box.scrollTop, centered: Math.abs(box.scrollLeft - (x(D.today) - box.clientWidth / 2)) < 5 };
  };
  window.tlRestore = function (st) {
    if (st && !st.centered) { box.scrollLeft = st.x; if (st.y != null) box.scrollTop = st.y; }
    else box.scrollLeft = x(D.today) - box.clientWidth / 2;
    updateView();
  };
})();
