# desktop-config

An XMonad desktop for NixOS, in the [LaserWave](https://github.com/Jaredk3nt/laserwave) colour scheme with Iosevka Nerd Font: Xmobar, Rofi, Ghostty, Firefox, Brave, Thunar, VLC, Zathura (MuPDF PDF backend, the default PDF viewer), Emacs, Neovim, Zed (command `zeditor`), the Yazi file manager (run `y` in fish; it leaves you in the directory you quit in), and fish as the login shell. It also installs coding-agent CLIs (goose, crush, Antigravity, Grok, Claude Code, OpenCode 2 and Mistral Vibe).

It is imported as one NixOS module. [llama-box](https://github.com/SamAltmaniac/llama-box) uses it for `llama`; the laptop is built from here (see [Machines](#machines)). Its history up to the split is kept here.

## Use it

```nix
# flake.nix
inputs.desktop-config.url = "github:SamAltmaniac/desktop-config";

# in a host's modules
imports = [ inputs.desktop-config.nixosModules.default ];
desktop.user = "eric";
```

| Option | Default | What |
|---|---|---|
| `desktop.user` | required | whose login shell and `~/.config` it manages |
| `desktop.laptop` | `false` | battery, Wi-Fi, volume and brightness in Xmobar |
| `desktop.dpi` | `96` | scales X and the bar |
| `desktop.llm.port` | `null` | port of a llama-server on this host, for the llm dot |
| `desktop.remoteLlm` | `null` | `{ name, url }` of another host's llama-server to show instead |
| `desktop.sataDrives` | `[ ]` | `{ name, id }` per drive, for the storage section |
| `desktop.weather` | `null` | Bureau of Meteorology station, area and feeds |
| `desktop.agents` | `[ "goose-cli" "crush" "antigravity-cli" "grok" "claude-code" "opencode2" "mistral-vibe" ]` | coding-agent CLIs to install, see [Coding agents](#coding-agents) |

The GPU section appears by itself where the NVIDIA driver is in use. In llama-box these values come from its `settings.nix` files.

## Machines

Machines built straight from this repo:

| Host | Machine | Build |
|---|---|---|
| `laptop` | Dell Precision 5680, RTX 2000 Ada 8 GB ([setup](hosts/laptop/README.md)) | `sudo nixos-rebuild switch --flake .#laptop` |

`llama` stays in llama-box, with its model servers.

## Change it

Edit, commit and push here, then in the llama-box checkout:

```fish
nix flake update desktop-config
sudo nixos-rebuild switch --flake .#llama   # or .#laptop
```

To try a change before pushing it, build against a local checkout:

```fish
sudo nixos-rebuild test --flake .#llama --override-input desktop-config path:$HOME/desktop-config
```

## Files

| File | What |
|---|---|
| `xmonad.hs` | window manager; NixOS compiles it at build time, so there's no `~/.xmonad` |
| `default.nix` | the options, packages, fonts, the generated Xmobar config and its status scripts, and the links into `~/.config` |
| `agents.nix` | the coding-agent CLIs and numtide's binary cache |
| `hosts/laptop/` | the Precision 5680: hardware, network, power, and its `settings.nix` |
| `xmobar-weather.py` | the weather section |
| `ghostty.conf` | terminal (`~/.config/ghostty/config`) |
| `rofi.rasi` | launcher (`~/.config/rofi/config.rasi`) |
| `zathurarc` | PDF viewer (`~/.config/zathura/zathurarc`). Pages are recoloured dark; `Ctrl+r` toggles back to the original look. |

The files in `~/.config` are read-only links into the Nix store, recreated on every switch. **Edit the files in the repo, not in `~/.config`.**

## Keys

Super = the Windows key.

| Keys | Action |
|---|---|
| `Super+Enter` | Ghostty |
| `Super+p` / `Super+Shift+p` | Rofi apps / run a command |
| `Super+Tab` | Rofi window switcher |
| `Super+f` | Firefox |
| `Super+Shift+Enter` | swap focused window into master |
| `Super+Space` | next layout (Tall → Wide → Full) |
| `Super+j` / `k`, `Super+Shift+j` / `k` | focus / move windows |
| `Super+h` / `l` | shrink / grow master |
| `Super+1..9`, `Super+Shift+1..9` | go to / send to workspace |
| `Super+b` | hide / show the bar |
| `Super+Shift+c` | close window |
| `Super+q` | restart xmonad into the latest build (after `nixos-rebuild switch`) |
| `Super+Shift+q` | log out |

## Bar

The bar shows workspaces, layout and window title on the left. On the right it shows llama-server status (● running / ○ stopped), storage link health, each card's utilisation and VRAM, CPU, memory, Canberra weather, and the date, with a `|` between sections.

Storage link health reads like `chipset 8.0 GT/s x4  sata ● ● ● ●` and refreshes every minute. The first part is the CPU-to-chipset PCIe link that carries all four SATA ports; it turns red if it is not at 8 GT/s (Gen3), for example after a BIOS reset undoes the forced Gen3 setting, which cuts the model array to about a third of its speed. Then there is one dot per SATA drive, in the order of `desktop.sataDrives` (840, 850, 860, 870), found by model in `/dev/disk/by-id` so the order never depends on `sdX` letters. A mint ● is a drive linked at 6.0 Gbps and in sync in the md array. A red ● is a drive that is there but on a slower link or not in an assembled array, and a red ○ is a drive that isn't detected. Any drive that isn't mint is also named after the dots with the reason: `840 3.0G` (slow link), `840 down` (link down), `840 raid` (not in the array) or `840 off` (missing). For example, `sata ● ○ ● ●  850 off`.

Weather reads like `󰖕 21° 12/27 󰖗 0.4mm 30%  ⚠ Severe Thunderstorm +1`: today's forecast icon, the latest temperature at Canberra Airport, today's forecast min/max, rain since 9 am, today's chance of rain, then any current ACT warnings in red (the first one named, `+N` for the rest). Clicking it opens BOM's Canberra forecast page. It comes from the Bureau of Meteorology's anonymous FTP feeds (observations IDN60920, précis forecasts IDN11060, ACT warnings IDZ00061), not BOM's JSON app API, which started refusing scripts in December 2026. The bar checks every minute, but each file is only downloaded when the cached copy is older than 10 minutes (observations, warnings) or an hour (forecast), and a failed download waits 5 minutes before retrying. Offline it keeps showing the last data, greyed with a `?` after two hours, or `wx offline` if it has never downloaded anything. The cache is in `~/.cache/xmobar-weather/`. Station, forecast area and feeds are in `desktop.weather`; set it to `null` to hide the weather.

## Coding agents

`desktop.agents` lists the agent CLIs to install from [numtide/llm-agents.nix](https://numtide.github.io/llm-agents.nix/), by the package names on that page. The default is `goose-cli` (command `goose`), `crush`, `antigravity-cli` (command `agy`), `grok` (Grok Build, which also installs `agent` and `cursor-agent`), `claude-code` (command `claude`), `opencode2` (OpenCode 2) and `mistral-vibe` (command `vibe`). To add one everywhere, add its name to the default in `agents.nix`; setting `desktop.agents` on a host replaces the list there.

They come prebuilt from numtide's binary cache, which `agents.nix` adds to `nix.settings`. That only takes effect after a switch, so on a machine that has never used the cache, pass it by hand the first time, or goose (Rust) compiles locally:

```fish
sudo nixos-rebuild switch --flake .#llama \
  --option extra-substituters https://cache.numtide.com \
  --option extra-trusted-public-keys niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=
```

Update the agents, without touching the desktop, from the llama-box checkout:

```fish
nix flake update desktop-config/llm-agents
```

## After a rebuild

- **xmonad.hs:** press `Super+q`.
- **Xmobar:** `Super+q` also restarts the bar.
- **Ghostty or Rofi:** open a new window; they read their config at start.
- **Fonts:** log out and back in.
- **Login shell (fish):** takes effect at your next login.
- **Yazi `y` function:** open a new fish shell (or run `exec fish`).
