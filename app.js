const wrapper = document.getElementById("asci-wrapper");
const tabBar = document.getElementById("tab-bar");
const menuList = document.getElementById("menu-list");
const footerCounter = document.getElementById("footer-counter");
const descText = document.getElementById("desc-text");
const watermark = document.getElementById("watermark");
const wmInfo = document.getElementById("wm-info");
const freecamHud = document.getElementById("freecam-hud");
const fcCrosshair = document.getElementById("fc-crosshair");
const fcTargetPill = document.getElementById("fc-target-pill");
const fcCounter = document.getElementById("fc-counter");
const fcPrev = document.getElementById("fc-prev");
const fcActiveLabel = document.getElementById("fc-active-label");
const fcActiveTag = document.getElementById("fc-active-tag");
const fcNext = document.getElementById("fc-next");
const damagerFovEl = document.getElementById("damager-fov");
const damagerDotEl = document.getElementById("damager-dot");
const keybindsHud = document.getElementById("keybinds-hud");
const keybindsCount = document.getElementById("keybinds-count");
const keybindsList = document.getElementById("keybinds-list");
const adminRadarHud = document.getElementById("admin-radar-hud");
const adminRadarCount = document.getElementById("admin-radar-count");
const adminRadarList = document.getElementById("admin-radar-list");
const loaderOverlay = document.getElementById("loader-overlay");
const loaderBarFill = document.getElementById("loader-bar-fill");
const loaderStatus = document.getElementById("loader-status");
const loaderPct = document.getElementById("loader-pct");
const loaderMenuKey = document.getElementById("loader-menu-key");
const bindModal = document.getElementById("bind-modal");
const bindModalFeature = document.getElementById("bind-modal-feature");
const bindModalCurrent = document.getElementById("bind-modal-current");

const isFiveM = typeof GetParentResourceName === "function";

const SVG_ICONS = {
    self: '<svg viewBox="0 0 24 24" width="14" height="14" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>',
    players: '<svg viewBox="0 0 24 24" width="14" height="14" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg>',
    vehicle: '<svg viewBox="0 0 24 24" width="14" height="14" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M14 16H9m10 0h3v-3.15a1 1 0 0 0-.84-.99L16 11l-2.7-3.6a1 1 0 0 0-.8-.4H5.24a2 2 0 0 0-1.8 1.1l-.8 1.63A6 6 0 0 0 2 12.42V16h2"/><circle cx="6.5" cy="16.5" r="2.5"/><circle cx="16.5" cy="16.5" r="2.5"/></svg>',
    radar: '<svg viewBox="0 0 24 24" width="14" height="14" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="10"/><circle cx="12" cy="12" r="6"/><circle cx="12" cy="12" r="2"/><line x1="12" y1="12" x2="19" y2="5"/></svg>',
    weapon: '<svg viewBox="0 0 24 24" width="14" height="14" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="10"/><line x1="22" y1="12" x2="18" y2="12"/><line x1="6" y1="12" x2="2" y2="12"/><line x1="12" y1="6" x2="12" y2="2"/><line x1="12" y1="22" x2="12" y2="18"/></svg>',
    visuals: '<svg viewBox="0 0 24 24" width="14" height="14" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg>',
    protections: '<svg viewBox="0 0 24 24" width="14" height="14" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>',
    search: '<svg viewBox="0 0 24 24" width="14" height="14" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>',
    settings: '<svg viewBox="0 0 24 24" width="14" height="14" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-4 0v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1 0-4h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 2.83-2.83l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z"/></svg>',
};

function postNui(event, data = {}) {
    if (!isFiveM) return;
    fetch(`https://${GetParentResourceName()}/${event}`, {
        method: "POST",
        headers: { "Content-Type": "application/json; charset=UTF-8" },
        body: JSON.stringify(data),
    }).catch(() => {});
}

function setAccent(r, g, b) {
    document.documentElement.style.setProperty("--accent-r", r);
    document.documentElement.style.setProperty("--accent-g", g);
    document.documentElement.style.setProperty("--accent-b", b);
}

function renderMenu(payload) {
    if (payload.accent) {
        setAccent(payload.accent.r, payload.accent.g, payload.accent.b);
    }

    if (payload.watermark) {
        watermark.classList.remove("hidden");
        wmInfo.textContent = payload.serverInfo || "FiveM";
    } else {
        watermark.classList.add("hidden");
    }

    if (payload.open === false) {
        wrapper.classList.add("hidden");
        return;
    }
    wrapper.classList.remove("hidden");

    // Position
    if (typeof payload.posX === "number" && typeof payload.posY === "number") {
        wrapper.style.left = `${payload.posX * 100}vw`;
        wrapper.style.top = `${payload.posY * 100}vh`;
    }

    // Tabs / Breadcrumb Pill Bar
    tabBar.innerHTML = "";
    const tabs = payload.tabs && payload.tabs.length > 0
        ? payload.tabs
        : [{ id: payload.page, label: payload.subtitle || "MAIN MENU" }];

    tabs.forEach((tab) => {
        const pill = document.createElement("div");
        pill.className = "tab-pill" + (tab.active ? " active" : "");
        pill.textContent = tab.label;
        pill.onclick = () => postNui("asci_select_tab", { tab: tab.id });
        tabBar.appendChild(pill);
    });

    // Menu Items
    const items = payload.items || [];
    const cursor = payload.cursor || 1;
    menuList.innerHTML = "";

    items.forEach((item, index) => {
        const idx = index + 1;
        if (item.type === "divider") {
            const div = document.createElement("div");
            div.className = "menu-divider";
            div.textContent = item.label;
            menuList.appendChild(div);
            return;
        }
        const row = document.createElement("div");
        row.className = "menu-item" + (idx === cursor ? " selected" : "");

        // Left side (icon + label)
        const left = document.createElement("div");
        left.className = "item-left";

        if (item.icon) {
            const ic = document.createElement("span");
            ic.className = "item-icon";
            if (SVG_ICONS[item.icon]) {
                ic.innerHTML = SVG_ICONS[item.icon];
            } else {
                ic.textContent = item.icon;
            }
            left.appendChild(ic);
        }

        const lbl = document.createElement("span");
        lbl.className = "item-label";
        lbl.textContent = item.label;
        left.appendChild(lbl);

        // Right side (warning + control)
        const right = document.createElement("div");
        right.className = "item-right";

        if (item.warn) {
            const warn = document.createElement("span");
            warn.className = "warn-badge";
            warn.textContent = "▲";
            right.appendChild(warn);
        }

        if (item.bind) {
            const bdg = document.createElement("span");
            bdg.className = "bind-badge";
            bdg.textContent = item.bind;
            right.appendChild(bdg);
        }

        if (item.type === "submenu") {
            const chev = document.createElement("span");
            chev.className = "chevron";
            chev.textContent = "›";
            right.appendChild(chev);
        } else if (item.type === "toggle") {
            const sw = document.createElement("div");
            sw.className = "toggle-switch" + (item.value ? " on" : "");
            right.appendChild(sw);
        } else if (item.type === "slider") {
            const wrap = document.createElement("div");
            wrap.className = "slider-wrap";

            const track = document.createElement("div");
            track.className = "slider-track";

            const fill = document.createElement("div");
            fill.className = "slider-fill";
            const min = item.min ?? 0;
            const max = item.max ?? 100;
            const pct = Math.max(0, Math.min(100, ((item.value - min) / (max - min || 1)) * 100));
            fill.style.width = `${pct}%`;

            track.appendChild(fill);

            const val = document.createElement("span");
            val.className = "slider-val";
            val.textContent = Number.isInteger(item.step) ? Math.round(item.value) : Number(item.value).toFixed(2);

            wrap.appendChild(track);
            wrap.appendChild(val);
            right.appendChild(wrap);
        } else if (item.type === "choice") {
            const ch = document.createElement("span");
            ch.className = "choice-val";
            ch.textContent = `< ${item.display || item.value} >`;
            right.appendChild(ch);
        }

        row.appendChild(left);
        row.appendChild(right);

        row.onclick = () => postNui("asci_click_item", { index: idx });
        menuList.appendChild(row);

        if (idx === cursor) {
            row.scrollIntoView({ block: "nearest" });
            descText.textContent = item.desc || payload.desc || "ASCI Menu";
        }
    });

    if (items.length === 0) {
        descText.textContent = "No items available";
    }

    footerCounter.textContent = `${items.length > 0 ? cursor : 0} / ${items.length}`;
}

function renderHud(payload) {
    if (payload.accent) {
        setAccent(payload.accent.r, payload.accent.g, payload.accent.b);
    }

    // Freecam Scroll HUD
    const fc = payload.freecam;
    if (fc && fc.active) {
        freecamHud.classList.remove("hidden");
        fcCounter.textContent = `${fc.index || 1} / ${fc.total || 1}`;
        fcPrev.textContent = fc.prev || "";
        fcActiveLabel.textContent = fc.current || "";
        fcNext.textContent = fc.next || "";

        if (fc.statusTag) {
            fcActiveTag.textContent = fc.statusTag;
            fcActiveTag.classList.remove("hidden");
        } else {
            fcActiveTag.classList.add("hidden");
        }

        if (fc.target) {
            fcCrosshair.classList.add("locked");
            fcTargetPill.textContent = fc.target;
            fcTargetPill.classList.remove("hidden");
        } else {
            fcCrosshair.classList.remove("locked");
            fcTargetPill.classList.add("hidden");
        }
    } else {
        freecamHud.classList.add("hidden");
    }

    // Damager FOV & Target Lock Dot
    const dmg = payload.damager;
    if (dmg && dmg.enabled && dmg.drawFov && dmg.fov > 0) {
        const sh = dmg.sh || 1080;
        const sizeVh = Math.max(1.5, ((dmg.fov * 2) / sh) * 100);
        damagerFovEl.style.width = `${sizeVh}vh`;
        damagerFovEl.style.height = `${sizeVh}vh`;
        if (dmg.rainbow) {
            const hue = Math.floor((Date.now() * 0.08) % 360);
            damagerFovEl.style.borderColor = `hsla(${hue}, 95%, 62%, 0.82)`;
            damagerFovEl.style.boxShadow = `0 0 12px hsla(${hue}, 95%, 62%, 0.30)`;
        } else {
            damagerFovEl.style.borderColor = "rgba(245, 90, 105, 0.78)";
            damagerFovEl.style.boxShadow = "0 0 10px rgba(245, 90, 105, 0.22)";
        }
        damagerFovEl.classList.remove("hidden");
    } else {
        damagerFovEl.classList.add("hidden");
    }

    if (dmg && dmg.enabled && dmg.dot) {
        damagerDotEl.style.left = `${dmg.dot.x * 100}vw`;
        damagerDotEl.style.top = `${dmg.dot.y * 100}vh`;
        damagerDotEl.classList.remove("hidden");
    } else {
        damagerDotEl.classList.add("hidden");
    }

    // Keybinds HUD
    const binds = payload.keybinds;
    if (binds && binds.show && Array.isArray(binds.items) && binds.items.length > 0) {
        keybindsHud.classList.remove("hidden");
        keybindsCount.textContent = String(binds.items.length);
        keybindsList.innerHTML = "";
        binds.items.forEach((b) => {
            const row = document.createElement("div");
            row.className = "hud-row";

            const left = document.createElement("div");
            left.className = "hud-row-left";
            const badge = document.createElement("span");
            badge.className = "bind-badge";
            badge.textContent = b.key;
            const lbl = document.createElement("span");
            lbl.className = "hud-row-label";
            lbl.textContent = b.label;
            left.appendChild(badge);
            left.appendChild(lbl);
            row.appendChild(left);

            if (typeof b.active === "boolean") {
                const st = document.createElement("span");
                st.className = "hud-state" + (b.active ? " on" : "");
                st.textContent = b.active ? "ON" : "OFF";
                row.appendChild(st);
            }
            keybindsList.appendChild(row);
        });
    } else {
        keybindsHud.classList.add("hidden");
    }

    // Grand Admin Radar
    const adm = payload.adminRadar;
    if (adm && adm.show) {
        adminRadarHud.classList.remove("hidden");
        const list = Array.isArray(adm.items) ? adm.items : [];
        adminRadarCount.textContent = String(list.length);
        adminRadarList.innerHTML = "";
        if (list.length === 0) {
            const empty = document.createElement("div");
            empty.className = "hud-empty";
            empty.textContent = "Clear";
            adminRadarList.appendChild(empty);
        } else {
            list.forEach((a) => {
                const row = document.createElement("div");
                row.className = "hud-row";
                const left = document.createElement("div");
                left.className = "hud-row-left";
                const tag = document.createElement("span");
                tag.className = "hud-state adm";
                tag.textContent = a.tag || "ADMIN";
                const lbl = document.createElement("span");
                lbl.className = "hud-row-label";
                lbl.textContent = a.label || "";
                left.appendChild(tag);
                left.appendChild(lbl);
                row.appendChild(left);
                const dist = document.createElement("span");
                dist.className = "hud-card-meta";
                dist.textContent = a.dist || "";
                row.appendChild(dist);
                adminRadarList.appendChild(row);
            });
        }
    } else {
        adminRadarHud.classList.add("hidden");
    }

    // Press-Key-To-Bind Modal
    const bp = payload.bindPrompt;
    if (bp && bp.active) {
        bindModalFeature.textContent = bp.feature || "Feature";
        bindModalCurrent.textContent = `Current: ${bp.current || "None"}`;
        bindModal.classList.remove("hidden");
    } else {
        bindModal.classList.add("hidden");
    }
}

let loaderDrivenByLua = false;
let loaderVisualPct = 12;
let loaderTargetPct = 12;
let loaderRafId = 0;

function tickLoaderTween() {
    const diff = loaderTargetPct - loaderVisualPct;
    if (Math.abs(diff) <= 0.35) {
        loaderVisualPct = loaderTargetPct;
        loaderRafId = 0;
    } else {
        loaderVisualPct += diff * 0.16;
        loaderRafId = requestAnimationFrame(tickLoaderTween);
    }
    if (loaderBarFill) loaderBarFill.style.width = `${loaderVisualPct.toFixed(1)}%`;
    if (loaderPct) loaderPct.textContent = `${Math.round(loaderVisualPct)}%`;
}

function setLoaderProgress(pct) {
    loaderTargetPct = Math.max(loaderTargetPct, Math.max(0, Math.min(100, pct)));
    if (!loaderRafId) loaderRafId = requestAnimationFrame(tickLoaderTween);
}

const loaderFallbackSteps = [
    { pct: 38, status: "Loading PHANTOM hooks..." },
    { pct: 72, status: "Initializing bypass & binds..." },
    { pct: 100, status: "Ready" },
];
let loaderFallbackStep = 0;
const loaderFallbackTimer = setInterval(() => {
    if (loaderDrivenByLua || !loaderOverlay || loaderOverlay.classList.contains("hidden")) {
        clearInterval(loaderFallbackTimer);
        return;
    }
    if (loaderFallbackStep < loaderFallbackSteps.length) {
        const s = loaderFallbackSteps[loaderFallbackStep++];
        setLoaderProgress(s.pct);
        if (loaderStatus) loaderStatus.textContent = s.status;
    } else {
        clearInterval(loaderFallbackTimer);
        hideLoaderOverlay();
    }
}, 520);

function hideLoaderOverlay() {
    if (!loaderOverlay || loaderOverlay.classList.contains("hidden")) return;
    setLoaderProgress(100);
    loaderOverlay.classList.add("fade-out");
    setTimeout(() => {
        if (loaderOverlay) loaderOverlay.classList.add("hidden");
    }, 280);
}

function renderLoader(payload) {
    loaderDrivenByLua = true;
    clearInterval(loaderFallbackTimer);
    if (payload.accent) {
        setAccent(payload.accent.r, payload.accent.g, payload.accent.b);
    }
    if (payload.menuKey && loaderMenuKey) {
        loaderMenuKey.textContent = payload.menuKey;
    }
    if (typeof payload.progress === "number") {
        setLoaderProgress(payload.progress);
    }
    if (payload.status && loaderStatus) {
        loaderStatus.textContent = payload.status;
    }
    if (payload.show === false) {
        hideLoaderOverlay();
    } else if (loaderOverlay) {
        loaderOverlay.classList.remove("hidden", "fade-out");
    }
}

window.addEventListener("message", (event) => {
    const data = event.data;
    if (!data) return;
    if (data.type === "render") {
        if (!loaderDrivenByLua && data.open) {
            hideLoaderOverlay();
        }
        renderMenu(data);
    } else if (data.type === "hud") {
        renderHud(data);
    } else if (data.type === "loader") {
        renderLoader(data);
    }
});

// Standalone browser preview fallback only when opened with ?preview=1 or local file://
const isPreview = window.location.protocol === "file:" || new URLSearchParams(window.location.search).get("preview") === "1";
if (!isFiveM && isPreview) {
    clearInterval(loaderFallbackTimer);
    if (loaderOverlay) loaderOverlay.classList.add("hidden");
    document.body.style.background = "radial-gradient(circle at center, #232730 0%, #111318 100%)";
    let demoCursor = 1;
    const demoItems = [
        { label: "Self", icon: "self", type: "submenu", desc: "Health, Movement, Wardrobe, Peds, Animations & Walk Styles" },
        { label: "Players", icon: "players", type: "submenu", desc: "Online Players, Spectate, Troll & Vehicle Actions" },
        { label: "Vehicle", icon: "vehicle", type: "submenu", desc: "Spawner, Addons, Your Vehicle & Tuning" },
        { label: "Weapon", icon: "weapon", type: "submenu", desc: "Weapon General, Visuals & Play Game Guns" },
        { label: "Visuals", icon: "visuals", type: "submenu", desc: "ESP, Vision, World Weather/Time & Camera" },
        { label: "Protections", icon: "protections", type: "submenu", desc: "Anti-Ragdoll, Anti-Taze, Anti-Freeze & Entity Protections" },
        { label: "Search", icon: "search", type: "submenu", desc: "Search across all menu features" },
        { label: "Settings", icon: "settings", type: "submenu", desc: "Keybinds, Configs, Themes & Teleports" },
    ];

    const renderDemo = () => renderMenu({
        open: true,
        watermark: true,
        serverInfo: "FiveM | Preview",
        tabs: [{ id: "main", label: "MAIN MENU", active: true }],
        items: demoItems,
        cursor: demoCursor,
    });

    renderDemo();
    window.addEventListener("keydown", (e) => {
        if (e.key === "ArrowDown") {
            demoCursor = (demoCursor % demoItems.length) + 1;
            renderDemo();
        } else if (e.key === "ArrowUp") {
            demoCursor = ((demoCursor - 2 + demoItems.length) % demoItems.length) + 1;
            renderDemo();
        }
    });
}
