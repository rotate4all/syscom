# Changelog

All notable changes are listed here. Versions follow [semantic versioning](https://semver.org/): a new feature
request bumps the minor version (0.x.0), a fix the patch version (0.x.y).

Versions up to 0.16.2 were not tagged one by one: they all shipped in the first release (pull requests #1 and #2,
31 October 2026). Their entries below group those changes by request, in the order they were asked for, so the
version number counts the 16 feature requests and 2 fixes since the first run. 0.17.0 is the first version published
as a GitHub release, and installed PCs update to it from there.

## [0.19.3] - 2026-12-15

### Changed
- **Updated Windows service hosting from 10.0.15 to 10.0.16.** It's the library that runs SYSCOM as a Windows
  service (Microsoft.Extensions.Hosting.WindowsServices), and it comes out with every .NET 10.0 update. The setup
  and full package carry that update's .NET runtime (10.0.16). On an installed PC the runtime is a separate
  component: **Update all** in the tray app installs it (or set **Install updates automatically** to
  **Every component**).
- The weekly dependency check found the newer release and opened this update.

## [0.19.2] - 2026-12-15

### Fixed
- **Brought .NET up to the December 2026 security update (10.0.16).** Windows service hosting
  (Microsoft.Extensions.Hosting.WindowsServices), which runs SYSCOM as a Windows service, goes from 10.0.15 to 10.0.16,
  and the setup and full package now carry the .NET 10.0.16 runtime. Microsoft's December update fixes security
  issues in .NET and ASP.NET Core, which serves the dashboard (denial of service, information disclosure, elevation
  of privilege). The weekly dependency check had flagged the old version.
- The update of SYSCOM itself brings the new service hosting library. The bundled .NET runtime is a separate
  component: on an installed PC, **Update all** in the tray app installs it (or set **Install updates automatically**
  to **Every component**).

## [0.19.1] - 2026-11-23

### Fixed
- **A PC that was switched off froze on the dashboard instead of saying it can't be reached.** A PC that shuts down
  (Windows' fast startup turns it off without closing its connections), crashes or drops off the network doesn't say
  goodbye, and the dashboard only listens, so the browser kept a dead connection open for many minutes and the
  readings stayed frozen with no warning. Every PC sends readings at the dashboard's refresh rate, so the dashboard
  now treats about 5 seconds of silence (3 missed readings at slower rates) as a lost connection: the PC's page shows
  **Can't reach …** with the time of the last reading, its cards fade, and it reconnects by itself, with no reload,
  as soon as the PC is back. A phone that slept or a tab the browser paused doesn't count as silence.
- **Switching off the PC the dashboard was opened from also froze the other PCs**, without a warning, on a phone (or
  any HTTPS dashboard) that doesn't trust their own certificates. Such a browser can only reach those PCs through the
  PC that served the page, which passes their readings on; with that PC off there is no way to them. They now say so
  ("This device reaches HP-NAS through LEVI-ASUS-PC, … and that one isn't answering either") with a button to set up
  this device for that PC: trust its certificate once and the dashboard connects to it directly, so it keeps
  updating whichever other PC is off. When the PC that served the page comes back, the others reconnect right away.
- The relay noticed a PC that went away only when the connection finally broke, and then dropped the dashboard's
  connection without a word. It now pings that PC every 5 seconds, gives up after 10 without an answer, and tells the
  dashboard the PC went away.

### Changed
- A PC reached through another one moves to a direct connection by itself as soon as this browser can reach it (its
  certificate was trusted, or it's back on this network): checked every minute and when the dashboard is looked at
  again, so trusting a certificate takes effect without reloading. Before, the choice was only made again after a
  disconnect.
- Settings → Devices says **Through LEVI-ASUS-PC · Connect directly** for a PC reached through another one, and the
  status dot's tooltip says "Connected through …", so it's clear which PCs depend on the one that served the page.

## [0.19.0] - 2026-11-15

### Added
- **On-screen display (OSD)**: readings drawn over games and everything else on the PC's own screen, for when there's
  no second screen or phone to put the dashboard on. It's each PC's third layout, next to the desktop and phone
  ones, with readings of its own, and is set up in the dashboard's new **OSD view** (the screen button in the top
  bar). That view shows a picture of the PC's screen (its real shape, from the tray app) with the readings where
  they go, on a game-like scene, dark or light, and stays live.
  - Each reading goes in one of 8 places: the corners, the middle of each edge (top, bottom, left and right) except
    the center of the screen, which is left to the game. In each place it goes **under** the reading before it (a new
    line) or **beside** it (on the same line), so CPU temperature, load and power can share a line in the top left
    while the frame rate, native frame rate and frame time stack in the top right. Drag a reading onto another one to
    put it beside it, under a line for a new line, or to another place; click it to change it.
  - Per reading: sensor (the same live picker as cards), label (or none), size (5 steps), its own colour or the
    OSD's, thresholds that colour the number, unit shown or hidden, unit (GB/MB…), decimals.
  - For the whole OSD: font (the fonts installed on that PC), bold, size, number colour, label and unit colour,
    transparency, a backdrop behind each group (opacity and colour), outline, shadow or neither, distance from the
    screen's edges, which screen, refresh rate (500 ms to 5 s), and the **shortcut** that shows and hides it
    (**Ctrl+Shift+S** by default; record any other, or none). Changes show in the preview as you make them.
  - **Suggested OSD**: CPU and GPU temperature, load and power on a line each, VRAM and RAM top left; FPS (larger),
    native frame rate and frame time top right.
  - Shown or hidden from the shortcut, the tray menu (**On-screen display**), the switch in the OSD view or the API
    (`POST /api/osd/show`, `/hide`, `/toggle`); it stays that way after a restart. `GET /api/osd` returns it with
    what each reading shows now ([API](docs/API.md#on-screen-display)).
  - Saved layouts, export and import, undo and redo work for the OSD too (an OSD keeps its settings with it).
  - The tray app draws it (the service can't draw on your screen): one small window per place, always on top, that
    clicks and keys go through and that never takes the focus, so a game isn't interrupted. Nothing is injected into
    games. It shows over windowed, borderless and most full screen games (DirectX 12 has no exclusive mode, and
    Windows' fullscreen optimizations usually cover DirectX 11); only games in true **exclusive full screen**, mostly
    older ones, hide it. The SYSCOM tray app must be running, as it is after sign-in. Hidden, it costs nothing: the sensors are only
    read for it while it shows.

### Fixed
- **Saving the list of PCs failed** (HTTP 500) when a PC in it had HTTPS turned off, so the list wasn't kept on the
  PC that served the dashboard.

## [0.18.4] - 2026-11-14

### Fixed
- **Signing in to another PC failed with "Failed to fetch"** on a dashboard opened over HTTPS (the phone app, or
  `https://` on a PC), when this browser doesn't trust that PC's own certificate. Adding the PC worked, through the
  PC that served the page, but after the page was opened again the sign-in went straight to the other PC, which the
  browser refuses without its certificate. The dashboard now decides how to reach a PC before it signs in, as it
  already did before connecting, so the sign-in goes through the PC that served the page too. A sign-in that can't
  reach the PC says so ("Can't reach …") instead of "Failed to fetch" or "Wrong password".
- **Adding a PC found on the network could fail with "Could not reach that address"** when the PC that served the
  page hadn't heard that PC's network announcement in the last 20 seconds (a laptop on Wi-Fi, say). The dashboard
  now also asks for it by the address it was found at.
- **The phone setup window showed no QR code on a PC with a single network address**, such as a laptop on Wi-Fi
  only: the code was only drawn when an address was picked from the list, which is hidden when there is just one.
  The window also wrote "Privacy  Security" for the iPhone setting; it says "Privacy & Security" now.

### Changed
- A PC can be added from an HTTPS dashboard by its name as well (`FOFO-PC`), when the PC that served the page has
  found it on the network: the relay looks the name up among the SYSCOM PCs it has heard.
- A plain HTTP dashboard that can't reach another PC itself goes through the PC that served the page, like an HTTPS
  one.

## [0.18.3] - 2026-11-12

### Fixed
- **The SYSCOM service crashed when an NVIDIA graphics driver was installed** (Event Viewer: Application Error
  1000 for `syscom.exe` in `coreclr.dll`, exception code 0xc0000005, and a .NET Runtime 1026 entry whose stack
  starts at `NvidiaML.NvmlDeviceGetPowerUsage`). Installing a graphics driver switches the card off for a moment, and
  NVIDIA's NVML library, which LibreHardwareMonitor reads the card's power draw from, crashes the program that asks
  it for a reading then. .NET can't catch that kind of crash, so the whole service went down until Windows started
  it again. Now Windows asks SYSCOM before it switches a card off, and waits: SYSCOM finishes the reading in
  progress, stops reading the graphics cards and lets Windows go on. Right before every reading SYSCOM also checks
  that no card is about to go or has gone and come back (for when it runs without administrator rights, from
  source say). The graphics card readings pause meanwhile, and a few seconds after the cards are back SYSCOM opens
  them again, so NVIDIA's libraries start over with the new driver. The other readings carry on. The Windows event
  log (Application) says when the readings pause and resume.
- After a graphics card restarted (or its driver was reinstalled), NVIDIA's power draw stayed frozen at its last
  value until SYSCOM restarted. The cards are opened again now, so the readings are live.
- **A sensor read that never finishes no longer leaves the sensors stuck.** When reading the sensors takes more than
  10 s (a hardware driver that stopped answering; 3 minutes for the first read, which finds the hardware), SYSCOM
  writes an error in the event log and restarts itself, as **Restart server** in the tray menu does.

### Changed
- Microsoft.Extensions.Hosting.WindowsServices 10.0.15 (was 10.0.14).

## [0.18.2] - 2026-11-01

### Fixed
- **The tray icon didn't appear after Windows restarted**, although the tray app was running. It starts as you sign
  in, often a few seconds before Windows has made the taskbar, and an icon added before then is lost. Apps add their
  icon again when Explorer announces the new taskbar, but Windows doesn't pass that announcement on to an app running
  as administrator, which the tray app is. It now lets it through, and also adds its icon again when it sees a new
  taskbar on its next refresh (this also covers Explorer restarting).
- **The SYSCOM service didn't start with Windows on some PCs**, and the tray app said SYSCOM is not running. The
  service read all the hardware, every drive's health data included, before telling Windows it had started. While
  Windows starts (with backup software starting too, say), that can take longer than Windows waits for a service
  (30 s, on some PCs 45 s), and then Windows gives up and doesn't try again: events 7009 and 7000 in the System log.
  SYSCOM now tells Windows at once and finds the hardware afterwards; the dashboard answers meanwhile and gets the
  sensors as soon as they're found. The Windows event log (Application) says how long that took: "Found … sensors
  in … s". It also no longer resets the permissions of every file in its data folder at every start (thousands of
  files with the update backups), only when the folder isn't locked down yet.
- When the tray app starts (as you sign in) and the service is stopped, it starts it, unless the service was set to
  start manually or disabled. **Restart server** in the tray menu starts a stopped service too.
- Windows now restarts SYSCOM also when it stops with an error, not only when it crashes, and SYSCOM reports a stop
  caused by a failing part as an error. The setup (and `install.ps1`) sets this up; in-app updates don't change
  service settings, so run the 0.18.2 setup once to get it.

### Changed
- An in-app update counts as successful once the new version has read the sensors (`/api/health?ready=true`), as
  before, when SYSCOM read them before answering at all. A new sensor library that hangs is still rolled back.

## [0.18.1] - 2026-11-01

### Fixed
- **The setup ended with "Unable to execute file … syscom-tray.exe, CreateProcess failed; code 740"** when *Open
  SYSCOM* was ticked on its last page. The tray app needs administrator rights, and the setup started it without
  them. It now starts it with the setup's own rights. Nothing else was affected: SYSCOM was installed, and the tray
  app was already running from its sign-in task. CI now checks that the setup starts the tray app this way.

## [0.18.0] - 2026-11-01

### Added
- **A Windows setup: `SYSCOM-Setup-<version>.exe`.** Download it, run it, click through: no zip to extract, no
  PowerShell script, no "Run with PowerShell" blocked by Windows because the file came from the internet. It installs
  SYSCOM with its own .NET runtime, the PawnIO driver when needed, the service, the firewall rules and the tray app,
  lists SYSCOM in Settings → Apps → Installed apps with an uninstaller (which asks whether to keep your settings and
  history), and upgrades an existing SYSCOM in place, including one installed with `install.ps1`. Made with Inno
  Setup 7.1.1. It isn't code-signed yet, so Windows may say it protected your PC: **More info → Run anyway**. The
  zip with `install.ps1` stays available for scripted installs.
- **Each card can refresh at its own rate**: every 500 ms to every 60 s, or (the default) at the dashboard's rate.
  Card editor → *Refresh*. Cards on different rates share one connection; the PC reads its sensors at the fastest
  rate any card asks for. PCs still on an older version keep using the dashboard's rate.
- **An API with keys.** Create and revoke keys in the dashboard (Settings → *API keys and reference…*): a read key
  reads everything the dashboard shows, a full-access key can also change the dashboard and the list of PCs. Every
  sensor with its value (filter by category, kind of reading, hardware or name), sensors by category, the history,
  and cards, sections and whole dashboards with their readings as the cards show them (unit, text, colour level).
  The live WebSocket stream takes keys too.
- **An API button on every card, section and dashboard** (`</>` in edit mode, and *API…* in the dashboard's tools).
  It shows the exact address and ready-to-run examples (curl, PowerShell, Python, JavaScript, browser) for that card,
  filled in with the PC's address and your key, and *Try it* shows the live answer. The window also has the keys and
  the full reference, with examples built from the PC's own sensors.
- **API reference on GitHub**: [docs/API.md](docs/API.md) is generated from the same source as the in-app one, and
  CI fails if it falls behind.
- **Benchmark**: `build\benchmark.ps1` measures SYSCOM's CPU and memory idle and with a dashboard streaming every
  sensor at 1 s and 500 ms, and other monitoring apps side by side with `-Compare`. CI runs it on every change,
  against LibreHardwareMonitor's own app. The README shows the results.
- **CI installs the setup** on Windows, checks the service, tray task, firewall rules, Start menu, Installed apps
  entry and the API, upgrades over it and uninstalls it, checking nothing is left behind.

### Changed
- The README shows what the dashboard can do now: card types and gauge styles, per-card options, layouts, looks, the
  API and how light SYSCOM is, with new screenshots. The roadmap includes a Linux release.

### Fixed
- **Animations didn't play in desktop browsers** (they did on phones). Windows with *Animation effects* turned off
  (Settings → Accessibility → Visual effects, off on many PCs) tells browsers to reduce motion, and the dashboard
  followed it. Appearance → *Animations* now has **Smooth** (the default: always animate), **Follow system** (the old
  behaviour) and **Off**.

## [0.17.2] - 2026-11-01

### Fixed
- **SYSCOM took 30 seconds to stop, then crashed, whenever a dashboard was open** (a phone on the wall, a browser
  tab). Each open dashboard kept the server waiting until Windows' time limit ran out. Open dashboards (direct and
  relayed) are now told right away that SYSCOM is restarting, and reconnect when it's back; stopping takes a moment.
  A stop that still runs out of time ends quietly instead of crashing.
- **install.ps1 failed halfway with "file is being used by another process"** and closed its window. Windows reports
  the service as stopped before its process has exited (a crashing one lingers while its crash dump is written), so
  the installer started copying too early. The installer (and the updater, and uninstall.ps1) now wait for the process
  itself to exit, stop anything else still running from the install folder, and retry a locked file a few times.
- **The installer's window closed before you could read it.** When it restarts itself as administrator, the window
  now stays open at the end, showing the addresses and password or what went wrong. Everything it shows is also
  written to `%ProgramData%\SYSCOM\install.log`.

## [0.17.1] - 2026-11-01

### Fixed
- **Updating SYSCOM from the tray app failed and rolled back while the tray app was running.** The update also
  replaces the tray app's own files, and Windows doesn't let a running program's files be overwritten. The updater
  now renames those files aside and puts the new ones in their place; the old copies are deleted later. The tray app
  then restarts itself into the new version (with its window open, if it was).
- **The tray window kept showing the old version and "Installing updates…"**, so it looked like nothing happened.
  The outcome of an update is now read as soon as the updater writes it, not only when SYSCOM starts.
- **Update buttons could be clicked again while an update ran.** Check for updates, Update selected, Update all and
  Restart server are disabled, with a progress bar, from the click until SYSCOM is back and the result shows
  (in red when the update failed or was rolled back). A second request while SYSCOM restarts is refused.
- **"The SYSCOM service is stopped. Start it now?" popped up during an update** (and again every few seconds when
  answered No). It's not asked while an update restarts SYSCOM, and only once otherwise.
- A failed or rolled-back version could be installed automatically again; it's now skipped until a newer one ships.
- Updates that download a lot (the .NET runtime) no longer time out in the tray app after two minutes.

### Added
- **Start menu entries**: *SYSCOM* opens the tray app's window (and starts the tray app if it was closed), *SYSCOM
  dashboard* opens the dashboard. Opening SYSCOM while it already runs brings its window up. Installs that update
  in place get them the first time the new tray app starts.
- The tray app has the SYSCOM icon in Explorer and the Start menu.
- When SYSCOM itself is updated, the new version's updater installs it, so updater fixes apply to that same update.
- Old update folders are pruned (the 5 newest are kept).

## [0.17.0] - 2026-11-01

### Added
- **Saved layouts.** Save the layout on screen under a name and switch between saved layouts with one click (the
  layers button in the top bar, or Settings → Layouts…). Desktop and phone layouts are saved separately, on the PC.
  The saved layout in use shows next to the PC's name, with a • once it's been changed; Save changes, Replace,
  Rename, Export and Delete are on each entry.
- **Export and import per PC and per layout** (desktop or phone). An export file names the readings it uses, so
  importing it on another PC matches each reading to that PC's sensors: the same sensor, else the same kind of
  reading on the same kind of hardware with the same name (CPU Total, GPU Core, …), else the closest name. Drive
  letters only match the same letter. The result lists readings that weren't found; those cards stay, marked
  unavailable, until another sensor is picked. Old backup files still import.
- **Undo and redo** of the last 5 dashboard edits (buttons in edit mode, Ctrl+Z, Ctrl+Y or Ctrl+Shift+Z).
- **Dashboard background** per PC: the theme's, a colour, or a picture (fill, show whole or tile, with a fade toward
  the theme colour so readings stay legible). Pictures are stored on the PC (`/api/dashboard/background`), scaled
  to at most 2560 px first, so every browser and phone sees the same background.
- **Card transparency**: card background opacity for the whole dashboard (Appearance) and per card (widget editor).
- **Corner rounding** for cards and bars, from square to fully rounded, for the dashboard and per card.
- **Smooth animations**: gauges, needles and bars glide to each new reading, numbers count to it and graphs scroll
  steadily instead of jumping, over most of one polling interval. Can be turned off (Appearance), and stays off
  when the system asks for reduced motion.
- **Full screen**: the button in the top bar (or F) hides the bar with the PC's name and buttons, and the browser's
  bars where it allows; Esc or the corner button leaves it. The PC's name shows for a moment when swiping.
- **Unit (suffix) position for every card type**: right, left, above, below or hidden, for gauges of every style
  (segments and ring included), bars and graphs, not only big numbers.
- **Value size for every card type**, gauges included (extra small to extra large), like the extra readings' size.
- **Bars: show or hide the min and max values.** Hidden, a vertical bar keeps its width and stays centered in the
  card, and a horizontal bar uses the room.
- **500 ms polling** in Settings (1 s stays the default).
- **Automatic updates.** Each PC checks this repository's releases every 6 hours and installs new versions of
  SYSCOM and its dashboard by itself (default), or of every component, or only notifies (tray app → Install
  updates automatically). An update that restarts SYSCOM waits until no dashboard is open, for up to a day. A version that failed
  and was rolled back is not tried again. Open dashboards reload themselves once the PC they were opened from has
  a newer dashboard.
- **Releases on merge**: merging a version bump to `main` builds the package and publishes the GitHub release
  (`release.yml`), which is what installed PCs update from.
- **Tray icon styles**: Colour (default), Transparent, or Transparent grayscale like modern tray icons, which
  follows a light or dark taskbar. In the tray menu (Tray icon) and the main window.
- Server: `POST /api/token` (renew a sign-in), `GET`/`PUT /api/devices` (the device list), the dashboard
  background endpoints, `/relay/{pc}/…` (see below), and `GET`/`POST /api/admin/settings` for the tray app.

### Changed
- **Sign-ins last 30 days after their last use** instead of 30 days after signing in: an open dashboard renews its
  sign-in once a day.
- **The device list is kept on the PC that serves the dashboard**, as well as in the browser. Opening the dashboard
  on another address of the same PC (localhost, its IP, https), or in another browser, brings every added PC back;
  each one still asks for its own password. Adding or removing a PC anywhere updates the others.
- **Adding a PC from the HTTPS dashboard (the phone app) just works.** When the browser doesn't trust that PC's
  certificate (each PC has its own), the PC that served the dashboard relays to it on the LAN (`/relay/…`), so
  only that first PC's certificate is needed. Only SYSCOM's sign-in, readings and dashboard endpoints are relayed
  (never the management API), only to SYSCOM servers on the local network, and every PC still checks its own
  password.
- A PC's dashboard on the server now also holds its appearance and saved layouts (`look`, `saved`, `current`).
- Rebuilt cards (after an edit, undo, or switching layouts) show the latest readings at once instead of a blank for
  up to one polling interval.

### Fixed
- A PC added the evening before was gone after signing in again on the desktop. Browsers keep a page's data per
  address, and the tray app opens `http://localhost:47810` while other links use the PC's IP, so each address had
  its own device list. The list now lives on the PC (see Changed).
- Importing a layout exported on another PC added nothing: it only looked for the exporting PC's own entry.
- Adding a discovered PC from the HTTPS dashboard failed until that PC's certificate had been installed by hand.

## [0.16.2] - 2026-10-31

### Fixed
- `install.ps1` listed Hyper-V and WSL addresses and used the first one for the phone link. It now shows only
  network adapters with a default route.

## [0.16.1] - 2026-10-31

### Fixed
- Native frame rate under NVIDIA frame generation: the Reflex trace provider was enabled at a level that never
  delivered its markers.

## [0.16.0] - 2026-10-31

### Added
- Percent used for any "X Used" / "X Total" pair, worked out by the server (e.g. "GPU Memory Used" in % on every GPU
  vendor), and Total, Free and % for Windows' "D3D Dedicated Memory Used", the VRAM figure Task Manager shows.
- NVIDIA's power as a share of the card's power limit ("GPU Power" in %) is listed under Power, next to the watts,
  and the suggested GPU card falls back to it when a card reports no watts.
- Sensors that LibreHardwareMonitor only adds after its first readings (NVIDIA's "GPU Package" watts among them)
  show up instead of being missed until a restart.

## [0.15.0] - 2026-10-31

### Added
- The widget editor's sensor list shows every sensor's live reading, and percentages of how full memory or a drive
  is are listed with the sizes. Adding another reading to a card uses the same kind of list (device tabs, search,
  live readings, this card's device first), instead of a dropdown without values.

## [0.14.0] - 2026-10-31

### Added
- Separate desktop and phone layouts per PC, each with its own cards, sensors and sections. Phones and the phone
  preview use the phone layout, which follows the desktop one until it is changed. Graphs keep their history when
  cards are rebuilt or the layout switches.

## [0.13.0] - 2026-10-31

### Added
- Native frame rate next to the shown one under frame generation: NVIDIA DLSS FG (via Reflex PC Latency Stats),
  Intel XeSS FG and AMD Fluid Motion Frames, from public trace events (no injection). The suggested FPS card shows
  both. `tools\trace-frames.ps1` and `tools\analyze-frame-trace.py` record and summarise a game's frame events when
  the numbers look wrong.

## [0.12.0] - 2026-10-31

### Added
- Big-number cards (such as FPS): the number left, centered or right, in one of five sizes, with its unit right or
  left of it, centered above or below it, or hidden.

## [0.11.0] - 2026-10-31

### Added
- The dashboard keeps the screen on while it's open and in front (Screen Wake Lock): on phones and tablets by default,
  or always, or never (Settings). Browsers allow it on the secure (https) address.

## [0.10.0] - 2026-10-31

### Added
- Each card's title and subtitle (the device name by default) can be renamed, and the subtitle hidden.

## [0.9.0] - 2026-10-31

### Added
- Up to 3 sensors on one card: the main display plus up to 2 more readings, each shown as a value, a small graph, or
  both (e.g. CPU load with its power draw, a fan's % with its RPM), each placed left, center or right and in one of
  five text sizes, with the unit beside, above or below the number or hidden, with an editable label (by default the
  sensor's name when it shares the main reading's unit), styled like the main reading. The suggested layout puts
  power under the CPU and GPU load gauges and the VRAM % next to the VRAM bar. A graph card can hide its number
  (graph only).

## [0.8.0] - 2026-10-31

### Added
- Thickness of gauge arcs, bars and graph lines grows and shrinks with the card, and each card has a thickness setting
  (25 to 300 % of that) to make it thinner or thicker.

## [0.7.0] - 2026-10-31

### Added
- More ways to show a reading: five gauge styles (arc, semicircle, ring, needle, segments), horizontal and vertical
  bars, and a choice of where the value sits (gauge: top, center, bottom; bars: above, below, beside or inside).

## [0.6.0] - 2026-10-31

### Added
- Each PC stores its own dashboard (`/api/dashboard`), so every browser and phone sees the layout prepared for it;
  changes reach open dashboards right away.
- History: every sensor is recorded for 30 days (`/api/history`); tapping a card opens a chart with a 1, 3, 7, 14 or
  30 day slider, the average line, the lowest-to-highest band and the range's lowest, average and highest readings.

## [0.5.0] - 2026-10-31

### Added
- Dashboard layout: cards on a grid of columns and rows (4 columns on a phone), resizable by dragging a corner, with
  content that scales to the card; drag and drop reordering in edit mode; sections (titled groups that can be moved,
  renamed and folded away); a device icon on every card; phone preview on wide screens.

## [0.4.0] - 2026-10-31

### Added
- Widget editor: device tabs with reading filters nested under the chosen tab, instead of one long sensor list;
  a unit per reading (sizes in B, KB, MB, GB or TB whatever unit the sensor reports; data rates automatic or fixed
  in KB/s, MB/s, GB/s or Mbit/s, for extra readings too); bars for VRAM, RAM and drive space scale to the live total.

## [0.3.0] - 2026-10-31

### Added
- Frame rate, frame time and worst frame time for any GPU, from Windows' graphics present events (no injection);
  in the suggested layout.
- The dashboard keeps streaming while its tab is in the background, and keeps readings and graph history across
  reconnects.

## [0.2.0] - 2026-10-31

### Added
- Installable phone app: the dashboard is a PWA (manifest, icons, offline shell). Optional HTTPS on port 47812 with
  each PC's own name-constrained certificate authority and an auto-renewed server certificate, a phone setup page
  (`/trust`, iOS profile or certificate download with per-platform steps), and a QR code for it in the tray app
  (**Set up phone…**). A dashboard opened over HTTPS talks HTTPS to every PC.

## [0.1.0] - 2026-10-31

### Added
- Server (`syscom.exe`): LibreHardwareMonitor sensors plus drive space, shared polling loop (500 ms minimum,
  idle with no clients), WebSocket stream, password sign-in with signed tokens and lockout, LAN discovery,
  Windows service hosting.
- Web dashboard: multiple PCs with swipe navigation, gauges, bars, graphs and values, min/med/max colour
  thresholds, suggested layout, per-device polling interval, light/dark/auto theme, layout export/import.
- Component management: health and update checks for SYSCOM, web dashboard, LibreHardwareMonitor, PawnIO and
  the .NET runtime. One-click updates with checksum verification, backup and automatic rollback.
- Tray app (`syscom-tray.exe`): health icon, update notifications, component table, password change, restart.
- Packaging: `build\package.ps1` (full package with bundled runtime and PawnIO, update assets, feed.json),
  `install.ps1` / `uninstall.ps1`, CI and release workflows.

[0.17.0]: https://github.com/rotate4all/syscom/releases/tag/v0.17.0
