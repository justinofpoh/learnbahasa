/* Learn Bahasa on the web. Content comes from /data/content.json, exported from the app's Swift files. */
(function () {
  "use strict";

  const view = document.getElementById("view");
  const H = window.LBHabits;

  // ---------- icons (inline SVG, so they match the text colour everywhere) ----------
  const svg = (paths) => `<svg viewBox="0 0 24 24" width="1em" height="1em" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">${paths}</svg>`;
  const ICON = {
    speaker: svg('<path d="M4 9.5v5h3.5L12 18.5v-13L7.5 9.5H4z" fill="currentColor" stroke="none"/><path d="M15.5 9a4.2 4.2 0 0 1 0 6"/><path d="M18.2 6.5a8 8 0 0 1 0 11"/>'),
    slow: svg('<path d="M3.5 15.5c0-4 3.4-7 7.5-7s7.5 3 7.5 7z" fill="currentColor" stroke="none"/><circle cx="20" cy="13.2" r="1.9" fill="currentColor" stroke="none"/><path d="M6 15.5l-.8 2.5M10 15.5v2.6M14 15.5v2.6M17 15.5l.8 2.5"/><path d="M7.5 12.5l3.5-2.5 3.5 2.5" stroke="rgba(255,255,255,.55)" stroke-width="1.4"/>'),
    review: svg('<path d="M19.5 10.5A7.5 7.5 0 0 0 6 6.6L4.5 8"/><path d="M4.5 4v4h4"/><path d="M4.5 13.5A7.5 7.5 0 0 0 18 17.4l1.5-1.4"/><path d="M19.5 20v-4h-4"/>'),
    play: svg('<path d="M8 5.8v12.4L18 12z" fill="currentColor" stroke="none"/>'),
    arrow: svg('<path d="M5 12h14M13 6l6 6-6 6"/>'),
    check: svg('<path d="M5 12.5l4.5 4.5L19 7.5"/>'),
    chat: svg('<path d="M4 5.5h11a2 2 0 0 1 2 2V13a2 2 0 0 1-2 2H9l-4 3.5V15H4a2 2 0 0 1-2-2V7.5a2 2 0 0 1 2-2z"/><path d="M19 9h1a2 2 0 0 1 2 2v5a2 2 0 0 1-2 2h-.5V21L16 18h-3.5"/>'),
    book: svg('<path d="M4 5.5A2.5 2.5 0 0 1 6.5 3H20v15H6.5A2.5 2.5 0 0 0 4 20.5z"/><path d="M4 20.5A2.5 2.5 0 0 0 6.5 23H20"/>'),
    quote: svg('<path d="M5 5h14v10H9l-4 4z"/><path d="M9 9h6M9 12h4"/>'),
    cards: svg('<rect x="3" y="6" width="13" height="15" rx="2"/><path d="M8 3h11a2 2 0 0 1 2 2v13"/>'),
    grid: svg('<rect x="3" y="3" width="7.5" height="7.5" rx="1.5"/><rect x="13.5" y="3" width="7.5" height="7.5" rx="1.5"/><rect x="3" y="13.5" width="7.5" height="7.5" rx="1.5"/><rect x="13.5" y="13.5" width="7.5" height="7.5" rx="1.5"/>'),
  };
  let C = null; // content

  // ---------- small helpers ----------
  const esc = (s) => String(s ?? "").replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));
  const shuffle = (a) => { a = a.slice(); for (let i = a.length - 1; i > 0; i--) { const j = Math.floor(Math.random() * (i + 1)); [a[i], a[j]] = [a[j], a[i]]; } return a; };
  const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
  const accent = (name) => `var(--${name})`;
  const roleColor = (role) => `var(--r-${role || "other"})`;
  const ROLE_LABEL = { subject: "subject", verb: "verb", object: "object", time: "time", helper: "helper", negation: "negation", describe: "describer", question: "question", link: "linker", other: "word" };
  const PLACE_ART = { warung: "warung", jalan: "jalan", pasar: "pasar", kos: "kos", teman: "ngopi", laundry: "laundry", apotek: "apotek", bengkel: "bengkel", tetangga: "tetangga",
    kafe: "kafe", rental: "rental", pura: "pura", klinik: "klinik", rumah: "rumah", wa: "wa" };
  const artFor = (scene) => { const a = PLACE_ART[scene.id.split(".")[1]]; return a ? `/assets/place-${a}.png` : null; };
  // Places without an exported drawing get a kawung panel in the Scene's colour with the character's initial.
  const artImg = (scene, cls = "art") => {
    const src = artFor(scene);
    return src ? `<img class="${cls}" src="${src}" alt="" loading="lazy" onerror="this.style.visibility='hidden'">`
      : `<div class="${cls} art-fallback kawung" style="background-color:${accent(scene.accent)}"><span>${esc(scene.characterName.split(" ").pop().charAt(0))}</span></div>`;
  };
  // Characters with an exported portrait in /assets. Anyone else gets a round initial, drawn inline.
  const FACES = new Set(["bli-made", "bu-ketut", "bu-sari", "ibu-wayan", "kak-dewi", "mbak-rina", "mbok-kadek", "pak-agus", "pak-nyoman", "putu",
    "mas-dimas", "pak-gede", "bli-komang", "dokter-ayu", "pak-ketut"]);
  const faceFor = (id) => FACES.has(id) ? `/assets/face-${id}.png`
    : "data:image/svg+xml," + encodeURIComponent(`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><circle cx="32" cy="32" r="31" fill="#F3D9C7"/><text x="32" y="42" text-anchor="middle" font-family="ui-rounded,system-ui,sans-serif" font-size="28" font-weight="800" fill="#6F4E37">${String(id).split("-").pop().charAt(0).toUpperCase()}</text></svg>`);
  const normal = (s) => String(s).toLowerCase().replace(/[.,!?;:"'()…]/g, "").replace(/\s+/g, " ").trim();

  // ---------- storage (per browser, best effort) ----------
  const store = {
    get(key, fallback) { try { const v = localStorage.getItem("lb." + key); return v ? JSON.parse(v) : fallback; } catch { return fallback; } },
    set(key, value) {
      try { localStorage.setItem("lb." + key, JSON.stringify(value)); } catch { /* private mode */ }
      if ((key === "progress" || key === "profile") && window.LBAccount) window.LBAccount.schedule();
    },
  };
  const progress = () => store.get("progress", { done: [], xp: 0, chats: [] });
  const profile = () => store.get("profile", { name: "", country: "", city: "" });
  const pace = () => store.get("pace", "normal");
  const PACE = { relaxed: { pause: 1.7, rate: 0.85 }, normal: { pause: 1, rate: 1 }, local: { pause: 0.7, rate: 1.1 } };

  // ---------- speech ----------
  // 1. Recorded neural voices (site/audio, made by tools/voice/make_audio.py), one per speaker.
  // 2. Otherwise the best Indonesian voice the browser has.
  let audioIndex = {};
  let current = null;
  const speechKey = (text) => String(text).replace(/…/g, "").replace(/\s+/g, " ").trim();

  let voice = null;
  function pickVoice() {
    if (!("speechSynthesis" in window)) return;
    const ids = speechSynthesis.getVoices().filter((v) => /^id([-_]|$)/i.test(v.lang));
    const score = (v) => (/natural|neural|online|premium|enhanced/i.test(v.name) ? 4 : 0) + (/google/i.test(v.name) ? 3 : 0)
      + (/damayanti|gadis|ardi/i.test(v.name) ? 2 : 0) + (v.localService ? 0 : 1);
    voice = ids.sort((a, b) => score(b) - score(a))[0] || null;
  }
  if ("speechSynthesis" in window) { pickVoice(); speechSynthesis.onvoiceschanged = pickVoice; }

  function stopSpeech() {
    if (current) { current.pause(); current = null; }
    if ("speechSynthesis" in window) speechSynthesis.cancel();
  }

  function speak(text, slow = false, role = "tutor") {
    const line = speechKey(text);
    const file = audioIndex[`${role}|${line}`] || audioIndex[`tutor|${line}`];
    stopSpeech();
    const rate = slow ? 0.72 : PACE[pace()].rate;
    if (file) {
      return new Promise((resolve) => {
        const a = new Audio(`/audio/${file}.mp3`);
        a.playbackRate = rate;
        a.preservesPitch = true;
        current = a;
        let done = false;
        const finish = () => { if (!done) { done = true; if (current === a) current = null; resolve(); } };
        a.onended = finish; a.onerror = () => { finish(); };
        a.play().catch(() => finish());
        setTimeout(finish, 1500 + line.length * 160 / rate);
      });
    }
    return new Promise((resolve) => {
      if (!("speechSynthesis" in window)) return resolve();
      const u = new SpeechSynthesisUtterance(line);
      u.lang = "id-ID";
      if (voice) u.voice = voice;
      u.rate = slow ? 0.65 : 0.92 * rate;
      let done = false;
      const finish = () => { if (!done) { done = true; resolve(); } };
      u.onend = finish; u.onerror = finish;
      setTimeout(finish, 800 + line.length * 130);
      speechSynthesis.speak(u);
    });
  }
  const sayButton = (text, slow, role = "tutor") => `<button class="say${slow ? " slow" : ""}" data-say="${esc(text)}" data-role="${esc(role)}"${slow ? ' data-slow="1"' : ""} aria-label="${slow ? "Play slowly" : "Play"}">${slow ? ICON.slow : ICON.speaker}</button>`;

  // ---------- dictionary (mirrors Lexicon.lookup in the app) ----------
  function lookup(raw) {
    const w = String(raw).toLowerCase().replace(/[^a-z\-]/g, "");
    if (!w) return null;
    const L = C.lexicon;
    if (L[w]) return { shown: w, ...L[w] };
    if (C.places[w]) return { shown: w, meaning: C.places[w], role: "object", note: "A place name. Names stay the same in Indonesian." };
    const endings = [["-nya", "-nya points at something you both know: “the”, “its” or “your”."], ["-mu", "-mu means “your” (casual)."],
      ["nya", "-nya points at something you both know: “the”, “its” or “your”."], ["mu", "-mu means “your” (casual)."], ["ku", "-ku means “my” (casual)."]];
    for (const [end, note] of endings) {
      if (w.endsWith(end) && w.length > end.length + 1) {
        const base = w.slice(0, -end.length);
        if (L[base]) return { shown: w, ...L[base], extra: note };
      }
    }
    const parts = w.split("-");
    if (parts.length === 2 && parts[0] === parts[1] && L[parts[0]]) return { shown: w, ...L[parts[0]], extra: "Doubled words soften or spread the meaning." };
    return null;
  }
  // Wraps every word we can explain in a tappable span.
  function words(text) {
    return esc(text).split(/(\s+)/).map((tok) => {
      if (/^\s+$/.test(tok)) return tok;
      const bare = tok.replace(/&[a-z#0-9]+;/g, "").replace(/[^A-Za-z\-]/g, "");
      return bare && lookup(bare) ? `<span class="w" data-word="${esc(bare)}">${tok}</span>` : tok;
    }).join("");
  }
  function showWord(word) {
    const r = lookup(word);
    if (!r) return;
    closePop();
    const pop = document.createElement("div");
    pop.className = "pop";
    pop.setAttribute("role", "dialog");
    pop.innerHTML = `<img src="${faceFor("kak-dewi")}" alt="">
      <div><b>${esc(r.shown)}</b><span class="role" style="background:${roleColor(r.role)}">${ROLE_LABEL[r.role] || "word"}</span>
      <p><strong style="color:var(--ink)">${esc(r.meaning)}</strong></p>${r.note ? `<p>${esc(r.note)}</p>` : ""}${r.extra ? `<p>${esc(r.extra)}</p>` : ""}</div>
      <button class="close" aria-label="Close">×</button>`;
    document.body.appendChild(pop);
    speak(r.shown);
  }
  const closePop = () => document.querySelectorAll(".pop").forEach((p) => p.remove());

  // Global taps: speaker buttons, words, popup close.
  document.addEventListener("click", (e) => {
    const say = e.target.closest("[data-say]");
    if (say) { say.classList.add("speaking"); speak(say.dataset.say, !!say.dataset.slow, say.dataset.role || "tutor").then(() => say.classList.remove("speaking")); return; }
    const w = e.target.closest(".w");
    if (w) { showWord(w.dataset.word); return; }
    if (e.target.closest(".pop .close") || !e.target.closest(".pop")) closePop();
  });
  document.addEventListener("keydown", (e) => { if (e.key === "Escape") closePop(); });

  // ---------- slots ----------
  function fill(text) {
    const p = profile();
    return String(text)
      .replaceAll("{name}", p.name || C.fallbacks.name || "Alex")
      .replaceAll("{country}", p.country || C.fallbacks.country || "Australia")
      .replaceAll("{city}", p.city || C.fallbacks.city || "Canggu")
      .replaceAll("{job}", "");
  }

  // ---------- routing ----------
  let cleanup = null;
  function route() {
    if (cleanup) { cleanup(); cleanup = null; }
    closePop();
    stopSpeech();
    const h = location.hash.replace(/^#\/?/, "");
    const [page, arg] = h.split("/");
    document.querySelectorAll("[data-nav]").forEach((a) => a.classList.toggle("on", a.dataset.nav === (page || "home")));
    document.body.classList.toggle("in-player", page === "lesson" || page === "chat");
    window.scrollTo(0, 0);
    if (page === "lesson") return lessonPage(arg);
    if (page === "chat") return chatPage(arg);
    if (page === "phrases") return phrasesPage();
    if (page === "patterns") return patternsPage();
    if (page === "words") return wordsPage();
    if (page === "chats") return chatsPage();
    return homePage();
  }

  // ---------- home ----------
  /** A name for the greeting, only when someone is signed in. Signed out, the greeting stays general. */
  function greetName() {
    const acct = window.LBAccount;
    if (!acct || !acct.user) return "";
    return profile().name || acct.displayName || "";
  }
  function greeting() {
    const h = new Date().getHours();
    if (h < 11) return ["Selamat pagi", "Good morning"];
    if (h < 15) return ["Selamat siang", "Good day"];
    if (h < 18) return ["Selamat sore", "Good afternoon"];
    return ["Selamat malam", "Good evening"];
  }
  const allLessons = () => C.units.flatMap((u) => u.lessons.map((l) => ({ ...l, unit: u })));

  // ---------- progression: one path through lessons and chats ----------
  // Each unit is a stage. A stage opens when the one before it is finished (or the learner skips ahead).
  // Chats sit at the end of the stage whose words they need, so the path runs lesson, lesson, …, chat, next stage.
  const STAGE_CHATS = { 1: ["id.warung.lunch"], 2: ["id.jalan.ojek"], 3: ["id.laundry.kiloan"], 5: ["id.pasar.sarong", "id.kos.kamar"],
    6: ["id.apotek.obat"], 7: ["id.teman.ngopi", "id.bengkel.ban"], 8: ["id.kafe.kopi"], 9: ["id.tetangga.mampir", "id.rental.motor"],
    10: ["id.pura.kamen"], 13: ["id.klinik.dokter"], 14: ["id.rumah.tukang"], 15: ["id.wa.janjian"] };
  const stageOfChat = (id) => +(Object.keys(STAGE_CHATS).find((k) => STAGE_CHATS[k].includes(id)) || 1);
  const stageDone = (u, done) => u.lessons.every((l) => done.has(l.id));
  function stageOpen(n, done) {
    if (n <= 1 || n <= (store.get("skipTo", 1))) return true;
    const prev = C.units.find((u) => u.number === n - 1);
    return !prev || stageDone(prev, done);
  }
  function currentStage(done) {
    let n = 1;
    for (const u of C.units) if (stageOpen(u.number, done)) n = u.number;
    return C.units.find((u) => u.number === n) || C.units[0];
  }
  const chatsOf = (u) => (STAGE_CHATS[u.number] || []).map((id) => C.scenes.find((s) => s.id === id)).filter(Boolean);
  /** Every lesson and chat in path order. */
  function pathItems() {
    return C.units.flatMap((u) => [
      ...u.lessons.map((l) => ({ type: "lesson", id: l.id, title: l.title, subtitle: l.subtitle, unit: u })),
      ...chatsOf(u).map((s) => ({ type: "chat", id: s.id, title: s.titleEn, subtitle: `Chat with ${s.characterName}`, unit: u, scene: s })),
    ]);
  }
  const itemDone = (it, p) => (it.type === "lesson" ? p.done.includes(it.id) : p.chats.includes(it.id));
  const itemHref = (it) => (it.type === "lesson" ? `#/lesson/${it.id}` : `#/chat/${it.id}`);
  /** The next thing to do: the first open lesson or chat not finished yet. */
  function nextItem(after) {
    const p = progress();
    const done = new Set(p.done);
    const items = pathItems();
    const from = after ? items.findIndex((it) => it.id === after) + 1 : 0;
    const open = (it) => stageOpen(it.unit.number, done) && !itemDone(it, p);
    return items.slice(from).find(open) || items.find(open) || null;
  }
  function nextLesson() {
    const done = new Set(progress().done);
    return allLessons().find((l) => stageOpen(l.unit.number, done) && !done.has(l.id));
  }
  function snapshot() {
    const p = progress();
    const done = new Set(p.done);
    const stages = C.units.filter((u) => stageDone(u, done)).length;
    const crowns = Object.values(stageStars()).filter((n) => n === 3).length;
    const chatsThree = Object.values(chatStars()).filter((n) => n === 3).length;
    return { lessons: p.done.length, chats: p.chats.length, xp: p.xp, stages, allStages: stages === C.units.length, crowns, chatsThree };
  }

  // ---------- home ----------
  function homePage() {
    document.title = H.atRisk() ? `🔥 Keep your ${H.streak()}-day streak · Learn Bahasa` : "Learn · Learn Bahasa";
    const [indo, en] = greeting();
    const p = progress();
    const done = new Set(p.done);
    const me = profile();
    const upNext = nextItem();
    const stage = upNext ? upNext.unit : currentStage(done);
    const stageCount = stage.lessons.filter((l) => done.has(l.id)).length;
    const total = allLessons().length;
    const due = reviewCards(true).length;
    const practised = allLessons().filter((l) => done.has(l.id)).length;
    view.innerHTML = `
      <div class="hello"><img src="${faceFor("ibu-wayan")}" alt=""><div><h1>${indo}${greetName() ? `, ${esc(greetName())}` : ""}</h1><p>${en}</p></div></div>
      <div class="home">
        <div class="home-main">
          <div class="slot o1">${talkShowcase()}</div>
          <div class="slot o3">${heroCard()}</div>
          <div class="slot o4">${due ? `<a class="card review due" href="#/lesson/review"><span class="ico">${ICON.review}</span><div><b>Review · ${due} due</b><small>Answers that are about to slip. ${Math.min(due, 10) === 1 ? "One question" : `${Math.min(due, 10)} questions`}, about ${due > 5 ? "two minutes" : "a minute"}.</small></div><span class="tail">${ICON.play}</span></a>`
          : practised >= 2 ? `<a class="card review" href="#/lesson/review"><span class="ico">${ICON.review}</span><div><b>Quick practice</b><small>Nothing due. Keep your answers fresh anyway.</small></div><span class="tail">${ICON.play}</span></a>` : ""}</div>
          <div class="slot o5">${featureGrid()}</div>
          <div class="slot o7"><section class="card level">
          <div class="level-top"><span class="unit-badge" style="background:${accent(stage.accent)}">${stage.number}</span>
            <div><small>Stage ${stage.number} of ${C.units.length}</small><b>${esc(stage.indoTitle)} · ${esc(stage.title)}</b></div>
            ${levelChip(p.xp)}</div>
          <div class="track big"><i style="width:${Math.round((stageCount / stage.lessons.length) * 100)}%;background:${accent(stage.accent)}"></i></div>
          <p class="note">${stageCount === stage.lessons.length && stage.number < C.units.length ? "Stage finished. The next one is open!" : `${stageCount} of ${stage.lessons.length} lessons in this stage`} · ${p.done.length}/${total} lessons · ${p.chats.length}/${C.scenes.length} chats · <a href="#/words">${knownWords().size} words</a></p>
        </section></div>
          <div class="slot o8" id="path"><section class="path">${(() => {
          const next = nextItem();
          const dueBy = {};
          for (const c of H.due()) { const lid = c.key.split("#")[0]; dueBy[lid] = (dueBy[lid] || 0) + 1; }
          return C.units.map((u) => stageBlock(u, done, p, next, dueBy)).join("");
        })()}</section></div>
        </div>
        <aside class="home-side">
          <div class="slot o2">${todayCard()}</div>
          <div class="slot o6">${wordCard()}</div>
          <div class="slot o9">${badgeShelf()}</div>
          <div class="slot o10"><section class="sect">
          <h2>About you</h2>
          <p class="note">Your details fill the lines you say, like “Saya dari ${esc(me.country || "Australia")}”. Saved in this browser only.</p>
          <form class="card you" id="you" onsubmit="return false">
            <label for="you-name">Your name<input id="you-name" autocomplete="given-name" value="${esc(me.name)}" placeholder="Alex"></label>
            <label for="you-country">From<select id="you-country">${COUNTRIES.map(([en, local]) => `<option value="${esc(local)}"${local === me.country ? " selected" : ""}>${esc(en)}</option>`).join("")}</select></label>
          </form>
        </section></div>
        </aside>
      </div>`;
    document.getElementById("you").addEventListener("input", () => {
      store.set("profile", { ...profile(), name: document.getElementById("you-name").value.trim(), country: document.getElementById("you-country").value });
    });
    view.querySelectorAll("[data-skip]").forEach((b) => b.onclick = () => {
      const n = +b.dataset.skip;
      const msg = b.parentElement.querySelector(".skip-confirm");
      if (!msg.hidden) { store.set("skipTo", n); homePage(); return; }
      msg.hidden = false; b.textContent = "Yes, open it";
    });
    view.querySelectorAll("details.stage-block").forEach((d) => d.addEventListener("toggle", () => {
      store.set("folds", { ...store.get("folds", {}), [d.dataset.stage]: d.open });
    }));
    view.querySelectorAll("[data-scroll]").forEach((b) => b.onclick = () => {
      const el = document.getElementById(b.dataset.scroll);
      if (el) el.scrollIntoView({ behavior: "smooth", block: "start" });
    });
    const goalBtn = document.getElementById("goal-btn");
    if (goalBtn) goalBtn.onclick = () => { document.getElementById("goal-pick").hidden = !document.getElementById("goal-pick").hidden; };
    view.querySelectorAll("[data-goal]").forEach((b) => b.onclick = () => { H.setGoal(+b.dataset.goal); homePage(); });
    // A scroll cue: bring the next row into view on the path the first time it's below the fold.
  }

  /** The habit card: streak, today's goal and the week. */
  function todayCard() {
    const s = H.streak(), t = H.todayXP(), g = H.goal();
    const pct = Math.min(1, t / g);
    const goalName = (H.GOALS.find((x) => x.xp === g) || { name: "Custom" }).name;
    const msg = t >= g ? "Goal met. Sampai besok! Anything more is a bonus."
      : H.atRisk() ? `Do one lesson to keep your ${s}-day streak.`
      : s ? `${g - t} XP to go today.` : "Finish a lesson to start a streak.";
    const R = 30, CIRC = 2 * Math.PI * R;
    return `<section class="card today${t >= g ? " met" : ""}${H.atRisk() ? " risk" : ""}">
      <div class="ring" role="img" aria-label="${t} of ${g} XP today">
        <svg viewBox="0 0 72 72"><circle cx="36" cy="36" r="${R}" class="bg"/><circle cx="36" cy="36" r="${R}" class="fg" stroke-dasharray="${CIRC}" stroke-dashoffset="${CIRC * (1 - pct)}"/></svg>
        <span><b>${t}</b><small>/${g} XP</small></span></div>
      <div class="today-mid">
        <div class="streak"><span class="flame${s ? "" : " off"}">🔥</span><b>${s}</b><span>day${s === 1 ? "" : "s"}</span>
          ${H.freezes() ? `<span class="freeze" title="Streak freezes: each covers one missed day">🧊×${H.freezes()}</span>` : ""}</div>
        <p>${msg}</p>
        <div class="week" title="This week: ${H.week().reduce((n, d) => n + d.xp, 0)} XP">${H.week().map((d) => `<span class="${d.xp ? "on" : d.frozen ? "ice" : ""}${d.isToday ? " now" : ""}" title="${d.key}: ${d.xp} XP"><i></i>${d.label}</span>`).join("")}</div>
      </div>
      <button class="goal-btn" id="goal-btn" aria-expanded="false">Goal: ${goalName} ▾</button>
      <div class="goal-pick" id="goal-pick" hidden>${H.GOALS.map((x) => `<button data-goal="${x.xp}" class="${x.xp === g ? "on" : ""}"><b>${x.name} · ${x.xp} XP</b><small>${x.note}</small></button>`).join("")}</div>
    </section>`;
  }

  function levelChip(xp) {
    const L = H.level(xp);
    return `<span class="lvl" title="${L.toNext} XP to level ${L.n + 1}"><b>Lv ${L.n}</b><i><u style="width:${Math.round((L.into / L.span) * 100)}%"></u></i><small>${xp} XP</small></span>`;
  }

  /** "Up next": where you left off, or the next lesson or chat on the path. */
  function heroCard() {
    const r = H.resume();
    const p = progress();
    let it = null, kicker = "", extra = "";
    if (r && !p.done.includes(r.id)) {
      const l = allLessons().find((x) => x.id === r.id);
      if (l && stageOpen(l.unit.number, new Set(p.done))) {
        it = { type: "lesson", id: l.id, title: l.title, subtitle: l.subtitle, unit: l.unit };
        kicker = "Pick up where you left off";
        extra = `<div class="mini-track"><i style="width:${Math.round((r.index / l.steps.length) * 100)}%"></i></div>`;
      }
    }
    if (!it) { it = nextItem(); kicker = it ? (it.type === "chat" ? `Stage ${it.unit.number} finale · chat` : `Up next · Stage ${it.unit.number}`) : ""; }
    if (!it) return `<section class="card app-cta kawung" style="background-color:var(--sawah)"><div><p>Every stage done</p><b style="font-size:24px">Luar biasa!</b><p>Keep the words fresh with a review, or replay a chat.</p></div></section>`;
    const face = it.type === "chat" ? `<img class="up-face" src="${faceFor(it.scene.character)}" alt="" onerror="this.remove()">` : "";
    return `<a class="card app-cta kawung up-next" style="background-color:${accent(it.unit.accent)};text-decoration:none" href="${itemHref(it)}">
        ${face}<div><p>${kicker}</p><b style="font-size:24px">${esc(it.title)}</b><p>${esc(it.subtitle)}</p>${extra}</div>
        <span class="btn small" style="margin-left:auto">${r && kicker.startsWith("Pick") ? `Resume ${ICON.play}` : it.type === "chat" ? `Chat ${ICON.play}` : `Start ${ICON.play}`}</span></a>`;
  }

  /** One stage on the path. The stage you're in stays unfolded; finished and locked ones fold to a single line. */
  function stageBlock(u, done, p, next, dueBy) {
    const open = stageOpen(u.number, done);
    const finished = stageDone(u, done);
    const count = u.lessons.filter((l) => done.has(l.id)).length;
    const chats = chatsOf(u);
    const tint = accent(u.accent);
    const best = stageStars()[u.number] || 0;
    const dueHereTotal = u.lessons.reduce((n, l) => n + (dueBy[l.id] || 0), 0);
    const remembered = store.get("folds", {})[u.number];
    const unfolded = remembered !== undefined ? remembered : (next && next.unit.number === u.number) || (open && !finished);
    const status = !open ? "🔒" : finished ? `${best ? `<span class="stars-mini">${stars(best)}</span>` : ""}✓ ${count}/${u.lessons.length}` : `${count}/${u.lessons.length}`;
    return `<details class="stage-block${open ? "" : " shut"}${finished ? " finished" : ""}" id="stage-${u.number}" data-stage="${u.number}"${unfolded ? " open" : ""}>
      <summary class="unit-head"><span class="unit-badge" style="background:${open ? tint : "#B9AE9C"}">${finished ? "✓" : u.number}</span>
        <div><small style="color:${tint};font-weight:800">STAGE ${u.number}${dueHereTotal && finished ? ` · <span class="due-chip">${dueHereTotal} due</span>` : ""}</small><b>${esc(u.indoTitle)}</b><span>${esc(u.title)}</span></div>
        <span class="count" style="color:${open ? tint : "var(--ink-soft)"}">${status}</span><span class="chev" aria-hidden="true">▾</span></summary>
      <div class="stage-body">
      ${open ? "" : `<div class="card shut-note"><span>Finish Stage ${u.number - 1} to open this one.</span>
        <button class="btn ghost small" data-skip="${u.number}">Skip ahead</button><span class="skip-confirm" hidden>Already know the earlier stages? Tap again to open Stage ${u.number}.</span></div>`}
      <div class="card rows">${u.lessons.map((l) => {
        const isDone = done.has(l.id), isNext = next && next.id === l.id;
        const dueHere = isDone ? (dueBy[l.id] || 0) : 0;
        const fading = dueHere > 0;
        const dot = `<span class="dot${isDone ? " done" : ""}" style="${isDone ? `background:${fading ? "#C9A86A" : tint}` : isNext ? `background:${tint}22;color:${tint}` : ""}">${isDone ? ICON.check : isNext ? ICON.play : open ? `<small class="num">${esc(l.id)}</small>` : "🔒"}</span>`;
        const tail = isNext ? `<span class="tail" style="color:${tint}">next</span>` : fading ? `<span class="tail fade" title="Answers from this lesson are due in your review">${ICON.review} ${dueHere} due</span>` : "";
        return open
          ? `<a class="row${isNext ? " is-next" : ""}" href="#/lesson/${l.id}">${dot}<span><b>${esc(l.title)}</b><small>${esc(l.subtitle)}</small></span>${tail}</a>`
          : `<div class="row" aria-disabled="true">${dot}<span><b>${esc(l.title)}</b><small>${esc(l.subtitle)}</small></span></div>`;
      }).join("")}${finished ? `<a class="row challenge" href="#/lesson/stage-${u.number}"><span class="dot" style="background:${tint}1f;color:${tint}">🏅</span><span><b>Stage challenge</b><small>10 questions from this stage${best < 3 ? " · aim for three stars" : ""}</small></span><span class="tail stars-tail" style="color:${best ? "var(--kunyit)" : "var(--ink-soft)"}">${stars(best)}</span></a>` : ""}</div>
      ${chats.length ? `<div class="chats stage-chats">${chats.map((s) => chatCard(s, open, p, next && next.id === s.id)).join("")}</div>` : ""}
      </div>
    </details>`;
  }

  function chatCard(s, open, p, isNext) {
    const inner = `${artImg(s)}
      ${open ? (p.chats.includes(s.id) ? `<span class="lock" style="color:${chatStars()[s.id] ? "var(--kunyit)" : "var(--benar)"}">${chatStars()[s.id] ? stars(chatStars()[s.id]) : "✓ Done"}</span>` : `<span class="lock" style="color:var(--laut)">${isNext ? "Up next · Chat" : "Chat"}</span>`) : '<span class="lock">🔒 Opens with this stage</span>'}
      <div class="meta"><img src="${faceFor(s.character)}" alt="" onerror="this.style.visibility='hidden'">
        <div><b>${esc(s.title)}</b><span>${esc(s.characterName)} · ${esc(s.titleEn)}</span></div></div>`;
    return open ? `<a class="card chat-card${isNext ? " is-next" : ""}" href="#/chat/${s.id}">${inner}</a>` : `<div class="card chat-card locked" aria-disabled="true">${inner}</div>`;
  }

  // ---------- chats up front: the showcase, the feature grid and the Chats page ----------
  /** Every chat in path order, with its stage, lock state and stars. */
  function chatList() {
    const p = progress();
    const done = new Set(p.done);
    return C.units.flatMap((u) => chatsOf(u).map((s) => ({
      scene: s, stage: u.number, open: stageOpen(u.number, done), done: p.chats.includes(s.id), stars: chatStars()[s.id] || 0,
    })));
  }
  /** The chat to suggest: the first open one not done yet, else one short of three stars, else the first. */
  function featuredChat() {
    const list = chatList();
    return list.find((c) => c.open && !c.done) || list.find((c) => c.open && c.stars < 3) || list.find((c) => c.open) || list[0];
  }
  /** The first line of a chat and two of the replies you'd choose from, for the preview. */
  function chatPreview(scene) {
    const node = scene.nodes.find((n) => n.id === scene.entry) || scene.nodes[0];
    const good = node.replies.find((r) => r.grade === "natural");
    const other = node.replies.find((r) => r.grade === "missed" || r.grade === "off") || node.replies.find((r) => r !== good);
    return { them: fill(node.them.text), gloss: fill(node.them.gloss), replies: [good, other].filter(Boolean).map((r) => fill(r.text)) };
  }

  function talkShowcase() {
    const f = featuredChat();
    if (!f) return "";
    const s = f.scene;
    const pv = chatPreview(s);
    const list = chatList();
    const doneCount = list.filter((c) => c.done).length;
    const cta = !f.open ? `Opens at Stage ${f.stage}` : f.done ? (f.stars < 3 ? `Play again for ${stars(3)}` : "Chat again") : `Start the chat`;
    return `<section class="card talk-hero">
      <div class="talk-head">
        <span class="kicker">${ICON.chat} Ngobrol · real conversations</span>
        <h2>Talk with your neighbours</h2>
        <p>They speak, you choose what to say, and they answer back. Wrong turns get a friendly hint.</p>
      </div>
      <div class="talk-feature">
        <a class="talk-scene" href="#/chat/${s.id}" aria-label="${esc(s.titleEn)}">
          ${artImg(s, "talk-art")}
          <span class="nameplate"><img src="${faceFor(s.character)}" alt=""><span>${esc(s.characterName)}<small>${esc(s.characterRole)}</small></span></span>
        </a>
        <div class="talk-preview">
          <small class="talk-where">${esc(s.titleEn)}${f.done ? ` · ${stars(f.stars)}` : ""}</small>
          <div class="pv-them"><b>${esc(pv.them)}</b><span>${esc(pv.gloss)}</span></div>
          <div class="pv-label">You pick:</div>
          ${pv.replies.map((r, i) => `<div class="pv-reply${i === 0 ? " good" : ""}">${esc(r)}</div>`).join("")}
          <a class="btn talk-go" href="#/chat/${s.id}" style="--btn:${accent(s.accent)}">${cta} ${ICON.play}</a>
        </div>
      </div>
      <div class="talk-strip" role="list">${list.map((c) => {
        const inner = `<img src="${faceFor(c.scene.character)}" alt=""><b>${esc(c.scene.characterName)}</b><small>${c.open ? (c.done ? `<span class="st">${stars(c.stars)}</span>` : esc(c.scene.titleEn)) : `🔒 Stage ${c.stage}`}</small>`;
        return c.open ? `<a role="listitem" class="nb${c.done ? " done" : ""}${c.scene.id === s.id ? " on" : ""}" href="#/chat/${c.scene.id}">${inner}</a>`
          : `<span role="listitem" class="nb locked" title="Opens with Stage ${c.stage}">${inner}</span>`;
      }).join("")}</div>
      <a class="talk-all" href="#/chats">All ${list.length} chats · ${doneCount} done ${ICON.arrow}</a>
    </section>`;
  }

  function featureGrid() {
    const p = progress();
    const due = reviewCards(true).length;
    const phrases = C.phrasebook.reduce((n, c) => n + c.phrases.length, 0);
    const patterns = C.units.reduce((n, u) => n + u.lessons.reduce((m, l) => m + l.steps.filter((s) => s.kind === "learn").length, 0), 0);
    const tiles = [
      { href: "#/chats", icon: ICON.chat, tint: "laut", name: "Chats", note: `${p.chats.length}/${C.scenes.length} neighbours` },
      { scroll: "path", icon: ICON.book, tint: "sambal", name: "Lessons", note: `${p.done.length}/${allLessons().length} done` },
      { href: "#/lesson/review", icon: ICON.review, tint: "kunyit", name: "Review", note: due ? `${due} due today` : "Keep it fresh", off: !p.done.length },
      { href: "#/phrases", icon: ICON.quote, tint: "jambu", name: "Phrases", note: `${phrases} ready to use` },
      { href: "#/words", icon: ICON.cards, tint: "sawah", name: "Words", note: `${knownWords().size} you know` },
      { href: "#/patterns", icon: ICON.grid, tint: "indigo", name: "Patterns", note: `${patterns} grammar tricks` },
    ];
    return `<section class="sect features"><h2>Everything in Learn Bahasa</h2><div class="feat-grid">${tiles.map((t) => {
      const inner = `<span class="fi" style="color:${accent(t.tint)};background:color-mix(in srgb, ${accent(t.tint)} 13%, transparent)">${t.icon}</span><b>${t.name}</b><small>${t.note}</small>`;
      if (t.off) return `<span class="feat off">${inner}</span>`;
      return t.scroll ? `<button class="feat" data-scroll="${t.scroll}">${inner}</button>` : `<a class="feat" href="${t.href}">${inner}</a>`;
    }).join("")}</div></section>`;
  }

  function chatsPage() {
    document.title = "Chats · Learn Bahasa";
    const list = chatList();
    const open = list.filter((c) => c.open), shut = list.filter((c) => !c.open);
    const p = progress();
    view.innerHTML = `<div class="hello"><img src="${faceFor("putu")}" alt=""><div><h1>Ngobrol</h1><p>Chat with the neighbours you'll really meet in Bali. ${open.length} open, ${list.filter((c) => c.done).length} done.</p></div></div>
      <div class="stack">
        <section class="sect"><h2>Ready to chat</h2><div class="chats all-chats">${open.map((c) => chatCard(c.scene, true, p, false)).join("")}</div></section>
        ${shut.length ? `<section class="sect"><h2>Coming up</h2><p class="note">Each opens with the stage that teaches its words.</p>
          <div class="chats all-chats">${shut.map((c) => chatCard(c.scene, false, p, false).replace("🔒 Opens with this stage", `🔒 Stage ${c.stage}`)).join("")}</div></section>` : ""}
      </div>`;
  }

  function badgeShelf() {
    const have = H.badges();
    const got = H.BADGES.filter((b) => have[b.id]);
    const next = H.BADGES.filter((b) => !have[b.id]).slice(0, Math.max(3, 6 - got.length));
    return `<section class="sect"><h2>Badges <small style="color:var(--ink-soft);font-size:15px">${got.length}/${H.BADGES.length}</small></h2>
      <div class="badges">${[...got, ...next].map((b) => `<div class="badge${have[b.id] ? "" : " locked"}" title="${esc(b.how)}"><span>${b.icon}</span><b>${esc(b.name)}</b><small>${esc(b.how)}</small></div>`).join("")}</div></section>`;
  }

  // ---------- review: spaced repetition over every graded step ----------
  const stepByKey = (key) => {
    const [lid, idx] = key.split("#");
    const l = allLessons().find((x) => x.id === lid);
    const s = l && l.steps[+idx];
    return s && s.kind !== "learn" ? { ...s, from: l, srsKey: key } : null;
  };
  /** Due cards first; without any due, a mix from finished lessons. */
  function reviewCards(dueOnly) {
    const done = new Set(progress().done);
    const due = H.due().map((c) => stepByKey(c.key)).filter((s) => s && done.has(s.from.id));
    if (dueOnly) return due;
    const picks = due.slice(0, 10);
    if (picks.length < 8) {
      const have = new Set(picks.map((s) => s.srsKey));
      const pool = allLessons().filter((l) => done.has(l.id))
        .flatMap((l) => l.steps.map((s, i) => (s.kind !== "learn" ? { ...s, from: l, srsKey: `${l.id}#${i}` } : null)).filter(Boolean))
        .filter((s) => !have.has(s.srsKey));
      picks.push(...shuffle(pool).slice(0, 8 - picks.length));
    }
    return shuffle(picks);
  }
  // ---------- stage challenge: ten questions from one finished stage, for up to three stars ----------
  const stars = (n) => "★".repeat(n) + "☆".repeat(3 - n);
  const stageStars = () => store.get("stageStars", {});
  const chatStars = () => store.get("chatStars", {});
  function stageChallenge(n) {
    const unit = C.units.find((u) => u.number === n);
    if (!unit) return null;
    const pool = unit.lessons.flatMap((l) => l.steps.map((s, i) => (s.kind !== "learn" ? { ...s, from: { ...l, unit }, srsKey: `${l.id}#${i}` } : null)).filter(Boolean));
    return { id: `stage-${n}`, title: `Stage ${n} challenge`, subtitle: unit.indoTitle, steps: shuffle(pool).slice(0, 10), unit, review: true, challenge: n };
  }
  const starsFor = (acc) => (acc >= 0.95 ? 3 : acc >= 0.8 ? 2 : acc >= 0.6 ? 1 : 0);

  function reviewLesson() {
    const done = new Set(progress().done);
    const unit = currentStage(done);
    return { id: "review", title: "Review", subtitle: "Answers that are about to slip", steps: reviewCards(false), unit, review: true };
  }

  const COUNTRIES = [["Australia", "Australia"], ["Canada", "Kanada"], ["United States", "Amerika"], ["United Kingdom", "Inggris"],
    ["Germany", "Jerman"], ["Netherlands", "Belanda"], ["France", "Prancis"], ["New Zealand", "Selandia Baru"], ["Singapore", "Singapura"],
    ["Russia", "Rusia"], ["Japan", "Jepang"], ["India", "India"], ["Italy", "Italia"], ["Spain", "Spanyol"], ["Brazil", "Brasil"]];

  // ---------- lesson player ----------
  function lessonPage(id) {
    const doneNow = new Set(progress().done);
    const lesson = id === "review" ? reviewLesson()
      : /^stage-\d+$/.test(id) ? stageChallenge(+id.slice(6))
      : allLessons().find((l) => l.id === id);
    if (!lesson || !lesson.steps.length
      || (!lesson.review && !stageOpen(lesson.unit.number, doneNow))
      || (lesson.challenge && !stageDone(lesson.unit, doneNow))) { location.hash = "#/"; return; }
    document.title = `${lesson.title} · Learn Bahasa`;
    const unit = lesson.unit;
    const tint = accent(unit.accent);
    const queue = lesson.steps.map((s, i) => ({ ...s, key: i }));
    // Pick up where the learner left off in this lesson (never in a review, which is new each time).
    const saved = !lesson.review && H.resume();
    const startAt = saved && saved.id === lesson.id ? Math.max(0, Math.min(saved.index, queue.length - 1)) : 0;
    const graded = queue.slice(startAt).filter((s) => s.kind !== "learn").length;
    const requeued = new Set();
    let index = startAt, right = 0, firstTry = 0;

    view.innerHTML = `<div class="player">
      <div class="bar"><a class="x" href="#/" aria-label="Close">✕</a><div class="track"><i id="fill" style="background:${tint}"></i></div><span class="num" id="num" style="color:${tint}"></span></div>
      <div id="stage"></div>
      <div class="foot" id="foot"></div></div>`;
    const stage = document.getElementById("stage");
    const foot = document.getElementById("foot");

    function progressBar() {
      document.getElementById("fill").style.width = `${Math.round((index / queue.length) * 100)}%`;
      document.getElementById("num").textContent = `${Math.min(index + 1, queue.length)}/${queue.length}`;
    }

    function tutor(text) { return `<div class="tutor"><img src="${faceFor("kak-dewi")}" alt=""><span>${esc(text)}</span></div>`; }

    function render() {
      progressBar();
      if (index >= queue.length) return finish();
      if (!lesson.review && index > 0 && index < lesson.steps.length) H.setResume({ id: lesson.id, index });
      const s = queue[index];
      const again = requeued.has(s.key) && s.again ? "One more go. " : "";
      if (s.kind === "learn") {
        stage.innerHTML = `<div class="stage">${tutor("Here's the trick ✨")}
          <h2>${esc(s.title)}</h2><p class="body">${esc(s.body)}</p>
          ${s.pattern ? `<div class="card chipline">${s.pattern.map((c) => `<span class="chip"><b style="color:${roleColor(c.role)};border-color:${roleColor(c.role)}33;background:${roleColor(c.role)}12">${esc(c.text)}</b><small style="color:${roleColor(c.role)}">${ROLE_LABEL[c.role]}</small></span>`).join("")}</div>` : ""}
          ${s.examples && s.examples.length ? `<div class="card examples">${s.examples.map((e) => `<div class="ex"><div><b>${words(e.indo)}</b><span>${esc(e.en)}</span>${e.note ? `<em>${esc(e.note)}</em>` : ""}</div>${sayButton(e.indo.replace(/ · .*/, ""))}</div>`).join("")}</div>` : ""}
        </div>`;
        foot.innerHTML = `<button class="btn block" id="go" style="--btn:${tint}">Lanjut</button>`;
        document.getElementById("go").onclick = () => { index++; render(); };
        return;
      }
      if (s.kind === "pick" || s.kind === "hear") return choice(s, again);
      if (s.kind === "arrange") return arrange(s, again);
    }

    function choice(s, again) {
      if (!s.shuffled) s.shuffled = shuffle(s.options);
      const isHear = s.kind === "hear";
      stage.innerHTML = `<div class="stage">${tutor(again + (isHear ? "Listen closely 👂" : "Which one sounds right?"))}
        ${isHear ? `<div class="hear-center"><button class="say big" data-say="${esc(s.say)}" aria-label="Play">${ICON.speaker}</button><button class="say bigslow" data-say="${esc(s.say)}" data-slow="1" aria-label="Play slowly">${ICON.slow}</button></div><div class="reveal" id="reveal"></div><h2 style="font-size:20px">What did you hear?</h2>`
          : `<h2>${esc(s.prompt)}</h2>${s.say ? `<div class="card examples"><div class="ex"><div><b>${words(s.say)}</b></div>${sayButton(s.say)}</div></div>` : ""}`}
        <div class="opts">${s.shuffled.map((o, i) => `<button class="opt" data-i="${i}">${esc(o)}</button>`).join("")}</div></div>`;
      let picked = null;
      const check = document.createElement("button");
      foot.innerHTML = "";
      check.className = "btn block"; check.textContent = "Periksa"; check.disabled = true;
      foot.appendChild(check);
      stage.querySelectorAll(".opt").forEach((b) => b.onclick = () => {
        stage.querySelectorAll(".opt").forEach((x) => x.classList.remove("sel"));
        b.classList.add("sel"); picked = s.shuffled[+b.dataset.i]; check.disabled = false;
      });
      if (isHear) setTimeout(() => speak(s.say), 350);
      check.onclick = () => {
        const ok = picked === s.answer;
        stage.querySelectorAll(".opt").forEach((b) => {
          b.disabled = true;
          const v = s.shuffled[+b.dataset.i];
          if (v === s.answer) b.classList.add("right"); else if (v === picked) b.classList.add("wrong");
        });
        if (isHear) document.getElementById("reveal").innerHTML = words(s.say);
        feedback(s, ok, s.answer);
      };
    }

    function arrange(s, again) {
      const tiles = shuffle([...s.answer.split(" "), ...(s.extras || [])]).map((t, i) => ({ t, i, used: false }));
      const line = [];
      stage.innerHTML = `<div class="stage">${tutor(again + "Build it, tile by tile 🧩")}
        <h2>${esc(s.prompt)}</h2>
        <div class="answer-line" id="line"></div><div class="bank" id="bank"></div></div>`;
      foot.innerHTML = `<button class="btn block" id="check" disabled>Periksa</button>`;
      const lineEl = document.getElementById("line"), bankEl = document.getElementById("bank"), check = document.getElementById("check");
      function draw() {
        lineEl.innerHTML = line.map((tile) => `<button class="tile" data-line="${tile.i}">${esc(tile.t)}</button>`).join("");
        bankEl.innerHTML = tiles.map((tile) => `<button class="tile${tile.used ? " ghost" : ""}" data-bank="${tile.i}"${tile.used ? ' tabindex="-1" aria-hidden="true"' : ""}>${esc(tile.t)}</button>`).join("");
        check.disabled = line.length === 0;
      }
      stage.addEventListener("click", (e) => {
        if (check.dataset.locked) return;
        const b = e.target.closest("[data-bank]"), l = e.target.closest("[data-line]");
        if (b) { const tile = tiles.find((x) => x.i === +b.dataset.bank); if (!tile.used) { tile.used = true; line.push(tile); speak(tile.t); } draw(); }
        if (l) { const k = line.findIndex((x) => x.i === +l.dataset.line); if (k >= 0) { line[k].used = false; line.splice(k, 1); } draw(); }
      });
      draw();
      check.onclick = () => {
        check.dataset.locked = "1";
        const given = line.map((x) => x.t).join(" ");
        const ok = [s.answer, ...(s.alt || [])].some((a) => normal(a) === normal(given));
        feedback(s, ok, s.answer);
      };
    }

    function feedback(s, ok, answer) {
      const first = !requeued.has(s.key);
      if (first) H.grade(lesson.review ? s.srsKey : `${lesson.id}#${s.key}`, ok);
      if (ok) { right++; if (first) firstTry++; } else if (first) { requeued.add(s.key); queue.push({ ...s, again: true }); }
      foot.innerHTML = `<div class="feedback ${ok ? "ok" : "no"}"><b>${ok ? "Benar! ✓" : "Belum tepat"}</b>
        ${ok ? "" : `<p><strong>${esc(answer)}</strong></p>`}<p>${esc(s.why)}</p></div>
        <button class="btn block ${ok ? "green" : "red"}" id="next">Lanjut</button>`;
      if (s.kind === "arrange" && ok) speak(answer);
      const n = document.getElementById("next"); n.focus();
      n.onclick = () => { index++; render(); };
    }

    function finish() {
      const accuracy = graded ? firstTry / graded : 1;
      const won = lesson.challenge ? starsFor(accuracy) : 0;
      const bestBefore = lesson.challenge ? (stageStars()[lesson.challenge] || 0) : 0;
      if (lesson.challenge && won > bestBefore) store.set("stageStars", { ...stageStars(), [lesson.challenge]: won });
      const xp = lesson.challenge ? 10 + won * 5 : lesson.review ? 8 + Math.round(accuracy * 7) : 10 + Math.round(accuracy * 10);
      const p = progress();
      const before = new Set(p.done);
      if (!lesson.review && !before.has(lesson.id)) p.done.push(lesson.id);
      p.xp += xp;
      store.set("progress", p);
      if (!lesson.review) H.clearResume();
      if (lesson.review && !lesson.challenge) H.bump("reviews");
      if (graded >= 3 && accuracy === 1) H.bump("perfect");
      const day = H.award(xp);
      const after = new Set(p.done);
      const finishedStage = !lesson.review && !stageDone(unit, before) && stageDone(unit, after);
      const opened = finishedStage ? C.units.find((u) => u.number === unit.number + 1) : null;
      const fresh = H.checkBadges(snapshot());
      const next = nextItem(lesson.review ? null : lesson.id);
      const title = lesson.challenge ? (won ? `<span class="big-stars">${stars(won)}</span>` : "Almost!")
        : finishedStage ? `Stage ${unit.number} done!` : lesson.review ? "Fresh again!" : accuracy === 1 && graded >= 3 ? "Sempurna!" : "Bagus sekali!";
      const line = lesson.challenge ? (won === 3 ? `Three stars on ${esc(unit.indoTitle)}. Juara!` : won > bestBefore ? `New best on ${esc(unit.indoTitle)}. ${won < 3 ? "Go again for three stars?" : ""}` : `Your best is ${stars(Math.max(won, bestBefore))}. ${won < 3 ? "Get 95% for three stars." : ""}`)
        : finishedStage ? (opened ? `Stage ${opened.number}, ${esc(opened.indoTitle)}, is open now.` : snapshot().allStages ? "You've finished every stage. Luar biasa!" : "That's the last stage. A few earlier lessons are still waiting for you.")
        : lesson.review ? `${H.due().length ? `${H.due().length} more due. Come back later for those.` : "Nothing else is due. Your answers will come back right before you'd forget them."}`
        : `${esc(lesson.title)} done.`;
      stage.innerHTML = `<div class="stage done"><img src="${faceFor("kak-dewi")}" alt="" style="width:110px;height:110px">
        <h2>${title}</h2>
        <p class="body">${line}</p>
        <div class="stats"><div><b>+${xp}</b><span>XP</span></div><div><b>${Math.round(accuracy * 100)}%</b><span>first try</span></div><div><b>🔥 ${day.streak}</b><span>day streak</span></div></div>
        ${dayReport(day)}
        ${fresh.map(badgeToast).join("")}
      </div>`;
      const retry = lesson.challenge && won < 3 ? `<a class="btn ghost block" href="#/lesson/${lesson.id}" onclick="setTimeout(()=>location.reload(),0)">Try again for ${stars(3)}</a>` : "";
      foot.innerHTML = (retry && !next ? retry : "") + (next ? `<a class="btn block" href="${itemHref(next)}" id="continue">${next.type === "chat" ? `Chat with ${esc(next.scene.characterName)} ${ICON.arrow}` : `Next: ${esc(next.title)} ${ICON.arrow}`}</a>${retry}<a class="btn ghost block" href="#/">Back to Learn</a>`
        : `<a class="btn block" href="#/">Back to Learn</a>`);
      foot.classList.add("still");
      const go = document.getElementById("continue"); if (go) go.focus();
      confetti();
      speak(lesson.review ? "Bagus!" : "Bagus sekali!");
    }

    render();
  }

  /** Streak and daily-goal news after a lesson or chat. */
  function dayReport(day) {
    const pct = Math.min(100, Math.round((day.todayXP / day.goal) * 100));
    const notes = [];
    if (day.usedFreeze) notes.push("🧊 A streak freeze covered yesterday. Your streak is safe.");
    if (day.earnedFreeze) notes.push("🧊 You earned a streak freeze. It covers a day you miss.");
    if (day.streakUp && day.streak > 1) notes.push(`🔥 Day ${day.streak} in a row!`);
    else if (day.streakUp) notes.push("🔥 Streak started. Come back tomorrow to make it two.");
    if (day.goalJustMet) notes.push("🎉 Daily goal met!");
    return `<div class="day-report"><div class="goal-line"><span>Today</span><div class="track"><i style="width:${pct}%;background:${day.goalMet ? "var(--benar)" : "var(--kunyit)"}"></i></div><b>${day.todayXP}/${day.goal} XP</b></div>
      ${notes.map((n) => `<p>${n}</p>`).join("")}</div>`;
  }
  const badgeToast = (b) => `<div class="badge-new"><span>${b.icon}</span><div><small>New badge</small><b>${esc(b.name)}</b><em>${esc(b.how)}</em></div></div>`;

  function confetti() {
    if (matchMedia("(prefers-reduced-motion: reduce)").matches) return;
    const box = document.createElement("div");
    box.className = "confetti";
    const colors = ["#D4512A", "#E3A126", "#2E7D5B", "#1F7A8C", "#B7385E", "#2F3E6B"];
    for (let i = 0; i < 60; i++) {
      const p = document.createElement("i");
      p.style.left = Math.random() * 100 + "%";
      p.style.background = colors[i % colors.length];
      p.style.animationDelay = Math.random() * 0.5 + "s";
      p.style.animationDuration = 1.4 + Math.random() + "s";
      box.appendChild(p);
    }
    document.body.appendChild(box);
    setTimeout(() => box.remove(), 3200);
  }

  // ---------- chat player (choose your reply) ----------
  function chatPage(id) {
    const scene = C.scenes.find((s) => s.id === id);
    if (!scene || !scene.nodes.length || !stageOpen(stageOfChat(scene.id), new Set(progress().done))) { location.hash = "#/"; return; }
    document.title = `${scene.title} · Learn Bahasa`;
    const tint = accent(scene.accent);
    const nodes = Object.fromEntries(scene.nodes.map((n) => [n.id, n]));
    const flags = new Set();
    let alive = true, misses = 0;
    cleanup = () => { alive = false; };
    const wait = (s) => sleep(s * 1000 * PACE[pace()].pause);

    view.innerHTML = `<div class="player chat">
      <div class="bar"><a class="x" href="#/" aria-label="Close">✕</a><div style="flex:1"></div>
        <label class="pace" for="pace">Speed <select id="pace"><option value="relaxed">🐢 Relaxed</option><option value="normal">Normal</option><option value="local">🐇 Like a local</option></select></label></div>
      <div class="chat-top">${artImg(scene)}
        <div class="nameplate"><img src="${faceFor(scene.character)}" alt=""><span>${esc(scene.characterName)}<small id="status">${esc(scene.characterRole)}</small></span></div></div>
      <div class="goals" id="goals"></div>
      <div class="log" id="log"></div>
      <div class="foot" id="foot"></div></div>`;
    const sel = document.getElementById("pace");
    sel.value = pace();
    sel.onchange = () => store.set("pace", sel.value);
    const log = document.getElementById("log"), foot = document.getElementById("foot"), status = document.getElementById("status");
    const drawGoals = () => {
      document.getElementById("goals").innerHTML = scene.goals.map((g) => `<span class="${flags.has(g.id) ? "on" : ""}">${flags.has(g.id) ? "✓ " : ""}${esc(g.label)}</span>`).join("");
    };
    drawGoals();

    const add = (html, cls) => { const d = document.createElement("div"); d.className = cls; d.innerHTML = html; log.appendChild(d); d.scrollIntoView({ behavior: "smooth", block: "end" }); return d; };
    async function them(u) {
      const t = add("<i></i><i></i><i></i>", "typing"); status.textContent = "typing…";
      await wait(0.9);
      t.remove();
      if (!alive) return;
      const text = fill(u.text);
      const m = add(`${words(text)}<span class="gloss" hidden>${esc(fill(u.gloss))}</span>
        <span class="tools"><button data-en>Show English</button>${sayButton(text, true, scene.character).replace('class="say slow"', 'class="say slow" style="width:30px;height:30px;font-size:13px"')}</span>`, "msg them");
      m.querySelector("[data-en]").onclick = (e) => { const g = m.querySelector(".gloss"); g.hidden = !g.hidden; e.target.textContent = g.hidden ? "Show English" : "Hide English"; };
      status.textContent = "speaking";
      await speak(text, false, scene.character);
      status.textContent = scene.characterRole;
    }

    async function present(nodeId) {
      const node = nodes[nodeId];
      if (!node || !alive) return;
      if (node.narration) { add(esc(node.narration), "narr"); await wait(0.6); }
      await them(node.them);
      if (!alive) return;
      if (!node.replies.length) return end();
      const naturals = node.replies.filter((r) => r.grade === "natural");
      const wrong = shuffle(node.replies.filter((r) => r.grade === "missed" || r.grade === "off")).slice(0, 2);
      const understood = node.replies.filter((r) => r.grade === "understood");
      const picks = [naturals[Math.floor(Math.random() * naturals.length)], ...wrong];
      if (picks.length < 3 && understood.length) picks.push(understood[0]);
      const options = shuffle(picks.filter(Boolean));
      const ruled = new Set();
      foot.innerHTML = `<p style="font-weight:800;margin-bottom:8px">Your reply</p><div class="opts">${options.map((o, i) => `<button class="opt" data-i="${i}"><span>${esc(fill(o.text))}</span><small style="color:var(--ink-soft);font-weight:600" hidden>${esc(fill(o.gloss))}</small></button>`).join("")}</div>
        <button class="btn ghost small" id="hint" style="margin-top:6px">Show English hints</button>`;
      foot.scrollIntoView({ behavior: "smooth", block: "end" });
      document.getElementById("hint").onclick = (e) => { foot.querySelectorAll(".opt small").forEach((s) => s.hidden = !s.hidden); e.target.textContent = e.target.textContent.startsWith("Show") ? "Hide English hints" : "Show English hints"; };
      foot.querySelectorAll(".opt").forEach((b) => b.onclick = async () => {
        const o = options[+b.dataset.i];
        if (ruled.has(o)) return;
        const said = fill(o.text);
        const passes = o.grade === "natural" || o.grade === "understood";
        if (passes) {
          foot.innerHTML = "";
          add(`${esc(said)}<span class="gloss">${esc(fill(o.gloss))}</span>`, "msg me");
          (o.sets || []).forEach((f) => flags.add(f)); drawGoals();
          await speak(said, false, "learner");
          if (o.grade === "understood" && o.coach) { add(esc(fill(o.coach)), "coach understood"); await wait(1.4); }
          await wait(0.3);
          if (o.next) present(o.next); else end();
        } else {
          ruled.add(o);
          misses++;
          b.disabled = true; b.classList.add("wrong", "shake");
          add(esc(said), "msg me missed");
          await wait(0.5);
          if (o.reaction) await them(o.reaction);
          if (o.coach) add(esc(fill(o.coach)), "coach");
        }
      });
    }

    function end() {
      const reached = scene.goals.filter((g) => !g.optional).every((g) => flags.has(g.id));
      const won = !reached ? 1 : misses === 0 ? 3 : misses <= 2 ? 2 : 1;
      const prevStars = chatStars()[scene.id] || 0;
      if (won > prevStars) store.set("chatStars", { ...chatStars(), [scene.id]: won });
      const p = progress();
      const firstTime = !p.chats.includes(scene.id);
      const xp = firstTime ? 20 : 5;
      if (firstTime) p.chats.push(scene.id);
      p.xp += xp;
      store.set("progress", p);
      const day = H.award(xp);
      const fresh = H.checkBadges(snapshot());
      const next = nextItem(scene.id);
      foot.innerHTML = `<div class="card chat-end">
        <img src="${faceFor(scene.character)}" alt="" onerror="this.remove()" style="width:80px;height:80px"><b style="font-size:22px">${reached ? "Berhasil! You did it." : "Nice chat!"}</b>
        <p style="color:var(--ink-soft)">${esc(scene.goalSummary)}</p>
        ${scene.culture && scene.culture[0] ? `<p class="voice-note">💡 ${esc(scene.culture[0])}</p>` : ""}
        <p class="big-stars" aria-label="${won} of 3 stars">${stars(won)}</p>
        <p style="color:var(--ink-soft);font-size:14px;margin-top:-6px">${won === 3 ? "No wrong turns. Pas sekali!" : `${misses} wrong turn${misses === 1 ? "" : "s"}. Replay with none for three stars.`}${won > prevStars && prevStars ? " New best!" : ""}</p>
        <div class="stats"><div><b>+${xp}</b><span>XP${firstTime ? "" : " · replay"}</span></div><div><b>🔥 ${day.streak}</b><span>day streak</span></div></div>
        ${dayReport(day)}
        ${fresh.map(badgeToast).join("")}
        <div class="chat-end-btns">${next ? `<a class="btn" href="${itemHref(next)}">${next.type === "chat" ? `Next chat: ${esc(next.scene.characterName)} ${ICON.arrow}` : `Next: ${esc(next.title)} ${ICON.arrow}`}</a>` : ""}
          <a class="btn ghost small" href="#/chat/${scene.id}" onclick="setTimeout(()=>location.reload(),0)">Play again</a><a class="btn ghost small" href="#/">Back to Learn</a></div></div>`;
      foot.scrollIntoView({ behavior: "smooth", block: "end" });
      if (reached) confetti();
    }

    (async () => {
      add(esc(scene.setting), "narr");
      if (!Object.keys(audioIndex).length && !voice && "speechSynthesis" in window) add("No Indonesian voice in this browser, so lines may sound English-accented. Safari and Chrome usually have one.", "voice-note");
      await wait(0.5);
      present(scene.entry);
    })();
  }

  // ---------- phrasebook ----------
  function phrasesPage() {
    document.title = "Phrases · Learn Bahasa";
    let cat = store.get("phraseCat", C.phrasebook[0].id);
    view.innerHTML = `<div class="hello"><img src="${faceFor("bu-ketut")}" alt=""><div><h1>Frasa</h1><p>Tap a line to hear it. Tap a word to look it up.</p></div></div>
      <input class="search" id="q" type="search" placeholder="Search phrases in English or Indonesian" aria-label="Search phrases">
      <div class="tabs" id="tabs" role="tablist"></div><div class="card rows" id="list"></div>`;
    const q = document.getElementById("q");
    function draw() {
      const term = normal(q.value);
      document.getElementById("tabs").hidden = !!term;
      document.getElementById("tabs").innerHTML = C.phrasebook.map((c) => `<button role="tab" aria-selected="${c.id === cat}" class="${c.id === cat ? "on" : ""}" data-cat="${c.id}">${esc(c.title)}</button>`).join("");
      const list = term ? C.phrasebook.flatMap((c) => c.phrases).filter((p) => normal(p.indo + " " + p.en).includes(term))
        : (C.phrasebook.find((c) => c.id === cat) || C.phrasebook[0]).phrases;
      document.getElementById("list").innerHTML = list.length ? list.map((p) => `<div class="phrase"><div><b>${words(p.indo)}</b><span>${esc(p.en)}</span>${p.note ? `<em>${esc(p.note)}</em>` : ""}</div>${sayButton(p.indo.replace(/…/g, ""))}${sayButton(p.indo.replace(/…/g, ""), true)}</div>`).join("")
        : `<p style="padding:16px 0;color:var(--ink-soft)">Nothing found. Try another word.</p>`;
    }
    document.getElementById("tabs").addEventListener("click", (e) => { const b = e.target.closest("[data-cat]"); if (b) { cat = b.dataset.cat; store.set("phraseCat", cat); draw(); } });
    q.addEventListener("input", draw);
    draw();
  }

  // ---------- words you've met ----------
  // Every Indonesian line in a finished lesson counts: each word we can look up is a word you've met.
  function lessonLines(l) {
    const out = [];
    for (const s of l.steps) {
      for (const e of s.examples || []) out.push({ indo: e.indo, en: e.en });
      if (s.kind === "hear") out.push({ indo: s.say, en: s.answer });
      if (s.kind === "arrange") out.push({ indo: s.answer, en: s.prompt });
    }
    return out;
  }
  let wordCache = null;
  /** base word -> { word, meaning, role, note, lines: [{indo,en}], lessons: Set } over the given lessons. */
  function wordsIn(lessons) {
    const map = new Map();
    for (const l of lessons) {
      for (const line of lessonLines(l)) {
        for (const tok of line.indo.split(/\s+/)) {
          const bare = tok.replace(/[^A-Za-z\-]/g, "");
          const r = bare && lookup(bare);
          if (!r) continue;
          const key = baseOf(bare.toLowerCase()) || bare.toLowerCase();
          if (!map.has(key)) map.set(key, { word: key, meaning: (C.lexicon[key] || r).meaning, role: (C.lexicon[key] || r).role, note: (C.lexicon[key] || r).note, lines: [], lessons: new Set() });
          const w = map.get(key);
          if (w.lines.length < 3 && !w.lines.some((x) => x.indo === line.indo)) w.lines.push(line);
          w.lessons.add(l.id);
        }
      }
    }
    return map;
  }
  function baseOf(w) {
    if (C.lexicon[w]) return w;
    for (const end of ["-nya", "-mu", "nya", "mu", "ku"]) if (w.endsWith(end) && w.length > end.length + 1 && C.lexicon[w.slice(0, -end.length)]) return w.slice(0, -end.length);
    const parts = w.split("-");
    if (parts.length === 2 && parts[0] === parts[1] && C.lexicon[parts[0]]) return parts[0];
    return C.places[w] ? w : null;
  }
  function knownWords() {
    const p = progress();
    const key = p.done.slice().sort().join(",");
    if (wordCache && wordCache.key === key) return wordCache.map;
    const map = wordsIn(allLessons().filter((l) => p.done.includes(l.id)));
    wordCache = { key, map };
    return map;
  }

  /** One word a day: from words you've met once you know a few, otherwise from the first stages. */
  function wordOfTheDay() {
    let pool = [...knownWords().values()];
    if (pool.length < 12) pool = [...wordsIn(allLessons().filter((l) => l.unit.number <= 2)).values()];
    const basic = new Set(["saya", "aku", "kamu", "anda", "dia", "kita", "kami", "mereka", "ini", "itu", "yang", "ada", "dan", "dari", "tidak", "mau", "bisa", "sudah", "juga", "apa", "nama"]);
    pool = pool.filter((w) => w.lines.length && w.word.length > 2 && !basic.has(w.word)).sort((a, b) => a.word.localeCompare(b.word));
    if (!pool.length) return null;
    let h = 0;
    for (const ch of H.today()) h = (h * 31 + ch.charCodeAt(0)) >>> 0;
    return pool[h % pool.length];
  }
  function wordCard() {
    const w = wordOfTheDay();
    if (!w) return "";
    const line = w.lines[0];
    return `<section class="card wotd"><small>Kata hari ini · word of the day</small>
      <div class="wotd-main"><b>${esc(w.word)}</b>${sayButton(w.word)}<span class="role" style="background:${roleColor(w.role)}">${ROLE_LABEL[w.role] || "word"}</span></div>
      <p class="mean">${esc(w.meaning)}</p>
      <div class="ex"><div><b>${words(line.indo)}</b><span>${esc(line.en)}</span></div>${sayButton(line.indo)}</div>
      ${w.note && !normal(w.note).includes(normal(line.indo)) ? `<p class="tip">💡 ${esc(w.note)}</p>` : ""}</section>`;
  }

  function wordsPage() {
    document.title = "Words · Learn Bahasa";
    const map = knownWords();
    const list = [...map.values()].sort((a, b) => a.word.localeCompare(b.word));
    const total = Object.keys(C.lexicon).length;
    view.innerHTML = `<div class="hello"><img src="${faceFor("kak-dewi")}" alt=""><div><h1>Kata</h1><p>${list.length ? `You've met ${list.length} words. Tap one to hear it.` : "Words from the lessons you finish collect here."}</p></div></div>
      ${list.length ? `<input class="search" id="wq" type="search" placeholder="Search your words" aria-label="Search your words">
      <div class="track big" style="margin:0 0 6px"><i style="width:${Math.round((list.length / total) * 100)}%;background:var(--sawah)"></i></div>
      <p class="note" style="color:var(--ink-soft);font-size:14px;margin-bottom:16px">${list.length} of ${total} words in Learn Bahasa</p>
      <div class="wordgrid" id="wg"></div>` : `<a class="btn" href="#/">Start a lesson</a>`}`;
    const grid = document.getElementById("wg");
    if (!grid) return;
    const draw = () => {
      const t = normal(document.getElementById("wq").value);
      const shown = t ? list.filter((w) => normal(w.word + " " + w.meaning).includes(t)) : list;
      grid.innerHTML = shown.map((w) => `<button class="wcard" data-word="${esc(w.word)}"><b>${esc(w.word)}</b><span>${esc(w.meaning)}</span><i style="background:${roleColor(w.role)}"></i></button>`).join("")
        || `<p style="color:var(--ink-soft)">Nothing found.</p>`;
    };
    document.getElementById("wq").addEventListener("input", draw);
    grid.addEventListener("click", (e) => { const b = e.target.closest(".wcard"); if (b) showWord(b.dataset.word); });
    draw();
  }

  // ---------- patterns ----------
  function patternsPage() {
    document.title = "Patterns · Learn Bahasa";
    const entries = C.units.flatMap((u) => u.lessons.flatMap((l) => l.steps.filter((s) => s.kind === "learn").map((s) => ({ u, l, s }))));
    view.innerHTML = `<div class="hello"><img src="${faceFor("kak-dewi")}" alt=""><div><h1>Pola</h1><p>How Indonesian sentences fit together.</p></div></div>
      <div class="card chipline" style="margin-bottom:22px">${Object.keys(ROLE_LABEL).filter((r) => r !== "other").map((r) => `<span class="chip"><b style="color:${roleColor(r)};border-color:${roleColor(r)}33;background:${roleColor(r)}12;font-size:15px">${ROLE_LABEL[r]}</b></span>`).join("")}</div>
      <div class="stack">${entries.map(({ u, l, s }) => `<section class="sect"><p style="color:${accent(u.accent)};font-weight:800;font-size:13px">UNIT ${u.number} · ${esc(l.title).toUpperCase()}</p>
        <h2 style="margin-top:4px">${esc(s.title)}</h2><p style="color:var(--ink-soft);margin-bottom:10px">${esc(s.body)}</p>
        ${s.pattern ? `<div class="card chipline">${s.pattern.map((c) => `<span class="chip"><b style="color:${roleColor(c.role)};border-color:${roleColor(c.role)}33;background:${roleColor(c.role)}12">${esc(c.text)}</b><small style="color:${roleColor(c.role)}">${ROLE_LABEL[c.role]}</small></span>`).join("")}</div>` : ""}
        ${s.examples && s.examples.length ? `<div class="card examples" style="margin-top:10px">${s.examples.map((e) => `<div class="ex"><div><b>${words(e.indo)}</b><span>${esc(e.en)}</span></div>${sayButton(e.indo.replace(/ · .*/, ""))}</div>`).join("")}</div>` : ""}</section>`).join("")}
</div>`;
  }

  // ---------- boot ----------
  fetch("/data/content.json", { cache: "no-cache" })
    .then((r) => { if (!r.ok) throw new Error(r.status); return r.json(); })
    .then(async (data) => {
      C = data;
      try { const r = await fetch("/audio/index.json", { cache: "no-cache" }); if (r.ok) audioIndex = await r.json(); } catch { /* no recordings yet */ }
      window.addEventListener("hashchange", route); route();
      // Coming back to the tab (maybe on a new day): refresh the home page so streak and goal are current.
      document.addEventListener("visibilitychange", () => {
        if (document.visibilityState === "visible" && (!location.hash || location.hash === "#/")) homePage();
      });
      // After a sync brings in progress from the app, redraw the home page.
      window.addEventListener("lb:synced", () => { if (!location.hash || location.hash === "#/" ) homePage(); });
      window.addEventListener("lb:auth", () => { if (!location.hash || location.hash === "#/" ) homePage(); });
    })
    .catch(() => { view.innerHTML = `<p style="padding:40px 0">Couldn't load the lessons. Check your connection and refresh.</p>`; });
})();
