# laptop: Dell Precision 5680

13th-gen Intel H, RTX 2000 Ada 8 GB, 32 GB. This builds the whole system from
desktop-config: the desktop, the agent CLIs, and the laptop parts (Wi-Fi,
sound, brightness keys, lid and screen lock, external monitors, battery).

The Intel GPU drives the screen and the RTX card sleeps until something uses
it. Run one program on it with `nvidia-offload <program>`; CUDA programs wake
it by themselves.

## Switch the existing install

Nothing is wiped: partitions, files, home folder and password stay as they
are. Commands are for fish, run on the laptop.

1. **Get the repo and the current disk layout.**

   ```fish
   git clone https://github.com/SamAltmaniac/desktop-config ~/desktop-config
   cd ~/desktop-config
   cp /etc/nixos/hardware-configuration.nix hosts/laptop/
   git add hosts/laptop/hardware-configuration.nix
   ```

   The file holds partition UUIDs, nothing secret, so commit it.

2. **Check `hosts/laptop/settings.nix` against the laptop.**

   ```fish
   whoami                                             # user.name
   grep -rhE 'boot.loader|stateVersion' /etc/nixos/   # boot.loader, stateVersion
   findmnt -n -o TARGET -t vfat                       # boot.efiMountPoint
   lspci -D | grep -Ei 'vga|3d'                       # gpu bus IDs
   xrandr | grep '*'                                  # screen size, for dpi
   ```

   - `boot.loader`: `"grub"` if the output has `grub.enable = true`,
     otherwise `"systemd-boot"`.
   - `stateVersion`: copy the exact string. Don't raise it.
   - `gpu`: lspci prints hex (`0000:01:00.0`), the setting wants decimal
     (`PCI:1:0:0`).
   - `dpi`: 96 to 120 for the 1920x1200 panel, 192 for the 3840x2400 OLED.

3. **Build, then switch at the next boot.** `build` checks everything without
   touching the running system. The numtide cache options save compiling goose
   this first time.

   ```fish
   sudo nixos-rebuild build --flake .#laptop \
     --option experimental-features 'nix-command flakes' \
     --option extra-substituters https://cache.numtide.com \
     --option extra-trusted-public-keys niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=
   sudo nixos-rebuild boot --flake .#laptop --option experimental-features 'nix-command flakes'
   reboot
   ```

   If anything is wrong afterwards, pick the previous generation in the boot
   menu.

4. **Once:** `sudo tailscale up`, so the bar can reach llama. Wi-Fi is
   `nmtui`, or click it in the bar.

After that, `sudo nixos-rebuild switch --flake ~/desktop-config#laptop`.
Dell BIOS and firmware updates: `fwupdmgr refresh; and fwupdmgr update`.

## Known gaps

- **Webcam:** an Intel IPU6 camera that needs an extra driver stack and is
  unreliable on Linux. `webcam = true` in settings tries it.
- **Fingerprint reader:** not set up.
