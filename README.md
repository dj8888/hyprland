# hyprland config files

## Table of Contents

-   [Installation](#installation)
-   [One-time setup (per install)](#one-time-setup-per-install)
-   [Quickshell (desktop shell)](#quickshell-desktop-shell)
-   [Dependencies](#dependencies)
-   [Hybrid GPU (Intel + NVIDIA PRIME)](#hybrid-gpu-intel--nvidia-prime)
-   [Speech-to-Text, Text-to-Speech, and Ponti (local voice AI)](#speech-to-text-text-to-speech-and-ponti-local-voice-ai)
-   [buildPDF](#buildpdf)
-   [tmux-file-picker](#tmux-file-picker)
-   [sxiv key-handler](#sxiv-key-handler)
-   [Claude Code Profiles](#claude-code-profiles)

## Installation

> Install the required dependencies based on your system manually and clone the repo in ~/.config/

This configuration uses Hyprland's Lua configuration format (`hyprland.lua`). Hyprland 0.57 or newer is required; support for the legacy `.conf` configuration format was removed upstream in version 0.57.

### One-time setup (per install)

After cloning on a new system, symlink the pacman hook so Dolphin (and other KDE apps) get the correct applications menu and MIME defaults on Hyprland:

```bash
sudo mkdir -p /etc/pacman.d/hooks
sudo ln -sf ~/.config/pacman/hooks/arch-applications-menu.hook /etc/pacman.d/hooks/
```

Install `archlinux-xdg-menu` if you use Dolphin. Optional: add the options in `pacman/pacman.conf.snippet` to `/etc/pacman.conf`; if you need 32-bit packages (e.g. Steam, hybrid NVIDIA), enable `[multilib]` per `pacman/pacman.multilib.snippet`. See **[pacman/hooks/README.md](pacman/hooks/README.md)** for details.

### Session startup

Hyprland is started directly by **ly** (`ly@tty1.service`). UWSM is not used; the `uwsm start` block in `zsh/.zprofile` is commented out.

## Quickshell (desktop shell)

Quickshell is the active desktop shell for this Hyprland setup. It replaces the six legacy desktop utilities — Waybar (bar), SwayNC (notifications), SwayOSD (on-screen display), Wofi (launcher and pickers), Wlogout (power/session menus), and Hyprlock (lockscreen) — with a single QML-based shell.

It is maintained as an independent Git submodule at `quickshell/` (remote: `https://github.com/dj8888/quickshell.git`) and is pinned to a specific commit; this config does not advance the submodule pointer. Hyprland starts it from `hypr/hyprland.lua` with `qs --daemonize --no-duplicate`.

Major desktop functionality: bar, notifications, OSD, application launcher, clipboard and emoji pickers, wallpaper picker, power/session menu, and the secure Wayland session lockscreen (PAM authentication).

After cloning, initialize the submodules:

```bash
git submodule update --init --recursive
```

To pull Quickshell updates when appropriate:

```bash
git submodule update --remote quickshell
# then review and commit the new submodule pointer in this repo
```

Quickshell is installed from the AUR as `quickshell-git` (`yay -S quickshell-git`), which builds Quickshell from upstream Git against the system's installed Qt libraries. This is preferred over the prebuilt stable `quickshell` release package; after Qt upgrades, rebuild/reinstall `quickshell-git` to resolve any library or ABI incompatibility. This config additionally relies on `wl-clipboard`, `wtype`, `playerctl`, and `jq`, which remain listed below.

### Keybindings

| Key | Action |
|-----|--------|
| `Super+R` | Application launcher |
| `Super+C` | Overview (window/task switcher) |
| `Super+X` | Notifications |
| `Super+V` | Clipboard picker |
| `Super+.` | Emoji picker |
| `Super+Shift+P` | Wallpaper picker |
| `Super+Shift+L` | Power / session menu (lock, logout, suspend, reboot, shutdown) |
| `Super+B` | Restart Quickshell |

### Desktop theming files

These are tracked and deployed by the normal clone-into-`~/.config` flow (no extra step):

| File | Purpose |
|------|---------|
| `fontconfig/fonts.conf` | aliases `Fira Code` → `FiraCode Nerd Font` and `FontAwesome` → `Font Awesome 7 Free` (kitty, Quickshell) |
| `gtk-3.0/settings.ini`, `gtk-4.0/settings.ini` | GTK font/theme/cursor (Adwaita Sans 11, Orchis-Grey-Dark, Bibata) |
| `qt5ct/qt5ct.conf` | Qt5: `Windows` style, Noto Sans 12, Breeze Dark icons; SpaceBlack/Kvantum does not apply to Qt5 here |
| `qt6ct/qt6ct.conf` | Qt6: `kvantum` style, Adwaita Sans/Mono 11, Breeze Dark icons |
| `Kvantum/kvantum.kvconfig` | selects the bundled `SpaceBlack` Kvantum theme |
| `color-schemes/BreezeDarkGrey.colors` | Dolphin-only Breeze Dark variant with a lighter grey accent (symlinked into `~/.local/share/color-schemes`) |

Bundled here: the Kvantum `SpaceBlack` theme, `kvantum.kvconfig`, `BreezeDarkGrey.colors`, and the settings files above. The Orchis GTK theme, Bibata cursors, FiraCode Nerd Font, Font Awesome 7, Adwaita/Noto fonts, and Kvantum itself are separate installs. `qt6ct/qt6ct.conf` also expects `~/.config/qt6ct/colors/SpaceBlack.conf`, which is machine-local and not tracked. The `kvantum` package provides the Qt6 style plugin only; `kvantum-qt5` is not installed, so Qt5 apps use the tracked `qt5ct` `Windows` style rather than SpaceBlack.

After cloning / first boot:

```bash
fc-cache -f                     # pick up the fontconfig aliases
kbuildsycoca6 --noincremental   # KDE/Dolphin menu + MIME cache (also runs at Hyprland start)
# KDE only scans XDG data dirs for color schemes, so link the tracked one into place:
mkdir -p ~/.local/share/color-schemes
ln -sf ../../../.config/color-schemes/BreezeDarkGrey.colors ~/.local/share/color-schemes/BreezeDarkGrey.colors
```

Optional: sync the GNOME/dconf side with the tracked GTK settings:

```bash
gsettings set org.gnome.desktop.interface gtk-theme 'Orchis-Grey-Dark'
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
gsettings set org.gnome.desktop.interface font-name 'Adwaita Sans 11'
gsettings set org.gnome.desktop.interface document-font-name 'Adwaita Sans 12'
gsettings set org.gnome.desktop.interface monospace-font-name 'Adwaita Mono 11'
gsettings set org.gnome.desktop.interface cursor-theme 'Bibata-Original-Classic'
gsettings set org.gnome.desktop.interface cursor-size 24
gsettings set org.gnome.desktop.interface icon-theme 'Adwaita'
```

KDE apps (Dolphin) read their **own** config from `~/.config/kdeglobals`; it is per-machine and intentionally not tracked. Set it once:

```bash
kwriteconfig6 --file kdeglobals --group Icons --key Theme breeze-dark
kwriteconfig6 --file kdeglobals --group KDE  --key widgetStyle kvantum
kwriteconfig6 --file kdeglobals --group General --key font 'Adwaita Sans,11,-1,5,50,0,0,0,0,0'
kwriteconfig6 --file kdeglobals --group General --key fixed 'Adwaita Mono,11,-1,5,50,0,0,0,0,0'
kwriteconfig6 --file kdeglobals --group General --key menuFont 'Adwaita Sans,11,-1,5,50,0,0,0,0,0'
kwriteconfig6 --file kdeglobals --group General --key toolBarFont 'Adwaita Sans,10,-1,5,50,0,0,0,0,0'
```

## Dependencies

*(Packages used by this config. “Optional / extra” = not required for keybinds/scripts but useful or installed on the reference system.)*

### Essential Hyprland
- **hyprland**
- **hyprpaper** (static wallpapers)
- **hypridle** (idle/DPMS; locks via Quickshell)
- **hyprshot** (screenshots; keybinds `mainMod+N` / `mainMod+Shift+N`)
- **xdg-desktop-portal-hyprland** (screen sharing, file pickers)
- **wev** (input debugging; optional)

*Note: hyprnotify is not used; its autostart line is commented out in `hypr/hyprland.lua`.*

### Hyprland plugins (hyprpm)
- **hyprpm** (separate Arch package: `pacman -S hyprpm`; plugin manager for Hyprland). `hyprpm reload` runs at session start in `hypr/hyprland.lua`.
- **Hymission** (optional Mission Control): `hyprpm add https://github.com/gfhdhytghd/hymission` then `hyprpm enable hymission`. The config binds `Super+Tab` and a three-finger swipe up only when the plugin is loaded.

### Session / UI
- **Quickshell** (desktop shell — bar, notifications, OSD, launcher, pickers, power/session menu, lockscreen; provided by the `quickshell/` Git submodule)
- **hyprmoncfg** (optional AUR tool: `yay -S hyprmoncfg`) for arranging monitors interactively. This repo does not use it; no generated monitor file is tracked. `hypr/hyprland.lua` loads `hypr/hyprmoncfg-monitors.lua` only if present.
- **kitty** (terminal)
- **tmux**, **zsh**, **yazi**
  - **tmux-sessionizer** (external, must be installed separately; not provided by this repo): `tns` (shell alias) launches it; in tmux use **`prefix + s`** to open it in a new window. Upstream: https://github.com/ThePrimeagen/tmux-sessionizer (relies on tmux and fzf). (`~/.config/hypr/scripts` is on `PATH` via `zsh/.zprofile`.)
  - **tmux-file-picker**: fuzzy file/dir picker inside tmux popups. See [tmux-file-picker](#tmux-file-picker) below. Requires **fzf** and **fd**.
- **wl-clipboard** (required by cliphist, the Quickshell emoji picker (`wl-copy`), and the sxiv key-handler; provides `wl-copy`)
- **cliphist** (clipboard-history backend, populated by `wl-paste` watchers; `mainMod+V` opens the Quickshell clipboard picker)
- **wtype** (types selected text; required by the Quickshell emoji picker; `Super+.`)
- **playerctl** (media keys: play/pause, next, prev)
- **mpv-mpris** — MPV addon that exposes playback controls through the MPRIS/D-Bus interface, letting `playerctl` and desktop media controls interact with MPV. MPV remains the actual media player (listed under [Optional / extra](#optional--extra)); mpv-mpris is only the desktop-media integration addon. Arch package: `mpv-mpris`; `sudo pacman -S mpv-mpris`. Upstream: https://github.com/hoyon/mpv-mpris
- **ly** (display manager; optional if you start Hyprland another way)

### Wallpaper scripts
- **mpvpaper** (optional live/video wallpapers)
- **jq** — lightweight CLI JSON processor. Used by `wallpaper_common.sh` to read monitor names from `hyprctl monitors -j` so mpvpaper can target each display. (Arch: `jq`)
- Defaults are set in `hypr/scripts/wallpaper_common.sh`: static `/mnt/data/Wallpapers/ldrs01.png`, live `~/Pictures/wallpapers/fireplace.gif`. Wallpapers are not bundled; edit those variables for your system. The current mode is saved to `hypr/wallpaper_state` (ignored).

### Tooling
- **dolphin** (file manager; `mainMod+F`)
- **tree**, **fzf**, **brightnessctl**
- **Notetaker / notes** (`mainMod+E`, `mainMod+Shift+E`):
  - [nvim](https://github.com/dj8888/.config-nvim) (recommended). In nvim: **`<leader>pd`** builds PDF from the current Markdown file using **buildPDF** (Mermaid diagram support; see [buildPDF](#buildpdf) below). Daily notes (`note-*.md`) build into `~/Documents/notes/pdf/` on save via **buildNote**.
  - **pandoc-cli** (or pandoc), **texlive-latexextra**, **texlive-xetex**, **texlive-fontsrecommended**
  - **zathura**, **zathura-pdf-poppler**

### Theming
- **qt6ct**, **qt5ct** (Qt theming)
- **kvantum** — upstream theme: [Space](https://github.com/EliverLara/Space-kde). This repo also ships `Kvantum/SpaceBlack/`, a self-contained pure-black variant that keeps Space's transparency. `Kvantum/kvantum.kvconfig` is tracked and already selects `SpaceBlack`; activate manually if needed with `kvantummanager --set SpaceBlack` (revert: `--set Space`). The `kvantum` package is Qt6-only here; install `kvantum-qt5` if Qt5 apps should also use Kvantum.
  - Only the `#16181d` surfaces and SVG fills become black; `transparent_dolphin_view`, `reduce_window_opacity=18`, and the 60% window alpha are preserved. Kitty remains the black-glass reference.
  - `SpaceBlack.kvconfig` + `SpaceBlack.svg` and the `kvantum.kvconfig` selector are tracked; the upstream `Space/` directory stays ignored, so the custom theme is self-contained.
  - KDE apps use a separate icon theme from GTK. Set it with `kwriteconfig6 --file kdeglobals --group Icons --key Theme breeze-dark` (details in [Desktop theming files](#desktop-theming-files)); Dolphin then uses Breeze Dark folder/file icons. Dolphin's per-app color scheme is set in `~/.config/dolphinrc` with `[UiSettings] ColorScheme=BreezeDarkGrey` (not tracked; adopt it after setting up the symlink above). Breeze folder icons are tinted from the scheme's `Selection` color, which is why the grey accent lives in `color-schemes/BreezeDarkGrey.colors`.
- **nwg-look** (e.g. theme: [Orchis](https://github.com/vinceliuice/Orchis-theme)). This config uses the black variant; from the Orchis repo run:
  ```bash
  ./install.sh -t grey -c dark -s standard -l --tweaks black submenu
  ```
- **bibata-cursor-theme** — cursor theme in use: **Bibata-Original-Classic** (size 24; set in `hypr/hyprland.lua` via `HYPRCURSOR_THEME` / `XCURSOR_THEME`)
- **Cursor (IDE)** — color theme: **Black Italic** ([jaakko.black](https://github.com/Jaakkko/vscode-black-theme))
- **adwaita-fonts**, **adwaita-icon-theme** (used by the tracked GTK/Qt settings)
- **noto-fonts**, **noto-fonts-cjk**, **noto-fonts-extra**, **noto-fonts-emoji** — the emoji package is separate; without it emoji fall back to Font Awesome's monochrome glyphs
- **ttf-firacode-nerd** — patched Fira Code with icon glyphs. Required by `kitty.conf` (`font_family FiraCode Nerd Font`) for powerline separators and icons (nvim-web-devicons, tmux). Plain `ttf-fira-code` alone is *not* enough — kitty falls back silently to a glyphless font if only that's installed.
  - **Known limitation — ligatures inside tmux:** FiraCode's ligatures (`->`, `-->`, `!=`, etc. rendered as single glyphs) don't shape inside tmux. tmux redraws the screen cell-by-cell, which breaks the contiguous character run kitty's shaper needs to substitute a ligature, so the raw ASCII is shown instead. This is not a missing-font or missing-glyph issue (icons and powerline separators still render fine in tmux) and there's no config fix — it's inherent to running a ligature-aware terminal through a multiplexer.
- **otf-font-awesome**
- **lsd** (fancy `ls`)
- **fastfetch** (system info at login / on demand; config in `fastfetch/`)

### Optional / extra
*Not required by this config’s keybinds or scripts; handy for a full desktop or other workflows.*

- **Android:** android-tools (adb, file transfer, debugging)
- **Bluetooth:** blueman, bluez, bluez-utils
- **Monitors / tuning:** btop, htop, nvtop, powertop
- **Network:** networkmanager, network-manager-applet, iwd (nm-applet is commented in config but useful for tray)
- **Audio:** pipewire, pipewire-alsa, pipewire-pulse, pavucontrol (optional GUI for audio volume control and device/routing management), **qpwgraph** (PipeWire graph GUI for audio routing)
- **Laptop:** thermald (thermal throttling)
- **Browsers / apps:** google-chrome, discord, spotify, mpv
- **Image viewer (XDG default):** sxiv — set as default for images in `mimeapps.list`; with the pacman hook and `kbuildsycoca6` at session start, Dolphin respects these defaults on Hyprland. Bundled key-handler: `Ctrl+x c` copies image data, `Ctrl+x f` copies paths (see [sxiv key-handler](#sxiv-key-handler))
- **Misc:** git, wget, tldr, man-pages, gdu
- **ASUS laptops:** asusctl, rog-control-center (keybinds for these are commented out in config)

---

## Hybrid GPU (Intel + NVIDIA PRIME)

> The current configuration is Intel-only and does not use NVIDIA, PRIME or CUDA. This section is retained as a reference for hybrid systems.

For hybrid Intel + NVIDIA systems, run the compositor and desktop on the Intel iGPU and use the NVIDIA dGPU only through `prime-run`; the dGPU stays idle until requested. Applicable to laptops and desktops with Intel + NVIDIA.

### 1. Pacman and drivers

- **Enable multilib** if needed for `lib32-nvidia-utils`: add the `[multilib]` block from [pacman/pacman.multilib.snippet](pacman/pacman.multilib.snippet) to `/etc/pacman.conf`, then `sudo pacman -Sy`.
- Install NVIDIA and Vulkan packages:
  ```bash
  sudo pacman -S nvidia-dkms nvidia-utils nvidia-settings nvidia-prime vulkan-intel vulkan-tools lib32-nvidia-utils
  ```

### 2. NVIDIA runtime power management

- Create `/etc/modprobe.d/nvidia-power.conf`:
  ```
  options nvidia NVreg_DynamicPowerManagement=0x02
  ```
- Rebuild initramfs: `sudo mkinitcpio -P`
- Enable and start: `sudo systemctl enable --now nvidia-powerd`

### 3. Hyprland (compositor on Intel)

On a hybrid system, set these environment variables in the compositor config so the desktop runs on the Intel GPU; Vulkan apps can still offload to NVIDIA when launched with `prime-run`. **Do not** set `__NV_PRIME_RENDER_OFFLOAD=1` globally, or the dGPU will stay active.

Key variables: `LIBVA_DRIVER_NAME=iHD`, `GBM_BACKEND=intel-drm`, `WLR_DRM_DEVICES` set to the Intel DRM device (check `ls /dev/dri/`), and optionally `__VK_LAYER_NV_optimus=NVIDIA_only` for offload.

### 4. Verify

- **Compositor on Intel:** `glxinfo | grep renderer` → expect Mesa Intel.
- **NVIDIA idle:** `nvidia-smi` → expect low power state (e.g. P8), no unwanted processes.
- **Runtime PM:** Check `power/control` and `power/runtime_status` under your NVIDIA PCI device (e.g. `/sys/bus/pci/devices/.../power/...`).

### 5. Launch apps on the dGPU

Use PRIME offload only when needed:

```bash
prime-run <app>
```

Examples: `prime-run steam`, `prime-run rpcs3`, `prime-run blender`.

### 6. Optional: RPCS3 and gamepad

- Install: `sudo pacman -S rpcs3`. Run with `prime-run rpcs3`. Install PS3 firmware via **File → Install Firmware** (download `PS3UPDAT.PUP` from Sony).
- In RPCS3: **PPU/SPU Decoder → LLVM**, **Renderer → Vulkan**, choose the NVIDIA device, **Shader Mode → Async**. Add games via **File → Add Games** (e.g. after extracting an ISO so the folder contains `PS3_GAME/` and `PS3_DISC.SFB`).
- Gamepad: install `jstest-gtk` and `game-devices-udev`, then **Pads → Configure Pads** (e.g. Handler **Evdev**, device `js0`), map to DualShock layout.

### 7. Debugging GPU usage

- See what’s using the dGPU: `nvidia-smi`; find processes: `sudo fuser -v /dev/nvidia*`.
- Monitor GPUs: **nvtop** (and optionally **qpwgraph** for PipeWire audio routing).

**Summary:** Compositor and desktop on Intel; video decode on Intel; games/Steam/RPCS3/Blender on NVIDIA via `prime-run`. dGPU stays in low power when not in use.

---

## Speech-to-Text, Text-to-Speech, and Ponti (local voice AI)

Lightweight, fully local voice stack for Hyprland: dictation (faster-whisper) → Kokoro TTS, plus **Ponti**, a voice-driven LLM assistant on top of `ollama` (gemma3:4b). Scripts live in `hypr/scripts/`.

> The AI stack and `ydotoold` are not installed on the current machine; the related keybindings and autostart entry are commented out in `hypr/hyprland.lua`.

The dGPU stays in low-power idle until a script needs it. `faster-whisper-server` and `ollama serve` are **lazy-loaded** on demand (with `prime-run`) and unloaded once the action completes — see [Lazy loading & dGPU power](#lazy-loading--dgpu-power) below.

### Keybindings (when enabled)

| Key | Script | Description |
|-----|--------|-------------|
| `Super+T` | `tts.sh` | Speak clipboard via Kokoro → mpv. Pressing again stops and restarts. |
| `Super+U` | `stt-toggle.sh` | **Dictation toggle.** 1st press: warm whisper + start recording (1s prep). 2nd press: stop, transcribe, type at cursor + clipboard, unload whisper. |
| `Super+A` | `ponti-ai-local.sh oneshot` | **Ponti — one-shot.** Voice question, single answer, no memory. Toggle: 1st press records, 2nd press transcribes → asks gemma3:4b → speaks reply, then unloads ollama + whisper. |
| `Super+Shift+A` | `ponti-ai-local.sh chat` | **Ponti — conversation.** Same toggle, but keeps chat history at `~/.local/state/ponti/conversation.json`. Auto-resets after 10 min idle. Say "bye ponti" / "end conversation" / "goodbye" to end and unload. |
| `Super+Ctrl+A` | `ponti-end.sh` | **Stop Ponti** manually — clear conversation, unload ollama + whisper. |

### Ponti modes & conversation state

- **oneshot** (`Super+A`) — every press is a fresh turn with no prior context. Use it for quick questions ("what's my battery", "what time is it in Lisbon"). After the reply, ollama is stopped so the dGPU can idle.
- **chat** (`Super+Shift+A`) — multi-turn. The full message history is persisted to `~/.local/state/ponti/conversation.json`. ollama is kept warm between turns so follow-ups are fast. The conversation auto-resets the next time you start chat after `$CHAT_IDLE_TIMEOUT` seconds of inactivity (default `600` = 10 min). To end deliberately, either say a farewell phrase or press `Super+Ctrl+A`.

The voice end-trigger is regex-matched (case-insensitive) against the transcript: phrases like *bye*, *goodbye*, *end conversation*, *stop ponti*, *exit*, *see you* (optionally followed by *ponti / chat / conversation / talking*). When detected, Ponti speaks a farewell, deletes the conversation file, and unloads both services.

#### Safe word

Ponti's persona is, deliberately, a lot. If you need her to drop the bit and just answer cleanly — formal tone, no sass, no flirting, no opinions — include the word **`penumbra`** anywhere in the prompt. That single response will be direct and professional; the next message without it snaps her back to full Ponti.

This is **orchestrator-level**, not a model instruction: `ponti-ai-local.sh` greps the user text and swaps the entire system prompt (`build_penumbra_prompt` instead of `build_ponti_prompt`). The 4B model never has to "decide" to drop persona, so it can't leak. Penumbra also force-triggers a SearXNG search (see below).

#### Text bypass (terminal / scripting)

You can invoke Ponti without speaking by passing text directly:

```bash
ponti-ai-local.sh oneshot --text "what's the latest python version"
ponti-ai-local.sh chat --text "remember I said the API key is on row 12"
ponti-ai-local.sh oneshot --text "explain CQRS" --no-tts   # print to stdout
ponti-ai-local.sh oneshot --text "look up rust 1.85" --no-tools  # skip search
```

Flags after the mode:
- `--text "..."` — skip mic + STT, treat the string as the user turn.
- `--no-tts` — print the reply to stdout instead of speaking it.
- `--no-tools` — disable SearXNG routing for this invocation (useful when offline or testing).

`tts.sh "any string"` also accepts a positional arg (already did) — clipboard is the fallback.

### System context — live pulse + fastfetch identity

Ponti's system prompt embeds two blocks:

**Live pulse** (`live_pulse()` in `ponti-ai-local.sh`) — read fresh on every invocation, right before the LLM call. The persona prompt tells the model this is **ground truth** ("NEVER invent or round numbers"), which prevents gemma3:4b from hallucinating temperatures:

- Power state (AC/battery) + battery %
- CPU package temperature (`sensors -u`, Package id 0)
- RAM used / total (`free -h`)
- Disk / usage (`df -h /`)
- Volume % (`wpctl`)
- Bluetooth on/off (`bluetoothctl show`)
- WiFi SSID (`nmcli`)
- Foreground window class (`hyprctl activewindow`)

Each call writes a one-line snapshot to `~/.local/state/ponti/pulse.log` for post-hoc verification (diff against the model's reply to detect hallucinated numbers).

**Fastfetch identity** — curated snapshot of static info via `fastfetch --logo none --pipe true -s <modules>`:

```
title:os:host:chassis:kernel:uptime:cpu:gpu:memory:swap:disk:battery:poweradapter:
display:de:wm:theme:icons:cursor:font:shell:terminal:locale:datetime:localip:wifi:sound
```

Tweak the `structure` variable in `ponti-ai-local.sh:system_context()` to add/remove modules — see `fastfetch --list-modules`. Avoid `weather` and `publicip` (they roundtrip the network on every press).

### Lazy loading & dGPU power (AC-aware)

On a hybrid Intel + NVIDIA system, the AI scripts offload to NVIDIA via `prime-run`. To keep the dGPU in low-power idle whenever possible:

| Service | When it starts | When it stops |
|---------|---------------|---------------|
| `faster-whisper-server` | When STT or Ponti is triggered, in parallel with recording so it warms up while you talk. | After transcription if on battery. **On AC, stays warm** (set `STT_KEEP_WHISPER=1` to force-keep on battery). |
| `ollama serve` | When Ponti is triggered. | After replying in oneshot mode if on battery. **On AC, stays warm**. In chat mode always stays loaded until farewell or `Super+Ctrl+A`. |
| `kokoro-tts` | Per-invocation under `prime-run`. | Exits with the script. |

`ai-services.sh::on_ac()` reads `/sys/class/power_supply/A*/online`; in `ponti-ai-local.sh` every `stop_*` call is wrapped as `maybe_stop_*` which short-circuits when plugged in. `ponti-end.sh` always force-stops regardless of AC (manual override).

### Kokoro TTS on the dGPU

`tts.sh` runs `kokoro-tts` under `prime-run` with `ONNX_PROVIDER=CUDAExecutionProvider`. Auto-falls back to CPU if the GPU run produces no audio. Force CPU manually:

```bash
KOKORO_PROVIDER=CPUExecutionProvider ~/.config/hypr/scripts/tts.sh "hello"
```

**Install (one-time)** — two steps; the second is non-obvious:

```bash
# 1) Rebuild the kokoro venv with onnxruntime-gpu
uv tool install --force --with onnxruntime-gpu kokoro-tts

# 2) Install CUDA 12 + cuDNN 9 wheels INTO the kokoro venv.
#    ORT 1.26 ships built against CUDA 12, but Arch's system CUDA is
#    13.x — `libcufft.so.11` and `libcudnn.so.9` are missing. The pip
#    wheels bundle the right versions inside the venv.
VIRTUAL_ENV=~/.local/share/uv/tools/kokoro-tts uv pip install \
  nvidia-cuda-runtime-cu12 nvidia-cudnn-cu12 nvidia-cufft-cu12 \
  nvidia-cublas-cu12 nvidia-curand-cu12 nvidia-cusparse-cu12 \
  nvidia-cusolver-cu12 nvidia-nvjitlink-cu12
```

`tts.sh` autodetects the bundled libs and prepends them to `LD_LIBRARY_PATH`. Total venv size ≈ 4.6 GB after this.

**Verification:** while a TTS call is running, `nvidia-smi` should show `kokoro-tts/bin/python` consuming ~600 MiB of dGPU memory. CPU usage drops from ~225% (forced CPU) to ~130% (GPU offload) for typical Ponti replies.

### Search via SearXNG (deterministic, no LLM routing)

When Ponti needs facts she can't reliably know (post-cutoff, time-sensitive, etc.), the orchestrator hits a **local SearXNG** instance and injects the top results into the user message before the LLM call. The model never decides whether to search; a deterministic regex tree in `ponti-ai-local.sh::should_search()` does. Decision tree, first match wins:

| # | Condition | Decision |
|---|-----------|----------|
| 1 | `--no-tools` flag / `NO_TOOLS=1` | NO |
| 2 | SearXNG unreachable | NO |
| 3 | `penumbra` in the user text (word-bounded) | YES (always when reachable) |
| 4 | Ponti-self / specs / mood (`your cpu`, `tell me about yourself`, `how are you`, etc.) | NO |
| 5 | Explicit override (`look up`, `search for`, `google`, `find out about`, `search:` prefix) | YES |
| 6 | Time-sensitive trigger (`today`, `latest`, `recent`, `weather`, `who won`, `news on`, `breaking`, `2025-2029`, etc.) | YES |
| 7 | Default | NO |

All decisions are logged to `~/.local/state/ponti/router.log` for tuning.

Search results are fetched via `hypr/scripts/tools/search.sh` (curl + jq on SearXNG's `format=json` endpoint, top 5 results, ~280-char snippets). They're injected into the user message as a `Search Results:` block; the Ponti persona has a closing rule telling the model to speak them as her own observations (no URLs, no "according to").

**Setup (one-time):**

```bash
# 1. Clone source
git clone --depth 1 https://github.com/searxng/searxng.git ~/.local/share/searxng/src

# 2. Make a Python 3.12 venv with uv
uv venv --python 3.12 ~/.local/share/searxng/venv

# 3. Install deps (then editable install — needs --no-build-isolation
#    because setup.py imports searx.version at build time)
cd ~/.local/share/searxng/src
VIRTUAL_ENV=~/.local/share/searxng/venv uv pip install -r requirements.txt
VIRTUAL_ENV=~/.local/share/searxng/venv uv pip install setuptools
VIRTUAL_ENV=~/.local/share/searxng/venv uv pip install --no-build-isolation -e .

# 4. Settings → ~/.config/searxng/settings.yml (loopback, JSON format, no rate limiter)
# 5. systemd user unit → ~/.config/systemd/user/searxng.service
systemctl --user daemon-reload
systemctl --user start searxng
# (use `enable --now` if you want autostart, otherwise start manually)

# 6. Smoke test
curl -sfG "http://127.0.0.1:8888/search" --data-urlencode "q=test" --data-urlencode "format=json" | jq '.results | length'
```

Both `settings.yml` and `searxng.service` are tracked in this repo at `searxng/settings.yml` and `systemd/user/searxng.service` (adjust paths to taste).

### Installation (Arch Linux)

1. **System packages**

   ```bash
   sudo pacman -S sox wl-clipboard ydotool mpv jq
   ```

2. **ydotool daemon** (required for typing at cursor)

   ydotool needs access to `/dev/uinput`. Add yourself to the `input` group and fix the ACL (brltty strips group access on Arch):

   ```bash
   sudo usermod -aG input $USER   # re-login after
   echo 'KERNEL=="uinput", RUN+="/usr/bin/setfacl -m g:input:rw /dev/%k"' | sudo tee /etc/udev/rules.d/99-uinput.rules
   sudo udevadm control --reload-rules && sudo udevadm trigger
   ```

   Start the daemon manually, or uncomment its autostart line in `hypr/hyprland.lua` (currently disabled because the AI stack is not installed):
   ```bash
   ydotoold &
   # hypr/hyprland.lua:
   -- hl.exec_cmd("ydotoold")
   ```

3. **Kokoro TTS**

   Kokoro requires Python <3.13. Arch ships Python 3.14+, so `pip install` won't work directly. Use **uv** instead — it's a fast Python package/tool manager (like pipx but also manages Python versions itself):

   ```bash
   sudo pacman -S uv              # install uv
   uv python install 3.12         # download an isolated Python 3.12
   uv tool install kokoro-tts --python 3.12   # installs kokoro-tts into its own venv
   ```

   `uv tool install` is equivalent to `pipx install` — it puts the `kokoro-tts` binary on your PATH without touching your system Python. The `--python 3.12` flag tells uv which Python version to use for the isolated environment.

   Then download the model files:

   ```bash
   mkdir -p ~/.local/share/kokoro-tts && cd ~/.local/share/kokoro-tts
   wget https://github.com/nazdridoy/kokoro-tts/releases/download/v1.0.0/kokoro-v1.0.onnx
   wget https://github.com/nazdridoy/kokoro-tts/releases/download/v1.0.0/voices-v1.0.bin
   ```

   The `tts.sh` script looks for models in `KOKORO_DIR` (default: `~/.local/share/kokoro-tts`), so no extra config needed.

4. **STT backend — faster-whisper** (x86 Linux with NVIDIA GPU)

   ```bash
   uv tool install faster-whisper-server
   ```

   **Fix missing pyproject.toml** (bug in the installed package — run once):
   ```bash
   echo -e '[project]\nversion = "0.0.0"' > ~/.local/share/uv/tools/faster-whisper-server/lib/python3.12/site-packages/pyproject.toml
   ```

   **CUDA 12 → 13 compatibility** (Arch ships CUDA 13, faster-whisper expects 12 — create symlinks once):
   ```bash
   sudo ln -s /opt/cuda/lib64/libcublas.so.13   /opt/cuda/lib64/libcublas.so.12
   sudo ln -s /opt/cuda/lib64/libcublasLt.so.13 /opt/cuda/lib64/libcublasLt.so.12
   sudo ln -s /opt/cuda/lib64/libcudart.so.13   /opt/cuda/lib64/libcudart.so.12
   sudo ldconfig
   ```

   The server is **lazy-loaded** by the scripts (see `ai-services.sh`); no autostart is needed. To run manually:
   ```bash
   LD_LIBRARY_PATH=/opt/cuda/lib64:$LD_LIBRARY_PATH prime-run faster-whisper-server --port 9001 Systran/faster-whisper-medium
   ```

   First run downloads the model (~1.5 GB for `medium`). For CPU-only (no NVIDIA), replace `prime-run` with `CUDA_VISIBLE_DEVICES=""`.

   **Apple Silicon alternative:** install `parakeet-mlx` so it's on `PATH`; scripts auto-detect it and skip the HTTP API.

5. **LLM backend — ollama + gemma3:4b** (required for Ponti)

   ```bash
   sudo pacman -S ollama       # or: yay -S ollama-cuda
   ollama pull gemma3:4b
   ```

   ollama is **lazy-started** as `prime-run ollama serve` by `ponti-ai-local.sh`. To run manually:
   ```bash
   prime-run ollama serve
   ```

   If you also want the systemd service to coexist, leave `ollama.service` disabled so the scripts own the lifecycle.

### Environment variables

| Variable | Default | Purpose |
|----------|---------|---------|
| `KOKORO_DIR` | `~/.local/share/kokoro-tts` | Directory with Kokoro model files |
| `KOKORO_VOICE` | `af_bella:40,af_nicole:60` | Kokoro voice name or blend (`name:weight,name:weight` — two voices max). See `kokoro-tts --help-voices`. |
| `KOKORO_SPEED` | `0.92` | Speech speed (1.0 = default). Slightly slow reads more sultry. |
| `KOKORO_LANG` | `en-us` | Kokoro language code. |
| `KOKORO_PROVIDER` | `CUDAExecutionProvider` | ONNX Runtime EP for Kokoro. Set to `CPUExecutionProvider` to force CPU. |
| `SEARXNG_URL` | `http://127.0.0.1:8888` | Local SearXNG base URL used by the search router and `tools/search.sh`. |
| `SEARCH_RESULTS` | `5` | Top-N results pulled per query by `tools/search.sh`. |
| `SEARCH_SNIPPET_LEN` | `280` | Per-result snippet length (chars) in the injected `Search Results:` block. |
| `WHISPER_PORT` | `9001` | Port faster-whisper-server listens on |
| `WHISPER_MODEL` | `Systran/faster-whisper-medium` | Model name passed to faster-whisper-server |
| `WHISPER_URL` | `http://127.0.0.1:$WHISPER_PORT` | Base URL for the STT service |
| `STT_NOTIFY` | `0` | Set to `1` for desktop notifications during single-shot STT |
| `STT_KEEP_WHISPER` | `0` | Set to `1` to skip unloading whisper after transcription |
| `OLLAMA_URL` | `http://127.0.0.1:11434` | ollama base URL |
| `OLLAMA_MODEL` | `gemma3:4b` | Model Ponti queries |
| `PONTI_STATE_DIR` | `~/.local/state/ponti` | Directory for the chat-mode conversation file |
| `CHAT_IDLE_TIMEOUT` | `600` | Seconds before a chat-mode session is auto-reset on next invocation |

### Scripts (`hypr/scripts/`)

| File | Purpose |
|------|---------|
| `ai-services.sh` | Shared lib: `start_/wait_/ensure_/stop_whisper` + same for ollama, plus `on_ac()` for AC detection. Sourced by the others. |
| `tts.sh` | Kokoro → mpv. Runs Kokoro on dGPU via `prime-run` + `ONNX_PROVIDER=CUDAExecutionProvider`, falls back to CPU on failure. |
| `stt.sh` | Single-shot dictation (fixed `RECORD_SECONDS`, default 10s). |
| `stt-push.sh` / `stt-stop.sh` / `stt-toggle.sh` | Push-to-talk dictation. `stt-push` warms whisper in parallel with recording. |
| `ponti-ai-local.sh [oneshot\|chat] [--text "..."] [--no-tts] [--no-tools]` | Voice agent. Live pulse + fastfetch system prompt, randomized endearments, orchestrator-level penumbra swap, deterministic SearXNG router. |
| `ponti-end.sh` | Manually end any Ponti session: clears conversation history, unloads whisper + ollama (force, regardless of AC). |
| `tools/search.sh` | SearXNG bridge — curl + jq, top-N results with snippets. Called by the router, never by the model. |

### Testing

```bash
# TTS:
~/.config/hypr/scripts/tts.sh "hello world"

# Dictation toggle:
~/.config/hypr/scripts/stt-toggle.sh   # press once, talk, press again

# Ponti one-shot (records, transcribes, asks gemma3:4b, speaks reply):
~/.config/hypr/scripts/ponti-ai-local.sh oneshot   # press once, talk, press again

# Ponti chat (same, but keeps history at ~/.local/state/ponti/conversation.json):
~/.config/hypr/scripts/ponti-ai-local.sh chat

# Text bypass (skip mic + STT entirely; useful for scripting):
~/.config/hypr/scripts/ponti-ai-local.sh oneshot --text "what's the cpu temp" --no-tts

# Search router log (after a few queries):
tail -f ~/.local/state/ponti/router.log

# Pulse verification (diff numbers against what the model said):
tail -f ~/.local/state/ponti/pulse.log
```

---

## buildPDF

The `hypr/scripts/buildPDF` script builds PDFs from Markdown (with Mermaid diagram support). In nvim, **`<leader>pd`** runs it on the current buffer and opens the PDF in Zathura. Setup is documented in a separate file: **[buildPDF.md](buildPDF.md)**.

---

## Claude Code Profiles

Context-based account switching so work (`~/indecimal`) and personal code never share a Claude session. Auth tokens, history, and project data are fully isolated per profile. Config in `zsh/claude-profiles.zsh`.

### One-time login (per install)

```bash
# Personal — run from anywhere outside ~/indecimal
claude-personal /login

# Work — run from inside ~/indecimal (or use the alias)
claude-work /login
```

### How it works

The `claude()` shell function checks `pwd` on every invocation and sets `CLAUDE_CONFIG_DIR` accordingly:

| cwd | Profile | Config dir |
|-----|---------|------------|
| `~/indecimal/**` | work | `~/.config/claude/work/` |
| anywhere else | personal | `~/.config/claude/personal/` |

The work profile prints a red **[WORK PROFILE]** warning to stderr before launching.

Use the aliases to force a profile regardless of directory:

```bash
claude-personal   # always personal
claude-work       # always work
```

### What git tracks

Only `settings.json` (theme, effort level, etc.) is committed per profile. Sessions, auth tokens, history, projects, cache, and plans are gitignored.

---

## tmux-file-picker

Fuzzy file and directory picker that pastes the selected path directly into the active tmux pane. Keybindings are in `tmux/tmux.conf`.

### Installation

```bash
curl -Lo ~/.local/bin/tmux-file-picker https://raw.githubusercontent.com/raine/tmux-file-picker/main/tmux-file-picker
chmod +x ~/.local/bin/tmux-file-picker
```

### Dependencies

- **fzf** — fuzzy finder (`sudo pacman -S fzf`)
- **fd** — fast file search, required by tmux-file-picker (`yay -S fd`)

### Keybindings (tmux)

| Binding | Action |
|---------|--------|
| `prefix + f` | Search all files in current directory |
| `prefix + Ctrl+g` | Git-tracked / modified files only |
| `prefix + Ctrl+r` | Directories only |

---

## sxiv key-handler

The tracked [`sxiv/exec/key-handler`](sxiv/exec/key-handler) runs after sxiv's `Ctrl+x` prefix:

| Binding | Action |
|---------|--------|
| `Ctrl+x` then `c` | Copy image data (converted to PNG when needed) |
| `Ctrl+x` then `f` | Copy absolute path(s) of current/marked image(s) |

Requires **wl-clipboard**; PNG conversion uses ImageMagick or ffmpeg. For nsxiv, symlink it to `~/.config/nsxiv/exec/key-handler`.
