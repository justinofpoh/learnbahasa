/* Learn Bahasa on the web: the daily habit.
   Streak, daily goal, streak freezes, spaced review of every graded step, and badges.
   Everything lives in this browser's localStorage under "lb.*". */
(function () {
  "use strict";

  const read = (k, d) => { try { const v = localStorage.getItem("lb." + k); return v ? JSON.parse(v) : d; } catch { return d; } };
  // Habit keys travel in the signed-in sync document (account.js), so a change schedules a sync.
  const SYNCED = new Set(["days", "frozen", "freezes", "bestStreak", "goal", "srs", "badges", "counts", "stageStars", "chatStars"]);
  const write = (k, v) => {
    try { localStorage.setItem("lb." + k, JSON.stringify(v)); } catch { /* private mode */ }
    if (SYNCED.has(k) && window.LBAccount && !importing) window.LBAccount.schedule();
  };
  let importing = false;

  // ---------- days ----------
  const pad = (n) => String(n).padStart(2, "0");
  const dayKey = (d = new Date()) => `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
  const addDays = (key, n) => { const [y, m, d] = key.split("-").map(Number); return dayKey(new Date(y, m - 1, d + n)); };
  const today = () => dayKey();

  const days = () => read("days", {});        // { "2026-11-20": 34 }  XP earned that day
  const frozen = () => read("frozen", []);    // days a streak freeze covered
  const freezes = () => read("freezes", 0);   // freezes in the bank (max 2)
  const MAX_FREEZES = 2;

  const GOALS = [
    { xp: 20, name: "Casual", note: "One lesson a day" },
    { xp: 30, name: "Steady", note: "A lesson and a review" },
    { xp: 50, name: "Serious", note: "Two lessons and a chat" },
  ];
  const goal = () => read("goal", 30);
  const setGoal = (xp) => write("goal", xp);

  const earned = (k) => (days()[k] || 0) > 0;
  const covered = (k) => earned(k) || frozen().includes(k);
  const todayXP = () => days()[today()] || 0;

  /** Days in a row with practice, ending today, or yesterday while today is still open. Frozen days hold the chain. */
  function streak() {
    let k = today();
    if (!covered(k)) k = addDays(k, -1);
    let n = 0;
    while (covered(k)) { if (earned(k)) n++; k = addDays(k, -1); }
    return n;
  }
  const atRisk = () => streak() > 0 && todayXP() === 0;
  const best = () => Math.max(read("bestStreak", 0), streak());

  /** The last seven days, oldest first, for the week strip. */
  function week() {
    const t = today();
    return Array.from({ length: 7 }, (_, i) => {
      const k = addDays(t, i - 6);
      const [y, m, d] = k.split("-").map(Number);
      return { key: k, label: "SMTWTFS"[new Date(y, m - 1, d).getDay()], xp: days()[k] || 0, frozen: frozen().includes(k), isToday: i === 6 };
    });
  }

  /** Adds XP to today. Returns what changed so the UI can celebrate it. */
  function award(xp) {
    const t = today();
    const d = days();
    const firstToday = !(d[t] > 0);
    let usedFreeze = false, earnedFreeze = false;
    if (firstToday) {
      // Missed exactly yesterday, with a streak before it: a freeze in the bank covers the gap.
      const y = addDays(t, -1), yy = addDays(t, -2);
      if (!covered(y) && covered(yy) && freezes() > 0) {
        write("frozen", [...frozen(), y]);
        write("freezes", freezes() - 1);
        usedFreeze = true;
      }
    }
    const beforeXP = d[t] || 0;
    d[t] = beforeXP + xp;
    write("days", d);
    const s = streak();
    if (s > read("bestStreak", 0)) write("bestStreak", s);
    if (firstToday && s > 0 && s % 7 === 0 && freezes() < MAX_FREEZES) { write("freezes", freezes() + 1); earnedFreeze = true; }
    const g = goal();
    return { xp, todayXP: d[t], goal: g, goalMet: d[t] >= g, goalJustMet: beforeXP < g && d[t] >= g, streak: s, streakUp: firstToday, usedFreeze, earnedFreeze };
  }

  // ---------- levels ----------
  // Level n needs 60·n XP more than level n−1: 60, 180, 360, 600, 900…
  const levelFloor = (n) => 30 * n * (n - 1);
  function level(xp) {
    let n = 1;
    while (xp >= levelFloor(n + 1)) n++;
    const from = levelFloor(n), to = levelFloor(n + 1);
    return { n, into: xp - from, span: to - from, toNext: to - xp };
  }

  // ---------- spaced review ----------
  // Every graded step is a card: "<lessonId>#<stepIndex>". Right answers push it further out; a miss brings it back today.
  const INTERVALS = [0, 1, 3, 7, 16, 35];
  const srs = () => read("srs", {});
  function grade(key, ok) {
    const all = srs();
    const card = all[key] || { box: 0, due: today(), seen: 0, missed: 0 };
    card.seen++;
    if (ok) card.box = Math.min(INTERVALS.length - 1, card.box + 1);
    else { card.box = 0; card.missed++; }
    card.due = addDays(today(), ok ? INTERVALS[card.box] : 0);
    card.last = today();
    all[key] = card;
    write("srs", all);
  }
  /** Cards due today or earlier, shakiest first. */
  function due() {
    const t = today();
    return Object.entries(srs())
      .filter(([, c]) => c.due <= t)
      .sort((a, b) => a[1].box - b[1].box || a[1].due.localeCompare(b[1].due))
      .map(([key, c]) => ({ key, ...c }));
  }
  /** How well a lesson is holding: 0…1 from its cards' boxes. */
  function strength(lessonId) {
    const cards = Object.entries(srs()).filter(([k]) => k.startsWith(lessonId + "#")).map(([, c]) => c);
    if (!cards.length) return null;
    const t = today();
    const score = cards.reduce((sum, c) => sum + (c.due < t ? Math.max(0, c.box - 1) : c.box) / (INTERVALS.length - 1), 0);
    return score / cards.length;
  }
  const mastered = () => Object.values(srs()).filter((c) => c.box >= 3).length;

  // ---------- badges ----------
  // Checked after every lesson, review and chat. Each has a test against a snapshot of progress.
  const BADGES = [
    { id: "first-lesson", icon: "🌱", name: "First steps", how: "Finish your first lesson", test: (s) => s.lessons >= 1 },
    { id: "first-chat", icon: "💬", name: "First chat", how: "Finish a chat", test: (s) => s.chats >= 1 },
    { id: "streak-3", icon: "🔥", name: "Warming up", how: "Practise 3 days in a row", test: (s) => s.best >= 3 },
    { id: "streak-7", icon: "🌶️", name: "Pedas!", how: "Practise 7 days in a row", test: (s) => s.best >= 7 },
    { id: "streak-30", icon: "🌋", name: "Gunung api", how: "Practise 30 days in a row", test: (s) => s.best >= 30 },
    { id: "perfect", icon: "🎯", name: "Tepat sekali", how: "Get every question right first time", test: (s) => s.perfect >= 1 },
    { id: "reviewer", icon: "🔁", name: "It sticks", how: "Finish 5 reviews", test: (s) => s.reviews >= 5 },
    { id: "goal-7", icon: "📅", name: "Every day counts", how: "Meet your daily goal on 7 days", test: (s) => s.goalDays >= 7 },
    { id: "stage-3", icon: "🧭", name: "Getting around", how: "Finish 3 stages", test: (s) => s.stages >= 3 },
    { id: "chats-5", icon: "🏘️", name: "Kenal tetangga", how: "Chat with 5 neighbours", test: (s) => s.chats >= 5 },
    { id: "mastered-50", icon: "🧠", name: "Hafal", how: "Hold 50 answers for a week or more", test: (s) => s.mastered >= 50 },
    { id: "crown", icon: "👑", name: "Juara", how: "Get three stars in a stage challenge", test: (s) => s.crowns >= 1 },
    { id: "smooth-talker", icon: "🗣️", name: "Lancar ngobrol", how: "Finish a chat without a wrong turn", test: (s) => s.chatsThree >= 1 },
    { id: "xp-1000", icon: "⭐", name: "Seribu", how: "Earn 1,000 XP", test: (s) => s.xp >= 1000 },
    { id: "all-stages", icon: "🏆", name: "Lancar", how: "Finish every stage", test: (s) => s.allStages },
  ];
  const badges = () => read("badges", {}); // id -> day earned
  function bump(counter) { const c = read("counts", {}); c[counter] = (c[counter] || 0) + 1; write("counts", c); }
  const counts = () => read("counts", {});
  function goalDays() { const g = goal(); return Object.values(days()).filter((x) => x >= g).length; }
  /** Returns badges newly earned by this snapshot. */
  function checkBadges(snap) {
    const have = badges();
    const s = { ...snap, best: best(), mastered: mastered(), goalDays: goalDays(), reviews: counts().reviews || 0, perfect: counts().perfect || 0 };
    const fresh = BADGES.filter((b) => !have[b.id] && b.test(s));
    if (fresh.length) { fresh.forEach((b) => { have[b.id] = today(); }); write("badges", have); }
    return fresh;
  }

  // ---------- where you left off ----------
  const resume = () => read("resume", null);
  const setResume = (r) => write("resume", r);
  const clearResume = () => { try { localStorage.removeItem("lb.resume"); } catch { /* private mode */ } };

  // ---------- sync ----------
  // The habit state as one object for the shared progress document, and a merge that only ever grows it.
  function exportDoc() {
    return { v: 1, days: days(), frozen: frozen(), freezes: freezes(), bestStreak: read("bestStreak", 0), goal: goal(),
      srs: srs(), badges: badges(), counts: counts(), stageStars: read("stageStars", {}), chatStars: read("chatStars", {}) };
  }
  const maxMap = (a = {}, b = {}) => { const o = { ...a }; for (const [k, v] of Object.entries(b)) o[k] = Math.max(o[k] || 0, v || 0); return o; };
  /** Merges a remote habit doc into this browser and returns the merged doc. Nothing earned is ever lost. */
  function importDoc(remote) {
    const here = exportDoc();
    if (!remote || typeof remote !== "object") return here;
    const srsMerged = { ...here.srs };
    for (const [k, c] of Object.entries(remote.srs || {})) {
      const mine = srsMerged[k];
      // The card reviewed most recently wins; on a tie, the one seen more often.
      if (!mine || (c.last || "") > (mine.last || "") || ((c.last || "") === (mine.last || "") && (c.seen || 0) > (mine.seen || 0))) srsMerged[k] = c;
    }
    const badgesMerged = { ...here.badges };
    for (const [k, d] of Object.entries(remote.badges || {})) if (!badgesMerged[k] || d < badgesMerged[k]) badgesMerged[k] = d;
    const merged = {
      v: 1,
      days: maxMap(here.days, remote.days),
      frozen: [...new Set([...(here.frozen || []), ...(remote.frozen || [])])].sort(),
      freezes: Math.max(here.freezes || 0, remote.freezes || 0),
      bestStreak: Math.max(here.bestStreak || 0, remote.bestStreak || 0),
      goal: here.goal || remote.goal || 30,
      srs: srsMerged,
      badges: badgesMerged,
      counts: maxMap(here.counts, remote.counts),
      stageStars: maxMap(here.stageStars, remote.stageStars),
      chatStars: maxMap(here.chatStars, remote.chatStars),
    };
    importing = true;
    for (const k of ["days", "frozen", "freezes", "bestStreak", "goal", "srs", "badges", "counts", "stageStars", "chatStars"]) write(k, merged[k]);
    importing = false;
    return merged;
  }

  window.LBHabits = {
    exportDoc, importDoc,
    today, addDays, dayKey,
    GOALS, goal, setGoal, todayXP, streak, atRisk, best, week, freezes, MAX_FREEZES, award,
    level, grade, due, strength, mastered, srs,
    BADGES, badges, checkBadges, bump, counts,
    resume, setResume, clearResume,
  };
})();
