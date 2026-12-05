# led-wayland

Turns on the backlight of keyboards that wire it to the Scroll Lock LED, on Wayland desktops.

On X11 you could run `xset led 3` and be done. Wayland has no equivalent, and the compositor resets the keyboard LEDs every time Caps Lock or Num Lock changes. led-wayland runs as a small systemd service that writes to `/sys/class/leds/*::scrolllock/brightness` and puts the LED back within 0.2 seconds of the compositor turning it off.

This is Raffxzr's fork of [alejrot/led-wayland](https://github.com/alejrot/led-wayland). Changes from upstream:

- The loop no longer starts a `sleep` process five times a second, and it only writes to an LED when the value is wrong.
- Toggling goes through systemd, so there is no PID file to go stale, and it takes effect immediately.
- The service runs at idle priority inside a systemd sandbox, and its unit no longer has an ordering cycle.
- The passwordless sudo rule covers only `switching.sh`, and it is checked with `visudo` before it is installed.
- Keyboards plugged in after boot are picked up without a restart.

## Requirements

- Linux with systemd
- bash 4.1 or newer
- A keyboard whose backlight shows up as a `::scrolllock` LED. Check with:

```bash
ls /sys/class/leds/ | grep scrolllock
```

If that prints nothing, your keyboard uses a different LED and this service will not help.

## Install

```bash
git clone https://github.com/Raffxzr/led-wayland.git
cd led-wayland
sudo ./install.sh
```

Run it with `sudo` from your normal account, not from a root shell. The installer uses `$SUDO_USER` to decide who may toggle the LEDs without a password.

The installer copies the scripts to `/opt/led-wayland`, installs `keyboard_leds.service`, and starts it. It also removes files left by older versions of this project.

## Toggle the backlight

```bash
sudo /opt/led-wayland/switching.sh
```

No password is asked for this command, so you can bind it to a keyboard shortcut in your desktop settings.

## Check that it is running

```bash
systemctl status keyboard_leds
journalctl -u keyboard_leds -f
```

## Change the delay

The second argument is how often, in seconds, the service checks the LEDs. A shorter delay brings the light back faster after you press Caps Lock. A longer one wakes the CPU less often. To change it:

```bash
sudo systemctl edit keyboard_leds
```

Add the following, with your own value, then save:

```ini
[Service]
ExecStart=
ExecStart=/opt/led-wayland/keyboard_leds.sh /sys/class/leds 0.5
```

The override is stored in `/etc/systemd/system/keyboard_leds.service.d/` and stays in place when you update.

## Update

From the cloned repository:

```bash
./update.sh
```

It pulls the latest commits and runs the installer again.

## Uninstall

```bash
sudo /opt/led-wayland/uninstall.sh
```

This stops the service and removes `/opt/led-wayland`, the unit file and the sudoers rule.

## Credits

- Original project by [alejrot](https://github.com/alejrot/led-wayland)
- The sysfs approach comes from [this gist](https://gist.github.com/ps1dr3x/b15c62eafb388ddf8bb7d3896d1a1cee)

## License

MIT, see [LICENSE](LICENSE).
