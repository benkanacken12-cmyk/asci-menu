const wrapper = document.getElementById("asci-wrapper");
const tabBar = document.getElementById("tab-bar");
const menuList = document.getElementById("menu-list");
const footerCounter = document.getElementById("footer-counter");
const descText = document.getElementById("desc-text");
const watermark = document.getElementById("watermark");
const wmInfo = document.getElementById("wm-info");

const isFiveM = typeof GetParentResourceName === "function";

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
        const row = document.createElement("div");
        row.className = "menu-item" + (idx === cursor ? " selected" : "");

        // Left side (icon + label)
        const left = document.createElement("div");
        left.className = "item-left";

        if (item.icon) {
            const ic = document.createElement("span");
            ic.className = "item-icon";
            ic.textContent = item.icon;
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

window.addEventListener("message", (event) => {
    const data = event.data;
    if (!data) return;
    if (data.type === "render") {
        renderMenu(data);
    }
});

// Standalone browser preview fallback only when opened with ?preview=1 or local file://
const isPreview = window.location.protocol === "file:" || new URLSearchParams(window.location.search).get("preview") === "1";
if (!isFiveM && isPreview) {
    document.body.style.background = "radial-gradient(circle at center, #232730 0%, #111318 100%)";
    let demoCursor = 1;
    const demoItems = [
        { label: "Self", icon: "👤", type: "submenu", desc: "Health, Movement, Wardrobe, Peds, Animations & Walk Styles" },
        { label: "Players", icon: "👥", type: "submenu", desc: "Online Players, Spectate, Troll & Vehicle Actions" },
        { label: "Vehicle", icon: "🚗", type: "submenu", desc: "Spawner, Addons, Your Vehicle & Tuning" },
        { label: "Weapon", icon: "🔫", type: "submenu", desc: "Weapon General, Visuals & Play Game Guns" },
        { label: "Visuals", icon: "👁️", type: "submenu", desc: "ESP, Vision, World Weather/Time & Camera" },
        { label: "Protections", icon: "🛡️", type: "submenu", desc: "Anti-Ragdoll, Anti-Taze, Anti-Freeze & Entity Protections" },
        { label: "Search", icon: "🔍", type: "submenu", desc: "Search across all menu features" },
        { label: "Settings", icon: "⚙️", type: "submenu", desc: "Keybinds, Configs, Themes & Teleports" },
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
