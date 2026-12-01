# autobright

A python tool to automate screen brightness and keyboard backlight according to environmental brightness which is detected using system camera.

## Architecture
**Implementation:**

A python script designed to be invoked as a shell command. The script will perform screen/keyboard brightness adjustment once when invoked. Ambient brightness is estimated via the installed webcam via OpenCV. The brightness of the display and keybaord are adjusted by writing files in `/sys/class/backlight/` and `/sys/class/firmeare-attributes/`. The script will be configured to run periodically via a systemd unit.


**Why Not Dbus?**

I initially tried to implement as a Dbus service. This failed as the keyboard backlight is not exposed by DBus. My next plan was to trigger autobrightness and control display backlight with Dbus and control keyboard backlight with filesystem writes. This failed as writing to the filesystem requires root privilige, while also needing to be executed by the user in order to view the user Dbus session.

## Quick Start

- Setup script tested on: 
    - Fedora 45
    - Ubuntu 26.04

Installing Autobright with the setup script:

```bash
./setup.sh install
```

Uninstall Autobright likewise:

```bash
./setup.sh uninstall
```

## Manual Setup Guide

**Dependancies:**
- Developed using Python 3.15.2
- Depends on python3-opencv

1. Executable `src/autobright` must be installed to `/usr/local/bin/`
2. Background service `services/autobright.service` must be installed to `/etc/systemd/system`
3. Enable service with `sudo systemctl daemon-reload && sudo systemctl enable --now autobright.service`

## Key Functionality

A Camera class is used to contain logic for using OpenCV to connect, capture, and estimate brightness of camera image.
An AdjustSystem class is used to contain logic for reading/writing system files for keyboard/display backlight settings.

The main function uses argparse library to add CLI config options. These options can be used to modify functionality such as offsetting the brightness range. View all available config options with `autobright --list-config`.

## Credits

Created by Nolan Provencher
