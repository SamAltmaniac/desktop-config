# laptop: Mustafa's coding laptop (Dell Precision 5680, RTX 2000 Ada 8 GB).
# Check these against the laptop before the first switch; see README.md here.
# No passwords, keys or tokens in this repo.
rec {
  # Also the flake output's name: `nixos-rebuild switch --flake .#laptop`.
  hostName = "laptop";
  timeZone = "Australia/Sydney";

  user = {
    # Must be your login on the laptop, or the switch makes a second, empty
    # account.
    name = "eric";
    # Public keys allowed to SSH in as the user.
    sshKeys = [ ];
    # Only used if the account doesn't exist yet. Then run `passwd`.
    initialPassword = "changeme";
  };

  # Boot loader: keep the one the laptop already uses.
  # `grep -r boot.loader /etc/nixos/` shows it.
  #   loader        "systemd-boot" or "grub" (GRUB in EFI mode)
  #   efiMountPoint where the EFI partition is mounted: "/boot", or
  #                 "/boot/efi" on many older installs (`findmnt -n -o
  #                 TARGET -t vfat` prints it)
  boot = {
    loader = "systemd-boot";
    efiMountPoint = "/boot";
  };

  # The NixOS release this machine was FIRST installed with. Never raise
  # it: copy it from the laptop's
  # /etc/nixos/configuration.nix (`grep stateVersion /etc/nixos/*.nix`).
  stateVersion = "26.11";

  # PRIME offload: the Intel GPU drives the screen, the RTX 2000 Ada sleeps
  # until something asks for it (`nvidia-offload <program>`, or CUDA).
  # Check both with `lspci -D | grep -Ei 'vga|3d'` and convert the hex bus
  # numbers to decimal, e.g. 0000:01:00.0 -> "PCI:1:0:0".
  # These two are the usual values on Raptor Lake laptops.
  gpu = {
    intelBusId = "PCI:0:2:0";
    nvidiaBusId = "PCI:1:0:0";
  };

  # The 5680's webcam is an Intel IPU6 MIPI camera, which needs an extra
  # out-of-tree driver stack on Linux and has broken on NixOS upgrades
  # before. Off until you want to try it.
  webcam = false;

  # Options of this repo's desktop module; the table is in ../../README.md.
  desktop = {
    user = user.name;

    # Battery, Wi-Fi, volume and brightness in Xmobar.
    laptop = true;

    # 96 = no scaling. The 16" FHD+ panel (1920x1200) is fine at 96-120;
    # the OLED (3840x2400) wants 192.
    dpi = 96;

    # Xmobar's llm dot shows whether llama-server on llama answers, over
    # Tailscale (MagicDNS name "llama"). null hides it.
    remoteLlm = {
      name = "llama";
      url = "http://llama:8080";
    };

    # Canberra weather, the same station and feeds as llama.
    weather = {
      station = "94926"; # Canberra Airport
      forecastArea = "ACT_PT001";
      observations = "IDN60920";
      forecasts = "IDN11060";
      warnings = "IDZ00061.warnings_act";
      url = "https://www.bom.gov.au/places/act/canberra/forecast/";
    };
  };
}
