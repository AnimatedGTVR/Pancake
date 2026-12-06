const body = document.body;
const workspace = document.querySelector('#workspace');
const overview = document.querySelector('#overview');
const dock = document.querySelector('#dock');
const edgeSensor = document.querySelector('#edgeSensor');
const runningApps = document.querySelector('#runningApps');
const calendarPanel = document.querySelector('#calendarPanel');
const quickPanel = document.querySelector('#quickPanel');
const dialog = document.querySelector('#dialogBackdrop');
const commandLayer = document.querySelector('#commandLayer');
const commandInput = document.querySelector('#commandInput');
const commandResults = document.querySelector('#commandResults');
const shortcutLayer = document.querySelector('#shortcutLayer');
const overviewSearch = document.querySelector('#overviewSearch');
const overviewResults = document.querySelector('#overviewResults');
let selectedCommand = 0;
let superPressedAt = 0;
let superWasChord = false;
let themeMode = 'auto';
let activeWorkspace = 0;
let draggedWindow = null;
const workspaceRatios = [[], [], [], []];

const appMeta = {
  files: { label: 'Files', glyph: 'F' },
  browser: { label: 'Web', glyph: 'W' },
  terminal: { label: 'Terminal', glyph: '>_' },
  music: { label: 'Music', glyph: '♫' },
  settings: { label: 'Settings', glyph: '⚙' }
};

function updateClock() {
  document.querySelector('#clock').textContent = new Intl.DateTimeFormat([], {
    hour: 'numeric', minute: '2-digit'
  }).format(new Date());
}

function renderRunningApps() {
  const windows = [...workspace.querySelectorAll('.window')];
  runningApps.replaceChildren(...windows.map(win => {
    const name = win.dataset.app;
    const meta = appMeta[name];
    const button = document.createElement('button');
    const remote = Number(win.dataset.workspace) !== activeWorkspace;
    button.className = `running-app${win.classList.contains('focused') ? ' active' : ''}${remote ? ' remote' : ''}`;
    button.dataset.workspaceLabel = Number(win.dataset.workspace) + 1;
    button.title = meta.label;
    button.innerHTML = `<span class="app-glyph ${name}">${meta.glyph}</span>`;
    button.addEventListener('click', () => focusWindow(win));
    return button;
  }));
}

function focusWindow(win) {
  const targetWorkspace = Number(win.dataset.workspace);
  if (targetWorkspace !== activeWorkspace) setWorkspace(targetWorkspace);
  workspace.querySelectorAll('.window').forEach(item => item.classList.toggle('focused', item === win));
  win.focus();
  renderRunningApps();
}

function openOverview(open = true) {
  overview.classList.toggle('open', open);
  overview.setAttribute('aria-hidden', String(!open));
  calendarPanel.classList.remove('open');
  quickPanel.classList.remove('open');
  if (open) {
    overviewSearch.value = '';
    renderOverviewSearch();
    setTimeout(() => overviewSearch.focus(), 100);
  }
}

function overviewSearchItems() {
  const appItems = Object.entries(appMeta).map(([id, meta]) => ({
    type: 'Application', icon: `<span class="app-glyph ${id}">${meta.glyph}</span>`, name: meta.label, detail: `Launch ${meta.label}`, run: () => launchDemo(id)
  }));
  const windowItems = [...workspace.querySelectorAll('.window')].map(win => ({
    type: 'Open windows', icon: `<span class="app-glyph ${win.dataset.app}">${appMeta[win.dataset.app].glyph}</span>`, name: appMeta[win.dataset.app].label, detail: `Open on workspace ${Number(win.dataset.workspace) + 1}`, run: () => focusWindow(win)
  }));
  const workspaceItems = [0, 1, 2, 3].map(index => ({
    type: 'Workspaces', icon: `<span>${index + 1}</span>`, name: `Workspace ${index + 1}`, detail: `${workspace.querySelectorAll(`.window[data-workspace="${index}"]`).length} open windows`, run: () => setWorkspace(index)
  }));
  const actionItems = commands.slice(3).map(command => ({ type: 'Actions', icon: `<span>${command.icon}</span>`, name: command.name, detail: command.hint, keys: command.keys, run: command.run }));
  return [...windowItems, ...appItems, ...workspaceItems, ...actionItems];
}

function renderOverviewSearch() {
  const query = overviewSearch.value.trim().toLowerCase();
  overview.classList.toggle('searching', Boolean(query));
  overviewResults.replaceChildren();
  if (!query) return;
  const matches = overviewSearchItems().filter(item => `${item.type} ${item.name} ${item.detail}`.toLowerCase().includes(query)).slice(0, 8);
  if (!matches.length) {
    overviewResults.innerHTML = '<div class="overview-empty">No matches yet. Try an app, workspace, “theme,” or “dock.”</div>';
    return;
  }
  let lastType = '';
  matches.forEach((item, index) => {
    if (item.type !== lastType) {
      const label = document.createElement('div'); label.className = 'search-section-label'; label.textContent = item.type; overviewResults.append(label); lastType = item.type;
    }
    const button = document.createElement('button');
    button.className = `overview-result${index === 0 ? ' selected' : ''}`;
    button.innerHTML = `${item.icon}<div><strong>${item.name}</strong><small>${item.detail}</small></div>${item.keys ? `<kbd>${item.keys}</kbd>` : ''}`;
    button.addEventListener('click', () => { openOverview(false); item.run(); });
    overviewResults.append(button);
  });
}

function togglePanel(panel) {
  const open = !panel.classList.contains('open');
  [calendarPanel, quickPanel].forEach(item => item.classList.remove('open'));
  panel.classList.toggle('open', open);
  panel.setAttribute('aria-hidden', String(!open));
}

function setWorkspace(index) {
  activeWorkspace = index;
  document.querySelectorAll('[data-workspace]').forEach(item => {
    item.classList.toggle('active', Number(item.dataset.workspace) === index);
  });
  openOverview(false);
  workspace.querySelectorAll('.window').forEach(win => { win.hidden = Number(win.dataset.workspace) !== index; });
  const visible = visibleWindows();
  workspace.querySelectorAll('.window').forEach(win => win.classList.remove('focused'));
  if (visible.length) visible[0].classList.add('focused');
  applyDwindleLayout();
  renderRunningApps();
  updateWorkspacePreviews();
  if (index !== 0) {
    workspace.style.opacity = '0';
    workspace.style.transform = `translateY(${(index % 2 ? -1 : 1) * 28}px) scale(.98)`;
    setTimeout(() => {
      workspace.style.opacity = '1';
      workspace.style.transform = '';
    }, 250);
  }
}

function visibleWindows() {
  return [...workspace.querySelectorAll(`.window[data-workspace="${activeWorkspace}"]`)].filter(win => !win.hidden);
}

function splitNewestLeaf(node, nextWindow, ratioIndex) {
  if (node.window) return { first: node, second: { window: nextWindow }, ratio: workspaceRatios[activeWorkspace][ratioIndex] ?? .52, ratioIndex };
  return { ...node, second: splitNewestLeaf(node.second, nextWindow, ratioIndex) };
}

function buildDwindleTree(windows) {
  if (!windows.length) return null;
  let tree = { window: windows[0] };
  for (let index = 1; index < windows.length; index++) tree = splitNewestLeaf(tree, windows[index], index - 1);
  return tree;
}

function createSplitHandle(node, rect, gap, vertical, splitPoint) {
  const handle = document.createElement('div');
  handle.className = `split-handle ${vertical ? 'vertical' : 'horizontal'}`;
  const hitSize = Math.max(10, gap + 4);
  Object.assign(handle.style, vertical
    ? { left: `${splitPoint - hitSize / 2}px`, top: `${rect.y}px`, width: `${hitSize}px`, height: `${rect.h}px` }
    : { left: `${rect.x}px`, top: `${splitPoint - hitSize / 2}px`, width: `${rect.w}px`, height: `${hitSize}px` });
  handle.addEventListener('pointerdown', event => {
    event.preventDefault();
    handle.classList.add('resizing');
    const workspaceRect = workspace.getBoundingClientRect();
    const move = moveEvent => {
      const pointer = vertical ? moveEvent.clientX - workspaceRect.left - rect.x : moveEvent.clientY - workspaceRect.top - rect.y;
      const available = (vertical ? rect.w : rect.h) - gap;
      workspaceRatios[activeWorkspace][node.ratioIndex] = Math.max(.2, Math.min(.8, pointer / available));
      applyDwindleLayout();
    };
    const stop = () => {
      document.removeEventListener('pointermove', move);
      document.removeEventListener('pointerup', stop);
    };
    document.addEventListener('pointermove', move);
    document.addEventListener('pointerup', stop, { once: true });
  });
  workspace.append(handle);
}

function placeDwindle(node, rect, gap) {
  if (!node) return;
  if (node.window) {
    if (node.window.classList.contains('floating')) return;
    Object.assign(node.window.style, { left: `${rect.x}px`, top: `${rect.y}px`, width: `${rect.w}px`, height: `${rect.h}px` });
    return;
  }
  if (rect.w >= rect.h) {
    const firstW = Math.round((rect.w - gap) * node.ratio);
    createSplitHandle(node, rect, gap, true, rect.x + firstW + gap / 2);
    placeDwindle(node.first, { x: rect.x, y: rect.y, w: firstW, h: rect.h }, gap);
    placeDwindle(node.second, { x: rect.x + firstW + gap, y: rect.y, w: rect.w - firstW - gap, h: rect.h }, gap);
  } else {
    const firstH = Math.round((rect.h - gap) * node.ratio);
    createSplitHandle(node, rect, gap, false, rect.y + firstH + gap / 2);
    placeDwindle(node.first, { x: rect.x, y: rect.y, w: rect.w, h: firstH }, gap);
    placeDwindle(node.second, { x: rect.x, y: rect.y + firstH + gap, w: rect.w, h: rect.h - firstH - gap }, gap);
  }
}

function applyDwindleLayout() {
  workspace.querySelectorAll('.split-handle').forEach(handle => handle.remove());
  const tiled = visibleWindows().filter(win => !win.classList.contains('floating'));
  const gap = Number.parseFloat(getComputedStyle(document.documentElement).getPropertyValue('--tile-gap')) || 0;
  placeDwindle(buildDwindleTree(tiled), { x: 0, y: 0, w: workspace.clientWidth, h: workspace.clientHeight }, gap);
}

function resetDwindleRatios() {
  workspaceRatios[activeWorkspace] = [];
  applyDwindleLayout();
}

function moveFocusedToWorkspace(index) {
  const win = workspace.querySelector('.window.focused');
  if (!win) return;
  win.dataset.workspace = index;
  setWorkspace(index);
  focusWindow(win);
}

function updateWorkspacePreviews() {
  document.querySelectorAll('.workspace-preview').forEach(preview => {
    const index = Number(preview.dataset.workspace);
    const count = workspace.querySelectorAll(`.window[data-workspace="${index}"]`).length;
    const label = preview.querySelector('label');
    if (label) label.textContent = index === activeWorkspace ? `${count || 'Empty'} · Current` : count ? `${count} window${count === 1 ? '' : 's'}` : 'Empty';
  });
}

function windowCenter(win) {
  const rect = win.getBoundingClientRect();
  return { x: rect.left + rect.width / 2, y: rect.top + rect.height / 2 };
}

function directionalNeighbor(origin, direction) {
  const from = windowCenter(origin);
  const candidates = visibleWindows().filter(win => win !== origin && !win.classList.contains('floating'));
  return candidates.map(win => {
    const to = windowCenter(win);
    const dx = to.x - from.x;
    const dy = to.y - from.y;
    const valid = direction === 'left' ? dx < -4 : direction === 'right' ? dx > 4 : direction === 'up' ? dy < -4 : dy > 4;
    const primary = direction === 'left' || direction === 'right' ? Math.abs(dx) : Math.abs(dy);
    const secondary = direction === 'left' || direction === 'right' ? Math.abs(dy) : Math.abs(dx);
    return { win, valid, score: primary + secondary * 1.7 };
  }).filter(item => item.valid).sort((a, b) => a.score - b.score)[0]?.win;
}

function focusDirection(direction) {
  const current = workspace.querySelector('.window.focused');
  const next = current && directionalNeighbor(current, direction);
  if (next) focusWindow(next);
}

function swapWindows(first, second) {
  if (!first || !second || first === second) return;
  const marker = document.createComment('pancake-swap');
  first.replaceWith(marker);
  second.replaceWith(first);
  marker.replaceWith(second);
  applyDwindleLayout();
  focusWindow(first);
}

function moveWindowDirection(direction) {
  const current = workspace.querySelector('.window.focused');
  const target = current && directionalNeighbor(current, direction);
  if (target) swapWindows(current, target);
}

function bindWindowInteractions(win) {
  const titlebar = win.querySelector('.titlebar');
  if (!titlebar || titlebar.dataset.bound) return;
  titlebar.dataset.bound = 'true';
  titlebar.draggable = true;
  titlebar.addEventListener('dragstart', event => {
    draggedWindow = win;
    event.dataTransfer.effectAllowed = 'move';
    event.dataTransfer.setData('text/plain', win.dataset.app || 'window');
    requestAnimationFrame(() => win.classList.add('dragging'));
  });
  titlebar.addEventListener('dragend', () => {
    draggedWindow = null;
    workspace.querySelectorAll('.window').forEach(item => item.classList.remove('dragging', 'drop-target'));
  });
  win.addEventListener('dragover', event => {
    if (!draggedWindow || draggedWindow === win || win.hidden) return;
    event.preventDefault();
    event.dataTransfer.dropEffect = 'move';
    workspace.querySelectorAll('.window').forEach(item => item.classList.toggle('drop-target', item === win));
  });
  win.addEventListener('dragleave', event => {
    if (!win.contains(event.relatedTarget)) win.classList.remove('drop-target');
  });
  win.addEventListener('drop', event => {
    event.preventDefault();
    win.classList.remove('drop-target');
    if (draggedWindow) swapWindows(draggedWindow, win);
  });
}

function openDialog(open = true) {
  dialog.classList.toggle('open', open);
  dialog.setAttribute('aria-hidden', String(!open));
}

function cycleTheme() {
  applyThemeMode(body.dataset.theme === 'day' ? 'night' : 'day');
}

function applyThemeMode(mode) {
  themeMode = mode;
  const hour = new Date().getHours();
  const resolved = mode === 'auto' ? (hour >= 7 && hour < 18 ? 'day' : 'night') : mode;
  body.dataset.theme = resolved;
  document.querySelector('#themeButton').textContent = mode === 'auto' ? 'Automatic' : resolved === 'day' ? 'Light' : 'Dark';
}

const commands = [
  { icon: '⌘', name: 'Open overview', hint: 'Windows, workspaces, apps, and search', keys: 'Super', run: () => openOverview(true) },
  { icon: '◫', name: 'Show workspace 1', hint: 'Switch to the first workspace', keys: 'Super 1', run: () => setWorkspace(0) },
  { icon: '◫', name: 'Show workspace 2', hint: 'Switch to the creative workspace', keys: 'Super 2', run: () => setWorkspace(1) },
  { icon: '▣', name: 'Focus next window', hint: 'Cycle through currently running apps', keys: 'Super Tab', run: () => cycleWindow(1) },
  { icon: '◐', name: 'Toggle day or night', hint: 'Preview the adaptive Blossom theme', keys: 'theme', run: cycleTheme },
  { icon: '▰', name: 'Reveal dock', hint: 'Show pinned applications', keys: 'Super D', run: () => revealDock() },
  { icon: '›_', name: 'Launch Terminal', hint: 'Open a new tiled terminal', keys: 'Super Enter', run: () => launchDemo('terminal') },
  { icon: '◉', name: 'Open notifications', hint: 'Calendar, weather, and notification history', keys: 'Super N', run: () => togglePanel(calendarPanel) },
  { icon: '⚙', name: 'Open quick settings', hint: 'Network, sound, display, and appearance', keys: 'Super S', run: () => togglePanel(quickPanel) },
  { icon: '✦', name: 'Customize Pancake', hint: 'Theme, glass, Dwindle, workspaces, and dock', keys: 'settings', run: () => launchDemo('settings') },
  { icon: '↔', name: 'Reset Dwindle splits', hint: 'Return this workspace to balanced split ratios', keys: 'layout reset', run: resetDwindleRatios },
  { icon: '?', name: 'Show all shortcuts', hint: 'Learn the Pancake command language', keys: 'Super /', run: () => openShortcuts(true) }
];

function closeShellLayers() {
  openOverview(false);
  openDialog(false);
  openCommands(false);
  openShortcuts(false);
  calendarPanel.classList.remove('open');
  quickPanel.classList.remove('open');
}

function openCommands(open = true) {
  commandLayer.classList.toggle('open', open);
  commandLayer.setAttribute('aria-hidden', String(!open));
  if (open) {
    openOverview(false);
    openShortcuts(false);
    calendarPanel.classList.remove('open');
    quickPanel.classList.remove('open');
    commandInput.value = '';
    selectedCommand = 0;
    renderCommands();
    setTimeout(() => commandInput.focus(), 60);
  }
}

function openShortcuts(open = true) {
  shortcutLayer.classList.toggle('open', open);
  shortcutLayer.setAttribute('aria-hidden', String(!open));
  if (open) openCommands(false);
}

function filteredCommands() {
  const query = commandInput.value.trim().toLowerCase();
  return commands.filter(command => `${command.name} ${command.hint} ${command.keys}`.toLowerCase().includes(query));
}

function renderCommands() {
  const results = filteredCommands();
  selectedCommand = Math.max(0, Math.min(selectedCommand, results.length - 1));
  commandResults.replaceChildren(...results.map((command, index) => {
    const button = document.createElement('button');
    button.className = `command-result${index === selectedCommand ? ' selected' : ''}`;
    button.innerHTML = `<b>${command.icon}</b><span>${command.name}<small>${command.hint}</small></span><kbd>${command.keys}</kbd>`;
    button.addEventListener('mouseenter', () => { selectedCommand = index; renderCommands(); });
    button.addEventListener('click', () => runCommand(command));
    return button;
  }));
  if (!results.length) commandResults.innerHTML = '<button class="command-result"><b>?</b><span>No matching command<small>Try “theme”, “workspace”, or “dock”.</small></span></button>';
}

function runCommand(command) {
  openCommands(false);
  command.run();
}

function cycleWindow(direction) {
  const windows = [...workspace.querySelectorAll('.window')];
  if (!windows.length) return;
  const current = windows.findIndex(win => win.classList.contains('focused'));
  focusWindow(windows[(current + direction + windows.length) % windows.length]);
}

function closeFocusedWindow() {
  const win = workspace.querySelector('.window.focused');
  if (!win) return;
  win.animate([{ opacity: 1, transform: win.classList.contains('floating') ? 'translate(-50%, -50%) scale(1)' : 'scale(1)' }, { opacity: 0, transform: win.classList.contains('floating') ? 'translate(-50%, -50%) scale(.92)' : 'scale(.92)' }], { duration: 180, easing: 'ease-out' })
    .finished.then(() => { win.remove(); const next = visibleWindows()[0]; if (next) focusWindow(next); else renderRunningApps(); applyDwindleLayout(); updateWorkspacePreviews(); });
}

function toggleFocusedFloating() {
  const win = workspace.querySelector('.window.focused');
  if (win) { win.classList.toggle('floating'); applyDwindleLayout(); }
}

function revealDock() {
  dock.classList.add('visible');
  clearTimeout(dockTimer);
  dockTimer = setTimeout(() => dock.classList.remove('visible'), 1800);
}

function launchDemo(name) {
  if (workspace.querySelector(`[data-app="${name}"]`)) return focusWindow(workspace.querySelector(`[data-app="${name}"]`));
  const win = document.createElement('article');
  win.className = 'window';
  win.dataset.app = name;
  win.dataset.workspace = activeWorkspace;
  win.tabIndex = 0;
  const content = name === 'settings' ? settingsMarkup() : `<div class="welcome"><span class="eyebrow">PANCAKE</span><h1>${appMeta[name].label}</h1><p>Opened through Pancake’s Super command layer.</p></div>`;
  win.innerHTML = `<div class="titlebar"><div class="window-title"><span class="app-glyph ${name}">${appMeta[name].glyph}</span><span>${appMeta[name].label}</span></div><div class="window-actions"><button>—</button><button>□</button><button class="close-window">×</button></div></div>${content}`;
  win.addEventListener('pointerdown', () => focusWindow(win));
  workspace.append(win);
  bindWindowInteractions(win);
  if (name === 'settings') bindSettings(win);
  applyDwindleLayout();
  updateWorkspacePreviews();
  focusWindow(win);
}

function settingsMarkup() {
  return `<div class="settings-app">
    <nav class="settings-nav"><button class="active">✦ Appearance</button><button>▦ Windows</button><button>◫ Workspaces</button><button>▰ Dock & Panel</button><button>⌨ Commands</button><button>☻ Accessibility</button></nav>
    <section class="settings-content"><span class="eyebrow">BLOSSOM</span><h2>Make Pancake yours.</h2><p>Dynamic by default, adjustable everywhere it matters.</p>
      <div class="settings-group"><h3>Appearance</h3>
        <div class="segmented" data-setting="theme"><button class="active" data-value="auto">Automatic</button><button data-value="day">Light</button><button data-value="night">Dark</button></div>
        <div class="setting-row"><span>Accent color<small>Automatic follows the wallpaper</small></span><div class="accent-options"><button class="accent-swatch active" data-accent="auto" style="--swatch:linear-gradient(135deg,#5c8ed8,#e487ad)"></button><button class="accent-swatch" data-accent="#8b7cf6" style="--swatch:#8b7cf6"></button><button class="accent-swatch" data-accent="#e487ad" style="--swatch:#e487ad"></button><button class="accent-swatch" data-accent="#57ad87" style="--swatch:#57ad87"></button><button class="accent-swatch" data-accent="#e49a4f" style="--swatch:#e49a4f"></button></div></div>
        <label class="setting-row"><span>Glass strength<small>Blur behind shell surfaces</small></span><input id="glassRange" type="range" min="4" max="40" value="24"></label>
      </div>
      <div class="settings-group"><h3>Window management</h3>
        <div class="segmented" data-setting="layout"><button class="active">Smart Dwindle</button><button>Floating</button><button>Manual</button></div>
        <label class="setting-row"><span>Window gaps<small>Space between Dwindle branches</small></span><input id="gapRange" type="range" min="0" max="28" value="12"></label>
        <div class="setting-row"><span>Float temporary windows<small>Dialogs and sign-ins stay outside the tree</small></span><button class="switch on" aria-label="Float temporary windows"></button></div>
      </div>
      <div class="settings-group"><h3>Workspace flow</h3><div class="segmented" data-setting="workspaces"><button class="active">Grid</button><button>Horizontal</button><button>Classic</button></div></div>
      <div class="settings-group"><h3>Dock</h3><div class="segmented" data-setting="dock"><button class="active">Intelligent</button><button>Always shown</button><button>Hidden</button></div></div>
    </section></div>`;
}

function bindSettings(win) {
  win.querySelectorAll('.segmented').forEach(group => group.addEventListener('click', event => {
    const button = event.target.closest('button'); if (!button) return;
    group.querySelectorAll('button').forEach(item => item.classList.toggle('active', item === button));
    if (group.dataset.setting === 'theme' && button.dataset.value) applyThemeMode(button.dataset.value);
    if (group.dataset.setting === 'layout') {
      const floating = button.textContent.trim() === 'Floating';
      workspace.querySelectorAll('.window').forEach(item => item.classList.toggle('floating', floating && item.classList.contains('focused')));
    }
    if (group.dataset.setting === 'workspaces') {
      const value = button.textContent.trim().toLowerCase();
      overview.dataset.flow = value;
      document.querySelector('.overview-hint').textContent = value === 'grid' ? 'Workspaces form a grid by default · Switch to a horizontal row in Settings' : `${button.textContent.trim()} workspace flow is active`;
    }
    if (group.dataset.setting === 'dock') {
      dock.classList.remove('persistent', 'forced-hidden');
      if (button.textContent.includes('Always')) dock.classList.add('persistent');
      if (button.textContent.trim() === 'Hidden') dock.classList.add('forced-hidden');
    }
  }));
  win.querySelectorAll('.switch').forEach(button => button.addEventListener('click', () => button.classList.toggle('on')));
  win.querySelector('#glassRange').addEventListener('input', event => document.documentElement.style.setProperty('--blur', `${event.target.value}px`));
  win.querySelector('#gapRange').addEventListener('input', event => { document.documentElement.style.setProperty('--tile-gap', `${event.target.value}px`); applyDwindleLayout(); });
  win.querySelectorAll('.accent-swatch').forEach(button => button.addEventListener('click', () => {
    win.querySelectorAll('.accent-swatch').forEach(item => item.classList.toggle('active', item === button));
    const color = button.dataset.accent;
    document.documentElement.style.setProperty('--accent', color === 'auto' ? (body.dataset.theme === 'night' ? '#f0a94e' : '#5c8ed8') : color);
  }));
}

document.querySelector('#overviewButton').addEventListener('click', () => openOverview(true));
document.querySelector('#closeOverview').addEventListener('click', () => openOverview(false));
overviewSearch.addEventListener('input', renderOverviewSearch);
overviewSearch.addEventListener('keydown', event => {
  if (event.key === 'Enter') {
    const first = overviewResults.querySelector('.overview-result');
    if (first) { event.preventDefault(); first.click(); }
  }
});
document.querySelectorAll('[data-overview-launch]').forEach(button => button.addEventListener('click', () => { openOverview(false); launchDemo(button.dataset.overviewLaunch); }));
document.querySelector('#calendarButton').addEventListener('click', () => togglePanel(calendarPanel));
document.querySelector('#quickSettingsButton').addEventListener('click', () => togglePanel(quickPanel));
document.querySelector('#themeButton').addEventListener('click', cycleTheme);
document.querySelector('#commandHint').addEventListener('click', () => openCommands(true));
document.querySelector('#shortcutsButton').addEventListener('click', () => openShortcuts(true));
document.querySelector('#closeShortcuts').addEventListener('click', () => openShortcuts(false));
commandLayer.addEventListener('click', event => { if (event.target === commandLayer) openCommands(false); });
shortcutLayer.addEventListener('click', event => { if (event.target === shortcutLayer) openShortcuts(false); });
commandInput.addEventListener('input', () => { selectedCommand = 0; renderCommands(); });
commandInput.addEventListener('keydown', event => {
  const results = filteredCommands();
  if (event.key === 'ArrowDown') { event.preventDefault(); selectedCommand = Math.min(selectedCommand + 1, results.length - 1); renderCommands(); }
  if (event.key === 'ArrowUp') { event.preventDefault(); selectedCommand = Math.max(selectedCommand - 1, 0); renderCommands(); }
  if (event.key === 'Enter' && results[selectedCommand]) { event.preventDefault(); runCommand(results[selectedCommand]); }
});
document.querySelector('#signInButton').addEventListener('click', () => openDialog(true));
document.querySelector('#closeDialog').addEventListener('click', () => openDialog(false));
dialog.addEventListener('click', event => { if (event.target === dialog) openDialog(false); });

document.querySelectorAll('[data-workspace]').forEach(button => {
  button.addEventListener('click', () => setWorkspace(Number(button.dataset.workspace)));
});

document.querySelectorAll('.dock-app').forEach(button => {
  button.addEventListener('click', () => launchDemo(button.dataset.launch));
});

workspace.querySelectorAll('.window').forEach(win => {
  win.addEventListener('pointerdown', () => focusWindow(win));
});

workspace.addEventListener('click', event => {
  if (!event.target.classList.contains('close-window')) return;
  const win = event.target.closest('.window');
  win.animate([{ opacity: 1, transform: 'scale(1)' }, { opacity: 0, transform: 'scale(.92)' }], { duration: 180, easing: 'ease-out' })
    .finished.then(() => { win.remove(); renderRunningApps(); applyDwindleLayout(); updateWorkspacePreviews(); });
});

let dockTimer;
edgeSensor.addEventListener('pointerenter', () => {
  clearTimeout(dockTimer);
  dockTimer = setTimeout(() => dock.classList.add('visible'), 180);
});
edgeSensor.addEventListener('pointerleave', () => clearTimeout(dockTimer));
dock.addEventListener('pointerleave', () => { dockTimer = setTimeout(() => dock.classList.remove('visible'), 500); });
dock.addEventListener('pointerenter', () => clearTimeout(dockTimer));

document.addEventListener('keydown', event => {
  const superKey = event.metaKey || event.key === 'Meta';
  if (event.key === 'Meta') { superPressedAt = Date.now(); superWasChord = false; }
  if (event.metaKey && event.key !== 'Meta') superWasChord = true;
  if (event.key === 'Escape') closeShellLayers();
  if ((event.metaKey || event.ctrlKey) && event.key === ' ') { event.preventDefault(); openCommands(true); }
  if (event.metaKey && event.shiftKey && /^[1-4]$/.test(event.key)) { event.preventDefault(); moveFocusedToWorkspace(Number(event.key) - 1); }
  else if (event.metaKey && /^[1-4]$/.test(event.key)) { event.preventDefault(); setWorkspace(Number(event.key) - 1); }
  if (event.metaKey && event.key === 'Tab') { event.preventDefault(); cycleWindow(event.shiftKey ? -1 : 1); }
  if (event.metaKey && event.shiftKey && ['ArrowLeft', 'ArrowRight', 'ArrowUp', 'ArrowDown'].includes(event.key)) { event.preventDefault(); moveWindowDirection(event.key.replace('Arrow', '').toLowerCase()); }
  else if (event.metaKey && ['ArrowLeft', 'ArrowRight', 'ArrowUp', 'ArrowDown'].includes(event.key)) { event.preventDefault(); focusDirection(event.key.replace('Arrow', '').toLowerCase()); }
  if (event.metaKey && event.key.toLowerCase() === 'd') { event.preventDefault(); revealDock(); }
  if (event.metaKey && event.key.toLowerCase() === 'q') { event.preventDefault(); closeFocusedWindow(); }
  if (event.metaKey && event.key.toLowerCase() === 'f') { event.preventDefault(); toggleFocusedFloating(); }
  if (event.metaKey && event.key.toLowerCase() === 'n') { event.preventDefault(); togglePanel(calendarPanel); }
  if (event.metaKey && event.key.toLowerCase() === 's') { event.preventDefault(); togglePanel(quickPanel); }
  if (event.metaKey && event.key === '/') { event.preventDefault(); openShortcuts(true); }
  if (event.metaKey && event.key === 'Enter') { event.preventDefault(); launchDemo('terminal'); }
  if (superKey && Date.now() - superPressedAt > 650 && event.key === 'Meta') openShortcuts(true);
});
document.addEventListener('keyup', event => {
  if (event.key === 'Meta' && !superWasChord) {
    if (Date.now() - superPressedAt > 550) openShortcuts(true);
    else openOverview(!overview.classList.contains('open'));
  }
});

document.addEventListener('click', event => {
  if (!event.target.closest('.panel, #calendarButton, #quickSettingsButton')) {
    calendarPanel.classList.remove('open');
    quickPanel.classList.remove('open');
  }
});

updateClock();
applyThemeMode('auto');
setInterval(updateClock, 15_000);
workspace.querySelectorAll('.window').forEach(win => { win.dataset.workspace = '0'; win.hidden = false; bindWindowInteractions(win); });
window.addEventListener('resize', applyDwindleLayout);
applyDwindleLayout();
updateWorkspacePreviews();
renderRunningApps();
