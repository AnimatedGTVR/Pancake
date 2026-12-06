# Pancake Blossom shell prototype

This isolated prototype explores the remake's desktop experience without
installing a compositor or changing the host operating system.

Open `index.html` in a browser to review:

- the persistent glass top bar;
- workspace controls and currently running applications;
- a Dwindle-style two-window layout;
- floating transient windows that do not disturb the tiling tree;
- the combined workspace overview and search surface;
- calendar, weather, notifications, and quick settings;
- the pressure-revealed pinned-app dock; and
- daytime and nighttime Blossom themes based on the supplied wallpapers.
- a Super-driven command palette and discoverable shortcut guide.
- an interactive Pancake Settings app for theme, accent, glass, gaps,
  window layout, workspace flow, and dock behavior.
- persistent per-workspace window state and a recursive Dwindle layout.
- directional keyboard focus, keyboard tile swapping, and drag-to-swap title bars.
- unified overview search across apps, open windows, workspaces, and actions.
- draggable Dwindle split dividers with ratios remembered per workspace.

Useful interactions:

- Click the Pancake mark to open the workspace overview.
- Click the center clock or right-side status cluster to open their panels.
- Move the pointer to the bottom edge and pause to reveal the dock.
- Click **Try a floating sign-in** inside Web to inspect transient behavior.
- Use **Appearance** in Quick Settings to switch between day and night.
- Open Settings from the dock or search for `customize` in the command palette.
  The accent, glass blur, and Dwindle gap controls update the shell live.
- Press Escape to close any open shell layer.
- Press `Super+Space` (or `Ctrl+Space` in browsers that reserve Super) to open
  the command palette.
- Tap `Super` to toggle the overview, or hold it to show the shortcut guide.
- After tapping `Super`, type immediately to find a running window, launch an
  app, switch workspace, change the theme, or run another Pancake action.
- Try `Super+Tab`, `Super+1` through `Super+4`, `Super+D`, `Super+N`, and
  `Super+S` to exercise the minimal keyboard-first shell.
- Use `Super+Shift+1` through `Super+Shift+4` to move the focused window to
  another workspace and follow it there.
- Use `Super+Arrow` to focus a neighboring tile and `Super+Shift+Arrow` to
  exchange the focused tile with its neighbor. Title bars can also be dragged
  directly onto another tiled window to swap their positions.
- Hover between tiled windows to reveal a split handle, then drag it to resize
  both branches. Search for `layout reset` to restore balanced splits.

This is a visual and interaction prototype. It does not install, start, or
replace a compositor, display manager, service, or system component.

To regenerate the review images with a local Electron runtime:

```sh
electron prototype/capture-screenshots.js
```

The renderer stays offscreen and writes five 1440×900 images to
`prototype/screenshots/`.
