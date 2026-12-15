"use strict";

const $ = (s) => document.querySelector(s);
let currentTab = "dashboard";
let logAfter = 0;
let timer = null;

async function api(path, opts = {}) {
  const init = { method: opts.method || "GET", headers: {} };
  if (opts.body !== undefined) {
    init.body = JSON.stringify(opts.body);
    init.headers["Content-Type"] = "application/json";
  }
  const res = await fetch("/api/" + path, init);
  if (res.status === 401) { showLogin(); throw new Error("login required"); }
  const data = await res.json();
  if (!res.ok) throw new Error(data.error || res.statusText);
  return data;
}

function esc(v) {
  return String(v ?? "").replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));
}
const fmtTime = (t) => (t ? new Date(t * 1000).toLocaleString() : "");
function fmtAge(s) {
  if (s < 60) return s + "s";
  if (s < 3600) return Math.floor(s / 60) + "m";
  if (s < 86400) return Math.floor(s / 3600) + "h " + Math.floor((s % 3600) / 60) + "m";
  return Math.floor(s / 86400) + "d " + Math.floor((s % 86400) / 3600) + "h";
}

// cols: [header, fn(row) -> html, className?]
function table(el, rows, cols, empty = "Nothing here yet") {
  const head = "<tr>" + cols.map((c) => `<th>${esc(c[0])}</th>`).join("") + "</tr>";
  const body = rows.length
    ? rows.map((r) => "<tr>" + cols.map((c) => `<td class="${c[2] || ""}">${c[1](r)}</td>`).join("") + "</tr>").join("")
    : `<tr><td class="empty" colspan="${cols.length}">${esc(empty)}</td></tr>`;
  el.innerHTML = head + body;
}

const actionBtn = (label, attrs, cls = "") => `<button class="small ${cls}" ${attrs}>${esc(label)}</button>`;

// --- login -----------------------------------------------------------------------------------
function showLogin() {
  clearInterval(timer);
  $("#app").classList.add("hidden");
  $("#login").classList.remove("hidden");
  $("#password").focus();
}

$("#login-form").addEventListener("submit", async (e) => {
  e.preventDefault();
  const res = await fetch("/api/login", {
    method: "POST", headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ password: $("#password").value }),
  });
  if (res.ok) { $("#login-error").textContent = ""; start(); }
  else $("#login-error").textContent = "Wrong password";
});

// --- tabs ------------------------------------------------------------------------------------
document.querySelectorAll("#tabs button").forEach((b) =>
  b.addEventListener("click", () => {
    document.querySelectorAll("#tabs button").forEach((x) => x.classList.toggle("active", x === b));
    document.querySelectorAll(".tab").forEach((t) => t.classList.add("hidden"));
    currentTab = b.dataset.tab;
    $("#tab-" + currentTab).classList.remove("hidden");
    refresh();
  })
);

const loaders = {
  async dashboard() {
    const s = await api("status");
    const cards = [
      ["Online players", s.online], ["Hosted games", s.hosted], ["Plaza users", s.peerchat_users],
      ["Registered profiles", s.users], ["Consoles", s.consoles], ["GTS deposits", s.gts],
      ["GTS trades", s.gts_trades], ["Battle Tower", s.bt], ["Battle videos", s.videos],
      ["Dress-up photos", s.dressups], ["Boxes", s.boxes], ["Mystery Gifts", s.dls],
    ];
    $("#cards").innerHTML =
      `<div class="card"><div class="n">${esc(fmtAge(s.uptime))}</div><div class="l">Uptime · ${esc(s.public_ip)}</div></div>` +
      cards.map(([l, n]) => `<div class="card"><div class="n">${esc(n)}</div><div class="l">${esc(l)}</div></div>`).join("");
    table($("#listeners"), Object.entries(s.listeners), [
      ["Service", (r) => esc(r[0])],
      ["Address", (r) => esc(r[1])],
      ["", (r) => (String(r[1]).startsWith("error") ? '<span class="badge bad">down</span>' : '<span class="badge ok">up</span>')],
    ]);
    const counters = Object.entries(s.stats).sort((a, b) => a[0].localeCompare(b[0]));
    table($("#counters"), counters, [["Counter", (r) => esc(r[0])], ["Count", (r) => esc(r[1]), "num"]], "No requests yet");
  },

  async online() {
    const o = await api("online");
    table($("#online-players"), o.players, [
      ["Profile", (r) => esc(r.profileid), "num"], ["Name", (r) => esc(r.ingamesn)],
      ["Game", (r) => esc(r.gamecd)], ["IP", (r) => esc(r.ip)],
      ["", (r) => actionBtn("Kick", `data-kick="${r.profileid}"`, "danger")],
    ], "No one is connected");
    table($("#online-hosted"), o.hosted, [
      ["Address", (r) => esc(r.addr)], ["Game", (r) => esc(r.game)],
      ["Registered", (r) => (r.registered ? "yes" : "no")], ["Last heartbeat", (r) => esc(fmtAge(r.age)) + " ago"],
      ["Keys", (r) => esc(Object.entries(r.keys).map(([k, v]) => `${k}=${v}`).join(" "))],
    ], "No hosted games");
    table($("#online-channels"), o.channels, [
      ["Channel", (r) => esc(r.name)], ["Users", (r) => esc(r.users.join(", "))], ["Topic", (r) => esc(r.topic)],
    ], "No channels open");
  },

  async users() {
    const q = encodeURIComponent($("#user-search").value);
    const users = await api("users?q=" + q);
    table($("#users"), users, [
      ["Profile", (r) => esc(r.profileid), "num"], ["Name", (r) => esc(r.ingamesn)],
      ["Unique nick", (r) => esc(r.uniquenick)], ["Game", (r) => esc(r.gamecd)],
      ["User id", (r) => esc(r.userid)], ["Last IP", (r) => esc(r.last_ip)],
      ["Last login", (r) => esc(fmtTime(r.last_login))],
      ["", (r) => (r.online ? '<span class="badge ok">online</span>' : "")],
      ["", (r) => actionBtn(r.banned ? "Unban" : "Ban", `data-ban-user="${r.profileid}" data-v="${r.banned ? 0 : 1}"`, r.banned ? "" : "danger")],
    ]);
    const consoles = await api("consoles");
    table($("#consoles"), consoles, [
      ["MAC", (r) => esc(r.macadr)], ["User id", (r) => esc(r.userid)],
      ["First seen", (r) => esc(fmtTime(r.first_seen))], ["Last seen", (r) => esc(fmtTime(r.last_seen))],
      ["", (r) => actionBtn(r.banned ? "Unban" : "Ban", `data-ban-console="${esc(r.macadr)}" data-v="${r.banned ? 0 : 1}"`, r.banned ? "" : "danger")],
    ]);
  },

  async gts() {
    const rows = await api("gts");
    table($("#gts"), rows, [
      ["Depositor", (r) => esc(r.ingamesn || r.pid)], ["Pokémon", (r) => esc(r.species_name)],
      ["Lv", (r) => esc(r.level), "num"], ["Wants", (r) => esc(r.want_name) + ` <span class="muted">Lv ${esc(r.want_min)}–${esc(r.want_max)}</span>`],
      ["Deposited", (r) => esc(fmtTime(r.deposited))],
      ["Status", (r) => (r.traded ? '<span class="badge ok">traded</span>' : "waiting")],
      ["", (r) => actionBtn("Remove", `data-del="gts/${r.pid}"`, "danger")],
    ], "The GTS is empty");
    const hist = await api("gts_history");
    table($("#gts-history"), hist, [
      ["Time", (r) => esc(fmtTime(r.time))], ["Depositor", (r) => esc(r.depositor), "num"],
      ["Trader", (r) => esc(r.trader), "num"], ["Gave", (r) => esc(r.gave)], ["Got", (r) => esc(r.got)],
    ], "No trades yet");
  },

  async bt() {
    const rows = await api("battle_tower");
    table($("#bt"), rows, [
      ["Rank", (r) => esc(r.rank), "num"], ["Room", (r) => esc(r.room), "num"],
      ["Player", (r) => esc(r.ingamesn || r.pid)], ["Wins", (r) => esc(r.wins), "num"],
      ["Uploaded", (r) => esc(fmtTime(r.created))],
      ["", (r) => actionBtn("Remove", `data-del="battle_tower/${r.id}"`, "danger")],
    ], "No uploads yet");
  },

  async gt() {
    const vids = await api("gt_videos");
    table($("#gt-videos"), vids, [
      ["Video number", (r) => esc(r.code)], ["Uploader", (r) => esc(r.ingamesn || r.pid)],
      ["Saved by players", (r) => esc(r.downloads), "num"], ["Uploaded", (r) => esc(fmtTime(r.created))],
      ["", (r) => actionBtn("Remove", `data-del="gt_videos/${r.number}"`, "danger")],
    ], "No battle videos");
    const dress = await api("gt_dressups");
    table($("#gt-dressups"), dress, [
      ["Id", (r) => esc(r.id), "num"], ["Pokémon", (r) => esc(r.species_name)],
      ["Uploader", (r) => esc(r.ingamesn || r.pid)], ["Uploaded", (r) => esc(fmtTime(r.created))],
      ["", (r) => actionBtn("Remove", `data-del="gt_dressups/${r.id}"`, "danger")],
    ], "No photos");
    const boxes = await api("gt_boxes");
    table($("#gt-boxes"), boxes, [
      ["Id", (r) => esc(r.id), "num"], ["Category", (r) => esc(r.category), "num"],
      ["Uploader", (r) => esc(r.ingamesn || r.pid)], ["Uploaded", (r) => esc(fmtTime(r.created))],
      ["", (r) => actionBtn("Remove", `data-del="gt_boxes/${r.id}"`, "danger")],
    ], "No boxes");
    const rk = await api("rankings");
    table($("#gt-rankings"), rk.rows, [
      ["Week", (r) => esc(r.week === rk.week ? "this week" : rk.week - r.week + " ago")],
      ["Record", (r) => esc(r.record_id), "num"], ["Entries", (r) => esc(r.entries), "num"],
      ["Total", (r) => esc(r.total), "num"],
    ], "No ranking entries");
  },

  async dls() {
    const rows = await api("dls");
    table($("#dls"), rows, [
      ["Id", (r) => esc(r.id), "num"], ["File", (r) => esc(r.filename)], ["Game", (r) => esc(r.gamecd || "all")],
      ["attr1", (r) => esc(r.attr1)], ["attr2", (r) => esc(r.attr2)], ["Size", (r) => esc(r.data) + " B", "num"],
      ["", (r) => actionBtn(r.enabled ? "Disable" : "Enable", `data-dls="${r.id}" data-v="${r.enabled ? 0 : 1}"`)],
      ["", (r) => actionBtn("Delete", `data-del="dls/${r.id}"`, "danger")],
    ], "No gifts uploaded");
  },

  async settings() {
    const s = await api("settings");
    const f = $("#settings-form");
    for (const [k, v] of Object.entries(s)) if (f.elements[k] && document.activeElement !== f.elements[k]) f.elements[k].value = v ?? "";
    $("#config").textContent = JSON.stringify(await api("config"), null, 2);
  },

  async logs() {
    const lines = await api("logs?after=" + logAfter);
    if (!lines.length) return;
    logAfter = lines[lines.length - 1].n;
    const filter = $("#log-filter").value.toLowerCase();
    const pre = $("#logs");
    const frag = lines
      .filter((l) => !filter || (l.service + " " + l.msg).toLowerCase().includes(filter))
      .map((l) => `<span class="lv-${esc(l.level)}">${esc(new Date(l.time * 1000).toLocaleTimeString())} ${esc(l.level.padEnd(7))} ${esc(l.service.padEnd(10))} ${esc(l.msg)}</span>\n`)
      .join("");
    pre.insertAdjacentHTML("beforeend", frag);
    while (pre.childNodes.length > 4000) pre.removeChild(pre.firstChild);
    if ($("#log-follow").checked) pre.scrollTop = pre.scrollHeight;
  },
};

async function refresh() {
  try { await loaders[currentTab](); } catch (e) { console.warn(e); }
}

// --- actions ---------------------------------------------------------------------------------
document.addEventListener("click", async (e) => {
  const b = e.target.closest("button");
  if (!b) return;
  const d = b.dataset;
  try {
    if (d.del) {
      if (!confirm("Remove this entry?")) return;
      await api(d.del, { method: "DELETE" });
    } else if (d.banUser) {
      await api("users/" + d.banUser, { method: "POST", body: { banned: d.v === "1" } });
    } else if (d.banConsole) {
      await api("consoles/" + encodeURIComponent(d.banConsole), { method: "POST", body: { banned: d.v === "1" } });
    } else if (d.kick) {
      await api("kick/" + d.kick, { method: "POST" });
    } else if (d.dls) {
      await api("dls/" + d.dls, { method: "POST", body: { enabled: d.v === "1" } });
    } else return;
    refresh();
  } catch (err) { alert(err.message); }
});

$("#user-search").addEventListener("input", () => refresh());
$("#log-filter").addEventListener("input", () => { logAfter = 0; $("#logs").textContent = ""; refresh(); });

$("#dls-form").addEventListener("submit", async (e) => {
  e.preventDefault();
  const file = $("#dls-file").files[0];
  if (!file) return;
  const buf = new Uint8Array(await file.arrayBuffer());
  let bin = "";
  for (let i = 0; i < buf.length; i += 0x8000) bin += String.fromCharCode.apply(null, buf.subarray(i, i + 0x8000));
  await api("dls", { method: "POST", body: {
    filename: file.name, data: btoa(bin), gamecd: $("#dls-gamecd").value.trim(),
    attr1: $("#dls-attr1").value.trim(), attr2: $("#dls-attr2").value.trim(),
  } });
  e.target.reset();
  refresh();
});

$("#settings-form").addEventListener("submit", async (e) => {
  e.preventDefault();
  const f = e.target;
  const body = {};
  for (const el of f.elements) if (el.name) body[el.name] = el.type === "number" ? Number(el.value) : el.value.trim();
  await api("settings", { method: "POST", body });
  $("#settings-saved").textContent = "Saved " + new Date().toLocaleTimeString();
});

// --- start -----------------------------------------------------------------------------------
async function start() {
  try { await api("status"); } catch { return; }
  $("#login").classList.add("hidden");
  $("#app").classList.remove("hidden");
  refresh();
  clearInterval(timer);
  timer = setInterval(() => { if (currentTab !== "settings" && currentTab !== "dls") refresh(); }, 3000);
}
start();
