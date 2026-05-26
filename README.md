# natpmp-slskd-remapper
The shell script `start-slskd.sh` launches `natpmpc` and `slskd` while automatically updating the ports found in the `docker-compose.yml` file.

No shell scripts or similar automation were found online, so this project was created to simplify launching `slskd` and `natpmpc`. Most VPN providers switched to random port forwarding sometime around 2022-2023 due to abuse of static ports, as seen with the provider Mullvad. Random port forwarding offers better security but introduces the annoyance of constantly updating ports.

Note: You will need to re-launch this script every so often, and also close both terminal windows for `slskd` and `natpmpc`. This is because the port will occasionally change. However, this does not happen very often. You may never encounter this in short sessions.
## Features
### Auto-Start NAT-PMP
The loop on line 23 will start once the script is launched. This loop opens the port assigned by ProtonVPN's server. You cannot choose this port.
### Auto-Remap TCP NAT-PMP Ports
The `start-slskd.sh` script uses the section on line 49 to search for the TCP port `natpmpc` displays in the terminal. It then saves the port to `PORT`. Next, the section on line 66 searches `docker-compose.yml` for `OLD_PORT`, replaces it with `PORT`, and saves the file. A backup is created in case you need that.
### Auto-Start Docker Compose
The section on line 85 launches `docker compose up` in the directory where `docker-compose.yml` is located. This section must be modified in order for this script to work properly. Follow the steps below in `Quick Start` to change the location of your `docker-compose.yml` for `slskd`.
### QOL Additions
There are a few features I added to the script to save more time when opening `slskd`. The first feature, on line 104, opens a new (default) browser window directly to `slskd`. The next feature, on line 112, closes the original terminal session used to launch the script. Additional features implemented throughout the script automatically minimize the NAT-PMP and Docker `slskd` terminal windows.
## Quick Start
First, if you come upon this project and are unfamiliar with `slskd` or `natpmpc`, follow these guides that cover information about [slskd](https://github.com/slskd/slskd/) and ProtonVPN's [natpmpc](https://protonvpn.com/support/port-forwarding-manual-setup). Make sure to download either a WireGuard or OpenVPN configuration. This is required for macOS and Linux. If you use WireGuard, you will need to import the configuration into the application. Here's the installation [link](https://www.wireguard.com/install/) for WireGuard. There are plenty of guides for setting it up. The same applies to OpenVPN, here is its installation [link](https://openvpn.net/client/).

Note: For macOS use the brew method below, for Linux users follow the [natpmpc](https://protonvpn.com/support/port-forwarding-manual-setup) guide by ProtonVPN. After completing the `natpmpc` guide, return here to finish the remainder of this guide for Linux.
### Installing `libnatpmp` with brew (macOS Only)
First, before we can even use the shell script, we need to install `libnatpmp` with Homebrew. `libnatpmp` is used instead of following ProtonVPN's macOS guide because it requires one simple command, and it's easier to manage.

If you don't have Homebrew installed, get it [here](https://brew.sh/). After that, run the following command in a new terminal:
```
brew install libnatpmp
```
Wait for the installation to finish. Once complete, you're ready to continue with the guide.

### Download the `docker-compose.yml` (macOS and Linux)

Download the `docker-compose.yml` file. This was configured using [slskd](https://github.com/slskd/slskd/blob/master/docs/config.md)'s own configuration settings. Place this file in a location that's away from other files, preferably something similar to:
```
.../Compose/docker-compose.yml
```
### Modifying `COMPOSE_DIR` in `start-slskd.sh`
Inside `start-slskd.sh`, change the `COMPOSE_DIR` to the directory containing your compose file.
For example, line 7 initially contains:
```
COMPOSE_DIR="/DirectoryToComposeFile"
```
Switch it to something similar to:
```
COMPOSE_DIR="/Volumes/Music/slskd-folders/Compose"
```
`COMPOSE_FILE` does not need to be changed because the filename remains the same.
### Make `start-slskd.sh` executable (macOS and Linux)

Finally, make `start-slskd.sh` executable:
```
chmod +x /.../start-slskd.sh
```
One final tweak: configure the script so it can be launched by double-clicking it instead of manually opening Terminal each time.

Right-click the script and select:
```
Right Click → Open With → Other → Applications → Utilities → Terminal
```
Then, check the box that says "Always Open With". You can also modify the icon of the `start-slskd.sh` script by selecting:
```
Right Click → Get Info
```
Then, Drag & Drop Icon to the preview in the top-left corner.
