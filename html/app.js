(() => {
    'use strict';

    const RES = (typeof GetParentResourceName !== 'undefined') ? GetParentResourceName() : 'jrmy_armory';
    const $ = (s, r = document) => r.querySelector(s);
    const $$ = (s, r = document) => Array.from(r.querySelectorAll(s));

    const state = {
        config: null,
        session: { isAdmin: false, whitelistOnly: false, allowed: [] },
        allowed: new Set(),
        lang: 'es',
        muted: false,
        cat: 'all',
        skinGroup: 0,
        scope: 'all',
        picked: new Set(),
    };

    /* ---------------- i18n ---------------- */
    const I18N = {
        es: {
            title: 'Armería', 'badge.member': 'Acceso activo',
            'role.admin': 'Administrador', 'role.member': 'Miembro',
            'tab.weapons': 'Armas', 'tab.skins': 'Skins', 'tab.customize': 'Personalizar', 'tab.admin': 'Admin',
            'search.weapons': 'Buscar arma...', 'cat.all': 'Todas',
            'cat.melee': 'Cuerpo a cuerpo', 'cat.handguns': 'Pistolas', 'cat.smg': 'Subfusiles',
            'cat.shotguns': 'Escopetas', 'cat.rifles': 'Rifles', 'cat.lmg': 'Ametralladoras',
            'cat.snipers': 'Francotirador', 'cat.heavy': 'Pesadas', 'cat.thrown': 'Arrojadizas',
            'btn.equip': 'Equipar', 'btn.refill': 'Recargar',
            'skins.empty': 'Elige una familia de armas a la izquierda.',
            'cz.holding': 'En mano', 'cz.tints': 'Colores', 'cz.attachments': 'Accesorios',
            'cz.empty': 'Equipa un arma para personalizarla.',
            'admin.grantTitle': 'Dar acceso', 'admin.target': 'ID o licencia',
            'admin.targetHint': 'ID del jugador conectado o su licencia completa.',
            'admin.scope': 'Armas permitidas', 'admin.scopeAll': 'Todas', 'admin.scopePick': 'Elegir',
            'admin.grantBtn': 'Conceder acceso', 'admin.listTitle': 'Accesos activos',
            'admin.all': 'Todas', 'admin.some': 'Selección', 'admin.empty': 'Aún no hay accesos.',
            'admin.by': 'por', 'admin.pickHint': 'Toca las armas que podrá usar.',
            't.equipped': 'Equipado', 't.refilled': 'Munición recargada',
            't.needWeapon': 'Equipa el arma primero', 't.needTarget': 'Escribe un ID o licencia',
            't.granted': 'Acceso concedido', 't.revoked': 'Acceso retirado', 'locked': 'Bloqueada',
        },
        en: {
            title: 'Armory', 'badge.member': 'Active access',
            'role.admin': 'Administrator', 'role.member': 'Member',
            'tab.weapons': 'Weapons', 'tab.skins': 'Skins', 'tab.customize': 'Customize', 'tab.admin': 'Admin',
            'search.weapons': 'Search weapon...', 'cat.all': 'All',
            'cat.melee': 'Melee', 'cat.handguns': 'Handguns', 'cat.smg': 'SMGs',
            'cat.shotguns': 'Shotguns', 'cat.rifles': 'Rifles', 'cat.lmg': 'Machine guns',
            'cat.snipers': 'Snipers', 'cat.heavy': 'Heavy', 'cat.thrown': 'Thrown',
            'btn.equip': 'Equip', 'btn.refill': 'Refill',
            'skins.empty': 'Pick a weapon family on the left.',
            'cz.holding': 'Holding', 'cz.tints': 'Tints', 'cz.attachments': 'Attachments',
            'cz.empty': 'Equip a weapon to customize it.',
            'admin.grantTitle': 'Grant access', 'admin.target': 'ID or license',
            'admin.targetHint': 'Server id of an online player or a full license.',
            'admin.scope': 'Allowed weapons', 'admin.scopeAll': 'All', 'admin.scopePick': 'Pick',
            'admin.grantBtn': 'Grant access', 'admin.listTitle': 'Active access',
            'admin.all': 'All', 'admin.some': 'Selected', 'admin.empty': 'No access granted yet.',
            'admin.by': 'by', 'admin.pickHint': 'Tap the weapons they can pull.',
            't.equipped': 'Equipped', 't.refilled': 'Ammo topped up',
            't.needWeapon': 'Equip the weapon first', 't.needTarget': 'Enter an id or license',
            't.granted': 'Access granted', 't.revoked': 'Access revoked', 'locked': 'Locked',
        },
    };
    const t = (k) => (I18N[state.lang] && I18N[state.lang][k]) || I18N.en[k] || k;

    function applyStatic() {
        $$('[data-i18n]').forEach(el => { el.textContent = t(el.dataset.i18n); });
        $$('[data-i18n-ph]').forEach(el => { el.placeholder = t(el.dataset.i18nPh); });
        $('.lang__cur').textContent = state.lang.toUpperCase();
        $('.lang__alt').textContent = state.lang === 'es' ? 'EN' : 'ES';
    }

    /* ---------------- icons ---------------- */
    const L = {
        crosshair: '<circle cx="12" cy="12" r="10"/><line x1="22" x2="18" y1="12" y2="12"/><line x1="6" x2="2" y1="12" y2="12"/><line x1="12" x2="12" y1="6" y2="2"/><line x1="12" x2="12" y1="22" y2="18"/>',
        sword: '<polyline points="14.5 17.5 3 6 3 3 6 3 17.5 14.5"/><line x1="13" x2="19" y1="19" y2="13"/><line x1="16" x2="20" y1="16" y2="20"/><line x1="19" x2="21" y1="21" y2="19"/>',
        bomb: '<circle cx="11" cy="13" r="9"/><path d="M14.35 4.65 16.3 2.7a2.41 2.41 0 0 1 3.4 0l1.6 1.6a2.4 2.4 0 0 1 0 3.4l-1.95 1.95"/><path d="m22 2-1.5 1.5"/>',
        palette: '<circle cx="13.5" cy="6.5" r=".5" fill="currentColor" stroke="none"/><circle cx="17.5" cy="10.5" r=".5" fill="currentColor" stroke="none"/><circle cx="8.5" cy="7.5" r=".5" fill="currentColor" stroke="none"/><circle cx="6.5" cy="12.5" r=".5" fill="currentColor" stroke="none"/><path d="M12 2C6.5 2 2 6.5 2 12s4.5 10 10 10c.926 0 1.648-.746 1.648-1.688 0-.437-.18-.835-.437-1.125-.29-.289-.438-.652-.438-1.125a1.64 1.64 0 0 1 1.668-1.668h1.996c3.051 0 5.555-2.503 5.555-5.554C21.965 6.012 17.461 2 12 2Z"/>',
        sparkles: '<path d="M9.937 15.5A2 2 0 0 0 8.5 14.063l-6.135-1.582a.5.5 0 0 1 0-.962L8.5 9.936A2 2 0 0 0 9.937 8.5l1.582-6.135a.5.5 0 0 1 .962 0L14.063 8.5A2 2 0 0 0 15.5 9.937l6.135 1.581a.5.5 0 0 1 0 .964L15.5 14.063a2 2 0 0 0-1.437 1.437l-1.582 6.135a.5.5 0 0 1-.962 0Z"/><path d="M20 3v4"/><path d="M22 5h-4"/><path d="M4 17v2"/><path d="M5 18H3"/>',
        shield: '<path d="M20 13c0 5-3.5 7.5-7.66 8.95a1 1 0 0 1-.67-.01C7.5 20.5 4 18 4 13V6a1 1 0 0 1 1-1c2 0 4.5-1.2 6.24-2.72a1.17 1.17 0 0 1 1.52 0C14.51 3.81 17 5 19 5a1 1 0 0 1 1 1z"/>',
        search: '<circle cx="11" cy="11" r="8"/><path d="m21 21-4.3-4.3"/>',
        list: '<path d="M3 12h.01"/><path d="M3 18h.01"/><path d="M3 6h.01"/><path d="M8 12h13"/><path d="M8 18h13"/><path d="M8 6h13"/>',
        refresh: '<path d="M3 12a9 9 0 0 1 9-9 9.75 9.75 0 0 1 6.74 2.74L21 8"/><path d="M21 3v5h-5"/><path d="M21 12a9 9 0 0 1-9 9 9.75 9.75 0 0 1-6.74-2.74L3 16"/><path d="M8 16H3v5"/>',
        lock: '<rect width="18" height="11" x="3" y="11" rx="2" ry="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/>',
        plus: '<path d="M5 12h14"/><path d="M12 5v14"/>',
        alert: '<circle cx="12" cy="12" r="10"/><line x1="12" x2="12" y1="8" y2="12"/><line x1="12" x2="12.01" y1="16" y2="16"/>',
    };
    const ICON = {
        gun: L.crosshair, rifle: L.crosshair, pistol: L.crosshair,
        melee: L.sword, thrown: L.bomb,
        skin: L.palette, spark: L.sparkles, key: L.shield,
        search: L.search, list: L.list, refill: L.refresh, lock: L.lock, equip: L.plus, alert: L.alert,
    };
    const catIcon = (id) => ({ melee: 'melee', handguns: 'pistol', thrown: 'thrown' })[id] || 'rifle';
    const svg = (name) => `<svg viewBox="0 0 24 24" width="100%" height="100%" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">${ICON[name] || L.sparkles}</svg>`;

    function paintIcons(root = document) {
        $$('[data-ico]', root).forEach(el => { if (!el.dataset.painted) { el.innerHTML = svg(el.dataset.ico); el.dataset.painted = '1'; } });
    }

    /* ---------------- sound (synth, no files) ---------------- */
    let actx = null;
    function audio() {
        if (!actx) { try { actx = new (window.AudioContext || window.webkitAudioContext)(); } catch (e) { return null; } }
        if (actx.state === 'suspended') actx.resume();
        return actx;
    }
    function tone(freq, dur, when, type, vol) {
        const ac = audio(); if (!ac) return;
        const o = ac.createOscillator(), g = ac.createGain();
        o.type = type || 'sine'; o.frequency.value = freq;
        const s = ac.currentTime + (when || 0);
        g.gain.setValueAtTime(0, s);
        g.gain.linearRampToValueAtTime(vol || 0.06, s + 0.008);
        g.gain.exponentialRampToValueAtTime(0.0001, s + dur);
        o.connect(g); g.connect(ac.destination);
        o.start(s); o.stop(s + dur + 0.02);
    }
    let lastHover = 0;
    const SFX = {
        hover() { const n = performance.now(); if (n - lastHover < 45) return; lastHover = n; tone(1180, 0.05, 0, 'sine', 0.018); },
        click() { tone(560, 0.09, 0, 'triangle', 0.05); tone(840, 0.07, 0.01, 'sine', 0.03); },
        tab() { tone(500, 0.08, 0, 'sine', 0.045); tone(720, 0.1, 0.05, 'sine', 0.04); },
        toggle() { tone(660, 0.07, 0, 'triangle', 0.045); },
        success() {[523, 659, 784, 1046].forEach((f, i) => tone(f, 0.16, i * 0.06, 'sine', 0.05)); },
        error() { tone(240, 0.16, 0, 'triangle', 0.06); tone(180, 0.18, 0.07, 'sine', 0.05); },
        open() {[392, 523, 659, 880].forEach((f, i) => tone(f, 0.2, i * 0.05, 'sine', 0.04)); },
    };
    const play = (name) => { if (!state.muted && SFX[name]) SFX[name](); };

    /* ---------------- NUI ---------------- */
    function post(name, data) {
        return fetch(`https://${RES}/${name}`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json; charset=UTF-8' },
            body: JSON.stringify(data || {}),
        }).then(r => r.json().catch(() => ({}))).catch(() => ({}));
    }

    /* ---------------- images ---------------- */
    function weaponImg(name) {
        const im = (state.config && state.config.images) || {};
        let n = name;
        if (im.case === 'lower') n = name.toLowerCase();
        else if (im.case === 'upper') n = name.toUpperCase();
        return `nui://${im.resource}/${im.path}/${n}.${im.ext || 'png'}`;
    }
    function thumb(name, category, swatch) {
        const wrap = document.createElement('div');
        wrap.className = 'card-w__thumb' + (swatch ? ' card-w__thumb--tint' : '');
        const img = document.createElement('img');
        img.src = weaponImg(name); img.alt = '';
        img.onerror = () => {
            const g = document.createElement('div');
            g.className = 'ghost'; g.innerHTML = svg(catIcon(category));
            g.style.color = swatch || 'var(--line)';
            img.replaceWith(g);
        };
        wrap.appendChild(img);
        return wrap;
    }

    /* ---------------- toasts ---------------- */
    function toast(msg, kind) {
        const box = $('#toasts');
        const el = document.createElement('div');
        el.className = 'toast' + (kind ? ' toast--' + kind : '');
        el.innerHTML = `<span class="toast__ico">${svg(kind === 'error' ? 'alert' : 'spark')}</span>${msg}`;
        box.appendChild(el);
        play(kind === 'error' ? 'error' : 'success');
        setTimeout(() => { el.classList.add('out'); setTimeout(() => el.remove(), 300); }, 2200);
    }

    /* ---------------- weapons tab ---------------- */
    function renderCats() {
        const box = $('#catChips'); box.innerHTML = '';
        const cats = [{ id: 'all', icon: 'gun' }].concat(state.config.categories);
        cats.forEach(c => {
            const b = document.createElement('button');
            b.className = 'chip' + (state.cat === c.id ? ' is-active' : '');
            b.innerHTML = `<span class="chip__ico">${svg(c.id === 'all' ? 'gun' : catIcon(c.id))}</span>${t('cat.' + c.id)}`;
            b.onclick = () => { state.cat = c.id; renderCats(); renderWeapons(); play('click'); };
            box.appendChild(b);
        });
    }
    function renderWeapons() {
        const grid = $('#weaponGrid'); grid.innerHTML = '';
        const q = $('#weaponSearch').value.trim().toLowerCase();
        let i = 0;
        state.config.weapons.forEach(w => {
            if (state.cat !== 'all' && w.category !== state.cat) return;
            if (q && !(w.label.toLowerCase().includes(q) || w.name.toLowerCase().includes(q))) return;
            const locked = state.session.whitelistOnly && !state.allowed.has(w.name);
            grid.appendChild(weaponCard(w.name, w.label, w.category, null, locked, i++));
        });
        if (!grid.children.length) grid.innerHTML = `<p class="empty">—</p>`;
    }
    function weaponCard(name, label, category, swatch, locked, i) {
        const card = document.createElement('div');
        card.className = 'card-w' + (locked ? ' is-locked' : '');
        card.style.setProperty('--i', i);
        card.appendChild(thumb(name, category, swatch));
        if (swatch) {
            const sw = document.createElement('span'); sw.className = 'card-w__swatch'; sw.style.background = swatch;
            card.appendChild(sw);
        }
        const nm = document.createElement('div'); nm.className = 'card-w__name'; nm.textContent = label; card.appendChild(nm);
        const id = document.createElement('div'); id.className = 'card-w__id'; id.textContent = name; card.appendChild(id);

        if (locked) {
            const lk = document.createElement('div'); lk.className = 'card-w__lock'; lk.title = t('locked'); lk.innerHTML = svg('lock');
            card.appendChild(lk);
            return card;
        }
        const actions = document.createElement('div'); actions.className = 'card-w__actions';
        const equip = document.createElement('button');
        equip.className = 'btn btn--primary'; equip.innerHTML = `<span class="btn__ico">${svg('equip')}</span>${t('btn.equip')}`;
        equip.onclick = () => { post('giveWeapon', { weapon: name }); toast(`${t('t.equipped')} · ${label}`, 'success'); };
        const refill = document.createElement('button');
        refill.className = 'btn btn--icon';
        refill.title = t('btn.refill');
        refill.setAttribute('aria-label', t('btn.refill'));
        refill.innerHTML = svg('refill');
        refill.onclick = () => post('refill', { weapon: name }).then(r => {
            if (r && r.ok) toast(t('t.refilled'), 'success'); else toast(t('t.needWeapon'), 'error');
        });
        actions.appendChild(equip); actions.appendChild(refill);
        card.appendChild(actions);
        return card;
    }

    /* ---------------- skins tab ---------------- */
    function renderSkinGroups() {
        const side = $('#skinGroups'); side.innerHTML = '';
        (state.config.skins || []).forEach((g, idx) => {
            const b = document.createElement('button');
            b.className = 'skin-group' + (state.skinGroup === idx ? ' is-active' : '');
            b.innerHTML = `<span class="skin-group__ico">${svg(catIcon(g.category))}</span><span>${g.label}<small>${g.variants.length} skins</small></span>`;
            b.onclick = () => { state.skinGroup = idx; renderSkinGroups(); renderSkinVariants(); play('click'); };
            side.appendChild(b);
        });
    }
    function renderSkinVariants() {
        const grid = $('#skinGrid'); grid.innerHTML = '';
        const g = (state.config.skins || [])[state.skinGroup];
        if (!g) { grid.innerHTML = `<p class="empty">${t('skins.empty')}</p>`; return; }
        g.variants.forEach((v, i) => {
            const locked = state.session.whitelistOnly && !state.allowed.has(v.weapon);
            grid.appendChild(weaponCard(v.weapon, `${g.label} · ${v.label}`, g.category, v.color, locked, i));
        });
    }

    /* ---------------- customize tab ---------------- */
    function loadCustomize() {
        post('getCurrent').then(cur => renderCustomize(cur || { weapon: false }));
    }
    function renderCustomize(cur) {
        const box = $('#customize'); box.innerHTML = '';
        if (!cur || !cur.weapon) {
            box.innerHTML = `<div class="cz-empty"><div class="cz-empty__ico">${svg('gun')}</div>${t('cz.empty')}</div>`;
            return;
        }
        const head = document.createElement('div'); head.className = 'cz-current';
        head.innerHTML = `<div class="cz-current__badge">${svg('spark')}</div><div><h3>${cur.label}</h3><p>${t('cz.holding')}</p></div>`;
        box.appendChild(head);

        if (state.config.flags.tints && (state.config.tints || []).length) {
            const block = document.createElement('div'); block.className = 'cz-block';
            block.innerHTML = `<h4>${t('cz.tints')}</h4>`;
            const row = document.createElement('div'); row.className = 'swatches';
            state.config.tints.forEach(tint => {
                const s = document.createElement('div');
                s.className = 'swatch' + (cur.tint === tint.index ? ' is-active' : '');
                s.style.background = tint.color;
                s.innerHTML = `<span>${tint.label}</span>`;
                s.onclick = () => {
                    post('setTint', { index: tint.index }); play('toggle');
                    $$('.swatch', row).forEach(x => x.classList.remove('is-active')); s.classList.add('is-active');
                };
                row.appendChild(s);
            });
            block.appendChild(row); box.appendChild(block);
        }

        if (state.config.flags.components && cur.components && cur.components.length) {
            const block = document.createElement('div'); block.className = 'cz-block';
            block.innerHTML = `<h4>${t('cz.attachments')}</h4>`;
            const grid = document.createElement('div'); grid.className = 'comps';
            cur.components.forEach(c => {
                const el = document.createElement('div');
                el.className = 'comp' + (c.active ? ' is-on' : '');
                el.innerHTML = `<span class="comp__dot"></span>${c.label}`;
                el.onclick = () => {
                    const add = !el.classList.contains('is-on');
                    el.classList.toggle('is-on', add);
                    post('toggleComponent', { component: c.name, add }); play('toggle');
                };
                grid.appendChild(el);
            });
            block.appendChild(grid); box.appendChild(block);
        }
    }

    /* ---------------- admin tab ---------------- */
    function allWeaponOptions() {
        const out = state.config.weapons.map(w => ({ name: w.name, label: w.label }));
        (state.config.skins || []).forEach(g => g.variants.forEach(v => out.push({ name: v.weapon, label: `${g.label} ${v.label}` })));
        return out;
    }
    function renderPicker() {
        const box = $('#weaponPicker'); box.innerHTML = '';
        allWeaponOptions().forEach(o => {
            const b = document.createElement('button');
            b.type = 'button';
            b.className = 'pick' + (state.picked.has(o.name) ? ' is-on' : '');
            b.textContent = o.label;
            b.onclick = () => {
                if (state.picked.has(o.name)) state.picked.delete(o.name); else state.picked.add(o.name);
                b.classList.toggle('is-on'); play('toggle');
            };
            box.appendChild(b);
        });
    }
    function renderAccess(rows) {
        const box = $('#accessList'); box.innerHTML = '';
        if (!rows || !rows.length) { box.innerHTML = `<p class="empty">${t('admin.empty')}</p>`; return; }
        rows.forEach((r, i) => {
            const row = document.createElement('div'); row.className = 'access__row'; row.style.setProperty('--i', i);
            const who = document.createElement('div'); who.className = 'who';
            who.innerHTML = `<b>${r.label || '—'}</b><small>${r.license}${r.granted_by ? ' · ' + t('admin.by') + ' ' + r.granted_by : ''}</small>`;
            const tag = document.createElement('span');
            tag.className = 'tag' + (r.all ? ' tag--all' : '');
            tag.textContent = r.all ? t('admin.all') : t('admin.some');
            const rev = document.createElement('button'); rev.className = 'revoke'; rev.innerHTML = svg('lock');
            rev.title = t('t.revoked');
            rev.onclick = () => { post('revoke', { license: r.license }); toast(t('t.revoked'), 'success'); };
            row.appendChild(who); row.appendChild(tag); row.appendChild(rev);
            box.appendChild(row);
        });
    }

    /* ---------------- tabs ---------------- */
    function switchTab(name) {
        $$('.tab').forEach(x => x.classList.toggle('is-active', x.dataset.tab === name));
        $$('.view').forEach(v => v.classList.toggle('is-active', v.dataset.view === name));
        if (name === 'customize') loadCustomize();
        if (name === 'admin') post('adminList');
    }

    /* ---------------- open / close ---------------- */
    function open(msg) {
        state.config = msg.config;
        state.session = msg.session || state.session;
        state.allowed = new Set(state.session.allowed || []);
        state.lang = (msg.locale === 'en' || msg.locale === 'es') ? msg.locale : 'es';

        $('#adminTab').classList.toggle('is-hidden', !state.session.isAdmin);
        $('#playerRole').textContent = state.session.isAdmin ? t('role.admin') : t('role.member');

        applyStatic();
        renderCats(); renderWeapons();
        renderSkinGroups(); renderSkinVariants();
        renderPicker();
        switchTab('weapons');
        paintIcons();

        document.getElementById('app').classList.add('is-open');
        document.getElementById('app').setAttribute('aria-hidden', 'false');
        play('open');
    }
    function close() {
        const app = document.getElementById('app');
        app.classList.add('is-closing');
        setTimeout(() => {
            app.classList.remove('is-open', 'is-closing');
            app.setAttribute('aria-hidden', 'true');
        }, 260);
        post('close');
    }

    /* ---------------- events ---------------- */
    window.addEventListener('message', (e) => {
        const d = e.data || {};
        if (d.action === 'open') open(d);
        else if (d.action === 'adminList') renderAccess(d.rows);
    });

    document.addEventListener('keydown', (e) => {
        if (e.key === 'Escape' && document.getElementById('app').classList.contains('is-open')) close();
    });

    document.addEventListener('DOMContentLoaded', () => {
        paintIcons();
        buildPetals();
        updateSoundBtn();

        $('#closeBtn').onclick = close;
        $('#langBtn').onclick = () => {
            state.lang = state.lang === 'es' ? 'en' : 'es';
            post('saveLang', { lang: state.lang });
            applyStatic();
            $('#playerRole').textContent = state.session.isAdmin ? t('role.admin') : t('role.member');
            renderCats(); renderWeapons(); renderSkinGroups(); renderSkinVariants(); renderPicker();
            if ($('.tab.is-active').dataset.tab === 'customize') loadCustomize();
            play('click');
        };
        $('#soundBtn').onclick = () => {
            state.muted = !state.muted;
            try { localStorage.setItem('jrmy_armory_muted', state.muted ? '1' : '0'); } catch (err) {}
            updateSoundBtn();
            if (!state.muted) play('toggle');
        };
        try { state.muted = localStorage.getItem('jrmy_armory_muted') === '1'; } catch (err) {}
        updateSoundBtn();

        $$('.tab').forEach(tab => tab.onclick = () => switchTab(tab.dataset.tab));
        $('#weaponSearch').addEventListener('input', renderWeapons);

        // admin scope segment
        $$('#scopeSeg .seg__opt').forEach(opt => opt.onclick = () => {
            state.scope = opt.dataset.scope;
            $$('#scopeSeg .seg__opt').forEach(o => o.classList.toggle('is-active', o === opt));
            $('#weaponPicker').hidden = state.scope !== 'pick';
        });
        $('#grantForm').addEventListener('submit', (e) => {
            e.preventDefault();
            const target = $('#grantTarget').value.trim();
            if (!target) { toast(t('t.needTarget'), 'error'); return; }
            const weapons = state.scope === 'pick' && state.picked.size ? Array.from(state.picked) : 'all';
            post('grant', { target, weapons });
            toast(t('t.granted'), 'success');
            $('#grantTarget').value = '';
        });

        // delegated sound feedback
        document.addEventListener('pointerover', (e) => {
            if (e.target.closest('button, .card-w, .swatch, .comp, .chip, .skin-group, .pick, .tab, .icon-btn, .lang')) play('hover');
        });
        document.addEventListener('click', (e) => {
            const s = e.target.closest('[data-sfx]');
            if (s) { if (s.dataset.sfx !== 'none') play(s.dataset.sfx); return; }
        });
    });

    function updateSoundBtn() {
        const b = $('#soundBtn');
        b.classList.toggle('is-muted', state.muted);
        b.innerHTML = state.muted ? '🔕' : '🔔';
    }

    function buildPetals() {
        const box = $('#petals');
        for (let i = 0; i < 10; i++) {
            const p = document.createElement('span');
            p.className = 'petal';
            p.style.left = (Math.random() * 100) + '%';
            p.style.animationDuration = (9 + Math.random() * 9) + 's';
            p.style.animationDelay = (-Math.random() * 12) + 's';
            const s = 8 + Math.random() * 12;
            p.style.width = p.style.height = s + 'px';
            p.style.opacity = 0.08 + Math.random() * 0.14;
            box.appendChild(p);
        }
    }
})();
