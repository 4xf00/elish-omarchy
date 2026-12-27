# Xiaomi Pad 5 Pro (`elish`) — Arch Linux ARM + Omarchy 调试笔记

更新时间：2026-12-27

## 1. 硬件与分区布局
- **机型 / 代号**：`M2105K81AC` / `elish`（Xiaomi Pad 5 Pro，Snapdragon 870 / `sm8250`，128GB CN 版）
- **屏幕面板**：**CSOT**（`xiaomi,elish-csot-nt36523` / `novatek,nt36523`，`1600x2560 @ 120Hz`）
- **Bootloader**：已解锁，当前活动槽位 `_b`（`_a` 保留原厂 Android `boot_a` / `dtbo_a` 作为退路）
- **关键坑点**：在 HyperOS / Android 13 固件上，刷入 `boot_b` 前必须执行 `fastboot erase dtbo_b`
- **UFS 分区表（`/dev/sda`，4096B 逻辑扇区）**：
  - `1~33`：高通/Android 底层与校准分区（**勿删、勿格式化、勿挂载**）
  - `34`：`userdata`（缩小至 `1.00 GiB`）
  - `35`：`esp`（`512 MiB` FAT32，`boot, esp`，挂载于 `/boot`）
  - `36`：`linux`（`105 GiB` F2FS，挂载于 `/`）

## 2. 系统与镜像来源
- **底包仓库**：`Magma-71453/xiaomi-mipad5pro-archlinuxarm`
- **个人 Fork**：`4xf00/xiaomi-mipad5pro-archlinuxarm`
  - 修复了 `packages/local/pipewire-pulse/PKGBUILD` 中 GitLab 动态 `pipewire-1.6.12.tar.gz` 的 volatile sha256（改为 `SKIP`）
  - 放宽了 `.github/workflows/build-full-image.yml` 中 `boot-stage.commit` 一致性检查，允许在仅改 rootfs/pkg 时复用 boot artifact
- **GitHub Actions 构建**：
  - Boot 阶段成功 run：`51976163813`
  - Full image 成功 run：`51982879265`（`elish-flashable-boot-20261226` + `elish-flashable-rootfs-20261226`）
  - 大文件下载提示：`gh run download` 单线程极慢（~0.5 MB/s），改用直链 16 线程 Range 下载可达 ~14 MB/s
- **当前运行系统**：
  - `Arch Linux rolling (aarch64)`（`drzee` 源：`[elish]`、`[core]`、`[extra]`、`[forge]`）
  - 内核：`Linux elish 7.3.8`
  - **切勿混用**官方 `archlinuxarm-keyring`，也**不建议直接运行** `omarchy update`；日常更新用 `sudo pacman -Syu`

## 3. SSH 与账号配置
- **本机 `~/.ssh/config` 别名**：
  - `ssh elish-arch` → `elish@<tablet-ip>`（Wi-Fi，密钥 `~/.ssh/id_ed25519_elish`）
  - `ssh elish` / `ssh elish-wifi` 为之前 Armbian 阶段的别名（需要时可清理）
- **权限**：
  - 用户 `elish` 已修改默认密码
  - 已配置 `sudo` 免密：`/etc/sudoers.d/elish-nopasswd`
  - 账户若因输错密码被锁，可用 `sudo faillock --user elish --reset` 解锁

## 4. Omarchy 桌面配置
- **当前版本**：官方 `basecamp/omarchy v4.6.3`（commit `470ba00c`；仓库内静态 `/usr/share/omarchy/version` 仍显示 `4.0.0.alpha`）
  - 旧版备份：`/usr/share/omarchy.bak`
- **登录会话**：`SDDM`（`/etc/sddm.conf.d/10-elish.conf`，`DisplayServer=x11`，`maya` 主题，已装 `qt5-declarative`/`qt5-quickcontrols2`，`/usr/share/sddm/scripts/Xsetup` 设 `right` 横屏）默认登录 `hyprland`；已卸载 `gdm`、`gnome-shell`、`mutter`、`ibus` 及 23 个多余 GNOME 应用
- **个人配置文件**（升级 `/usr/share/omarchy` 时保留）：
  - `~/.config/hypr/monitors.lua`：`DSI-1, 1600x2560@120, scale=1.6, transform=3`（`right` 横屏），`GDK_SCALE=2`，`fcitx5` 环境变量
  - `~/.config/hypr/input.lua`：`touchdevice = { transform = 3, output = "DSI-1" }`
  - `~/.config/hypr/bindings.lua`：电源键自定义绑定
- **中文与输入法**：已装 `noto-fonts-cjk`、`ttf-jetbrains-mono-nerd`、`fcitx5`、`fcitx5-chinese-addons`、`fcitx5-gtk`、`fcitx5-qt`
- **CLI 工具**：已装 `mise`（`linux-arm64`），`~/.local/bin` 已加入 `~/.bashrc` 的 `PATH`，`agy` CLI（`1.6.4`）可用
- **常用快捷键**：
  - `Super + Ctrl + X`：打开 `Agents` 面板（`omarchy.agents`）
  - `Super + Shift + Ctrl + A`：打开 `omarchy-agent --pick`
  - `Super + \``：Toggle scratchpad（如需可改为 Agent）

## 5. 已完成的专项修复
1. **Omarchy 锁屏**：
   - 原因：缺少 `/etc/pam.d/omarchy-lock-password`，导致 `passwordPam: false`
   - 修复：写入原版 PAM 配置，已验证 `omarchy-shell lock status` 返回 `"passwordPam": true`
2. **屏保（Screensaver）**：
   - 原因：`omarchy-launch-screensaver` 依赖 `ttfx`，上游无 `aarch64` 预编译包，默认跳过
3. **电源键**：
   - 脚本：`/usr/local/bin/elish-power-button`（绑定于 `~/.config/hypr/bindings.lua` 的 `XF86PowerOff`）
   - 当前方案：**短按**（`< 0.6s`）直接锁屏（`omarchy-system-lock`）；**长按**（`≥ 0.6s`）弹出电源菜单（`omarchy-menu toggle system`）
   - 注：曾测试过短按 `lock + suspend`，因唤醒时上报 `XF86PowerOff` 导致二次误睡，已按偏好改为短按仅锁屏
4. **电源菜单（Logout / Reboot / Shutdown）**：
   - 已添加 `/etc/polkit-1/rules.d/49-elish-power.rules`（允许 `wheel` 组免密关机/重启/睡眠，`CanPowerOff`/`CanReboot` 已变为 `yes`）
   - 已修补 `/usr/share/omarchy/bin/omarchy-system`：`logout` 改为 `uwsm stop 2>/dev/null || hyprctl dispatch exit`
5. **蓝牙配对**：
   - 原因：缺少 BlueZ 配对认证代理（`No agent available for request type 2`）
   - 修复：安装 `bluez-tools`，启用开机自启常驻服务 `/etc/systemd/system/bt-agent.service`（`bt-agent -c NoInputNoOutput`）
   - `Logitech Pebble`（`<bt-mac>`）已配对连接
6. **原厂磁吸键盘（`3206:3ffc`，`a800000.usb`）唤醒失联**：
   - `/etc/udev/rules.d/99-elish-keyboard.rules`：禁用 USB 自动休眠（`power/control="on"`）
   - `/usr/local/bin/elish-rebind-keyboard`：对 `a800000.usb` 执行 `dwc3` `unbind` → `bind`
   - `/usr/lib/systemd/system-sleep/elish-keyboard-resume`：唤醒时 `systemd-run --no-block --on-active=3s` 延迟触发重绑，确保 Hyprland 解冻后正确注册 `xiaomi-pad-keyboard`
   - 待调优：如确认可用，可将延迟从 `3s + 1s` 缩短到 `1s + 0.3s`

7. **指纹识别（Goodix GF3626）**：
   - 本机实际指纹传感器为 **Goodix GF3626**（非 FPC；FPC 路径报 `0x8cf1c289`）
   - 已从 `modem_a`（`/dev/sde5`，只读）提取 `fpcenu.*` 与 `gfenu.*` 全部 18 个固件至 `/usr/lib/firmware/`（`0644`）
   - 已新增启动项 `/boot/loader/entries/arch-elish-csot-goodix.conf`（指向 `sm8250-xiaomi-elish-csot.dtb`）并设为默认（原 FPC 启动项保留，`/boot/loader/loader.conf.fpc-bak` 备份）
   - 已创建 `/etc/pam.d/omarchy-lock-fingerprint`
   - 已验证 `qsee-supplicant`、`qsee-app-loader@gfenu` `active`，`elish` 已录入 `right-index-finger`
8. **SDDM 自动登录直进 Omarchy 锁屏**：
   - `/etc/sddm.conf.d/10-elish.conf` 已开启 `[Autologin]`（`User=elish`、`Session=hyprland`、`Relogin=false`）
   - `~/.config/hypr/autostart.lua` 启动 `0.8s` 后自动调用 `omarchy-system-lock`
   - 已备份并重置 `~/.local/share/keyrings/`（旧备份在 `~/.local/share/keyrings.bak/`），消除自动登录后 `gcr-prompter` 二次弹窗

## 6. 待办 / 下次继续确认
- [ ] 重启后验证电源菜单的 Logout / Reboot / Shutdown 是否完全生效
- [ ] 验证并按需缩短磁吸键盘唤醒重绑延迟
- [ ] 视情况清理电脑本机 `<workspace>/xiaomi-mipad5pro-archlinuxarm/output/`（约 `11G` 刷机镜像）
- [ ] 如需将 `Super + \`` 改为呼出 Agent 面板，修改 `~/.config/hypr/bindings.lua`
- [ ] 确认新版 `v4.6.3` 稳定后，可删除平板上的 `/usr/share/omarchy.bak`
