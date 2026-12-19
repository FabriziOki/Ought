# Ought

A Quickshell bar for Hyprland with popups for music, sound, network, Bluetooth and battery, plus a built-in OSD and notifications.

Personal project, built to be what I need for a smooth tiling WM workflow. If you find it useful or want to adapt it to your setup, feel free. The original idea came from [this repo](https://github.com/agryphus/nixrice).

![Bar](screenshots/bar.png)

## Screenshots

<table>
  <tr>
    <td align="center"><img src="screenshots/music.png" width="420" alt="Music player"><br><sub>Music</sub></td>
    <td align="center"><img src="screenshots/sound.png" width="340" alt="Volume and output"><br><sub>Sound</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="screenshots/wifi.png" width="300" alt="Wi-Fi networks"><br><sub>Wi-Fi</sub></td>
    <td align="center"><img src="screenshots/bluetooth.png" width="320" alt="Bluetooth devices"><br><sub>Bluetooth</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="screenshots/battery.png" width="340" alt="Battery and power profiles"><br><sub>Battery</sub></td>
    <td align="center">
      <img src="screenshots/osd.png" width="360" alt="Volume OSD"><br><sub>OSD</sub><br><br>
      <img src="screenshots/toast.png" width="360" alt="Notification toast"><br><sub>Notifications</sub>
    </td>
  </tr>
</table>

## Requirements

- [Quickshell](https://quickshell.outfoxxed.me) 0.3.2 or newer (`quickshell-git` on Arch) and [Hyprland](https://hyprland.org)
- [Gruvbox-Plus-Dark](https://github.com/SylEleuth/gruvbox-plus-icon-pack) icon theme in `~/.local/share/icons/` (without it the icons are blank)
- [JetBrainsMono Nerd Font](https://www.nerdfonts.com)
- PipeWire (`wpctl`), NetworkManager, BlueZ, UPower and `power-profiles-daemon`
- Optional: [cava](https://github.com/karlstav/cava) for the music visualizer

## Installation

```bash
git clone https://github.com/FabriziOki/ought.git ~/.config/quickshell/ought
qs -c ought
```

> If `~/.config/quickshell/shell.qml` already exists, Quickshell ignores named configs. Move it into its own folder, or use `qs -p ~/.config/quickshell/ought` instead of `-c ought`.

Start it with Hyprland:

```
exec-once = qs -c ought
```

The OSD and brightness need these binds in `hyprland.conf`:

```
bindel = , XF86AudioRaiseVolume, exec, wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 2%+
bindel = , XF86AudioLowerVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%-
bindl  = , XF86AudioMute, exec, wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
bindl  = , XF86AudioMicMute, exec, wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
bindel = , XF86MonBrightnessDown, exec, qs -c ought ipc call brightness down
bindel = , XF86MonBrightnessUp, exec, qs -c ought ipc call brightness up
bindn  = , caps_lock, exec, qs -c ought ipc call osd capsLock
bind   = SUPER, O, exec, qs -c ought ipc call bar toggleVis   # show/hide the bar
```

> Designed and tested for Hyprland. Behavior on other window managers is unknown.

## Structure

```
ought/
├── shell.qml                # entry point
├── Theme.qml                # colors, fonts, sizes
├── NotificationManager.qml  # notification server and toasts
└── bar/
    ├── Bar.qml
    ├── components/          # shared UI pieces and shaders
    └── blocks/              # one folder per widget
```

## License

[MIT](LICENSE)
