# elish-omarchy

Running **Arch Linux ARM (`linux-elish 7.3.8`) + Omarchy `v4.6.3` (Hyprland + Quickshell) + Folio** on the **Xiaomi Pad 5 Pro (`elish`, SM8250 / Snapdragon 870)**.

This repository documents the full setup, configuration files, and real-hardware fixes discovered while bringing up Omarchy on `elish`. No proprietary firmware, passwords, or private keys are included.

## Tested Hardware & Stack

| Component | Verified Status |
| --- | --- |
| Device | Xiaomi Pad 5 Pro (`M2105K81AC`, `elish`, CSOT `1600x2560 @ 120Hz`, 128GB CN) |
| Base OS | [Magma-71453/xiaomi-mipad5pro-archlinuxarm](https://github.com/Magma-71453/xiaomi-mipad5pro-archlinuxarm) (`drzee` aarch64 repos, `linux-elish 7.3.8`) |
| Desktop | [basecamp/omarchy](https://github.com/basecamp/omarchy) `v4.6.3` (`Hyprland 0.57.2` + `Quickshell 0.3.2`) |
| File Manager | [omacom/folio](https://github.com/omacom/folio) (built natively on `aarch64` with CMake + Ninja) |
| Login / Lock | `sddm` autologin into Hyprland → immediate Omarchy Quickshell lock screen |
| Fingerprint | **Goodix GF3626** (`sm8250-xiaomi-elish-csot.dtb` + `gfenu.*` TA) — enrolled & working |
| Bluetooth | QCA6390 + persistent `bt-agent.service` — verified pairing & reconnect |
| Pogo Keyboard | Xiaomi Pad Keyboard (`3206:3ffc` on `a800000.usb`) — delayed `dwc3` rebind after resume |
| Chinese IME | `fcitx5` + `fcitx5-chinese-addons` (`pinyin`, `Theme=omarchy`, left `Shift` toggle) |
| CLI | `mise` (`linux-arm64`), `ghostty`, `lazygit`, `evince`, `xournalpp`, `agy` |

## Key Findings & Fixes (Upstream-Relevant)

1. **HyperOS / Android 13 ABL requires `fastboot erase dtbo_b`** before booting `u-boot.img` from `boot_b`, otherwise the device drops back to fastboot with `slot-retry-count:b` decremented.
2. **`pipewire-1.6.12.tar.gz` volatile GitLab tarball hash**: `packages/local/pipewire-pulse/PKGBUILD` failed sha256 verification in CI due to dynamic GitLab archive headers (workaround: `SKIP` or switch to `fetch_git_archive`).
3. **CI `boot-stage.commit` reuse**: `.github/workflows/build-full-image.yml` rejects reusing a valid `boot-stage` artifact when only rootfs/package files changed, even though `u-boot.inputs` and `elish-patchset` digests are still checked.
4. **Goodix GF3626 fingerprint bring-up**: Units with a Goodix sensor return `FPC TA error: route=10 command=0 status=0x8cf1c289` on the default `-fpc.dtb`. Switching systemd-boot to `/dtbs/qcom/sm8250-xiaomi-elish-csot.dtb` and extracting `gfenu.*` / `fpcenu.*` read-only from `modem_a` (`scripts/extract-fp-firmware.sh`) makes `Goodix QSEE match-on-chip sensor` work cleanly.
5. **Omarchy Quickshell lock screen PAM**: Requires `/etc/pam.d/omarchy-lock-password` and `/etc/pam.d/omarchy-lock-fingerprint` (provided in `system/pam.d/`).
6. **Omarchy `logout` / `reboot` / `shutdown`**:
   - Add `system/polkit-1/rules.d/49-elish-power.rules` so `wheel` can power off/reboot without interactive polkit prompts (`CanPowerOff` / `CanReboot` → `yes`).
   - In `/usr/share/omarchy/bin/omarchy-system`, change `logout)` to `uwsm stop 2>/dev/null || hyprctl dispatch exit` when not running under `uwsm`.
7. **SDDM black screen (`exit 127`)**: `sddm-greeter` requires `qt5-declarative` (and `qt5-quickcontrols2`). For autologin straight into the Omarchy lock screen, use `configs/sddm/10-elish.conf` + `configs/hypr/autostart.lua`. If `gnome-keyring` (`gcr-prompter`) prompts after unlocking, leave the keyring password blank or reset `~/.local/share/keyrings/`.
8. **Bluetooth pairing fails (`No agent available for request type 2`)**: Install `bluez-tools` and enable `system/systemd/system/bt-agent.service` (`bt-agent -c NoInputNoOutput`).
9. **Xiaomi Pad Keyboard (`3206:3ffc`) after suspend**: Running `unbind/bind` inside `systemd-sleep post` happens before Hyprland/user.slice thaws, so Hyprland misses the hotplug event. Scheduling `elish-rebind-keyboard` via `systemd-run --no-block --on-active=3s` ensures `xiaomi-pad-keyboard` registers back into Hyprland.
10. **Hide internal UFS partitions from file managers**: Scope `UDISKS_IGNORE=1` strictly to `DEVPATH=="*/1d84000.ufshc/*"` (`system/udev/rules.d/99-elish-hide-partitions.rules`) so external USB drives continue to appear normally.

## Warnings

- **Do NOT install `archlinuxarm-keyring`** on a `drzee` rootfs.
- **Do NOT run `omarchy update` directly** on this overlaid setup — use `sudo pacman -Syu` for packages, and update `/usr/share/omarchy` separately while preserving `~/.config/hypr/*.lua`.
- **Do NOT touch `/dev/sda1`–`/dev/sda34` or `sdb`–`sdf`** (Qualcomm boot, calibration, and firmware partitions).
- **USB-C display output**: `elish` hardware does not support DisplayPort Alt Mode over USB-C.

## Repository Layout

- `configs/hypr/` — Omarchy Quattro Lua overrides (`monitors.lua`, `input.lua`, `bindings.lua`, `autostart.lua`)
- `configs/fcitx5/` — Pinyin IME profile, left-`Shift` trigger, `omarchy` theme
- `configs/sddm/` — SDDM autologin config into `hyprland`
- `system/pam.d/` — Password & fingerprint PAM configs for Omarchy lock screen
- `system/polkit-1/rules.d/` — Power off / reboot / suspend polkit rule for `wheel`
- `system/udev/rules.d/` — Internal UFS hide rule & keyboard autosuspend disable rule
- `system/systemd/` — `bt-agent.service` and delayed `elish-keyboard-resume` sleep hook
- `scripts/` — `elish-power-button`, `elish-rebind-keyboard`, `extract-fp-firmware.sh`
- `NOTES.md` — Detailed Chinese bring-up & troubleshooting log

## Credits

- [Magma-71453/xiaomi-mipad5pro-archlinuxarm](https://github.com/Magma-71453/xiaomi-mipad5pro-archlinuxarm)
- [basecamp/omarchy](https://github.com/basecamp/omarchy) & [omacom/folio](https://github.com/omacom/folio)
- [amazingfate/armbian-xiaomi-elish](https://github.com/amazingfate/armbian-xiaomi-elish)
- [omamobile/omamobile](https://github.com/omamobile/omamobile)
