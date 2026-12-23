![icon](./icon.png)

# Instant Coffee (ESP)

Instant Coffee (ESP) extends [Instant Coffee](https://github.com/lukejoshuapark/instant-coffee) with
[ESP-IDF](https://github.com/espressif/esp-idf), for developing firmware for
Espressif's ESP32 family of chips.

Both Xtensa (ESP32, S2, S3) and RISC-V (C, H and P series) chips are supported.

Both `amd64` and `arm64` images are supported.

## Image URL

```url
ghcr.io/lukejoshuapark/instant-coffee-esp:0.12.0
```

## Installed Software

Everything from the base Instant Coffee image is included, plus:

|Name|Type|Version|
|----|----|-------|
|ccache|💛 Utility||
|CMake|💛 Utility|4.0.3|
|dfu-util|💛 Utility||
|ESP-IDF|💙 Language/Runtime|6.1.1|
|esp-clangd|💛 Utility|21.1.3|
|GCC (Xtensa and RISC-V)|💙 Language/Runtime|15.2.0|
|GDB (Xtensa and RISC-V)|💛 Utility|17.1|
|Ninja|💛 Utility||
|OpenOCD (ESP32)|💛 Utility|0.12.0|
|QEMU (Xtensa and RISC-V)|💛 Utility|9.2.2|

## Environment

There is no need to run `export.sh`.  Everything it would set is part of the
image's environment, so `idf.py` and the toolchain work in every process:
terminals, VS Code tasks and extensions, `docker exec`, CI steps and AI agents.

As with `export.sh`, `python3` and `pip` refer to ESP-IDF's Python environment.
Use `/usr/bin/python3` if you need the system one.

## Flashing and Monitoring

On a Linux host, the dev container template below gives the container access to
USB and serial devices, including boards plugged in after it has started:

```sh
idf.py -p /dev/ttyACM0 flash monitor
```

`-p` can usually be omitted, as `idf.py` looks for a connected board.  Boards
appear as `/dev/ttyACM*` (native USB) or `/dev/ttyUSB*` (USB to serial chips).

The three `--device-cgroup-rule` arguments allow `ttyACM` devices, `ttyUSB`
devices and raw USB (used by OpenOCD for JTAG debugging) respectively.

Docker Desktop on macOS can't pass USB devices through.  Run
`esp_rfc2217_server` on the host instead, and use
`-p rfc2217://host.docker.internal:4000?ign_set_control`.  On Windows, attach
the board to WSL with [usbipd-win](https://github.com/dorssel/usbipd-win).

## C/C++ Language Support

The template uses clangd, which reads `build/compile_commands.json`.  Build the
project once (or run `idf.py reconfigure`) for code completion and navigation to
work.  Don't also install Microsoft's C/C++ extension, as the two conflict.

## Running Without a Board

QEMU can emulate the ESP32, ESP32-C3 and ESP32-S3:

```sh
idf.py set-target esp32c3
idf.py qemu monitor
```

## Dev Container Template

Place this in a `.devcontainer/devcontainer.json` file in your project to use
Instant Coffee (ESP).

```json
{
	"image": "ghcr.io/lukejoshuapark/instant-coffee-esp:0.12.0",
	"runArgs": [
		"--add-host", "host.docker.internal:host-gateway",
		"--device-cgroup-rule", "c 166:* rmw",
		"--device-cgroup-rule", "c 188:* rmw",
		"--device-cgroup-rule", "c 189:* rmw"
	],
	"mounts": [
		"source=/var/run/docker.sock,target=/var/run/docker.sock,type=bind",
		"source=/dev,target=/dev,type=bind",
		"source=claude-code-config,target=/root/.claude,type=volume"
	],
	"containerEnv": {
		"CLAUDE_CONFIG_DIR": "/root/.claude"
	},
	"customizations": {
		"vscode": {
			"extensions": [
				"dbaeumer.vscode-eslint",
				"eamodio.gitlens",
				"espressif.esp-idf-extension",
				"golang.go",
				"hashicorp.terraform",
				"llvm-vs-code-extensions.vscode-clangd",
				"rust-lang.rust-analyzer",
				"tamasfe.even-better-toml"
			],
			"settings": {
				"clangd.arguments": [
					"--background-index",
					"--compile-commands-dir=${workspaceFolder}/build",
					"--query-driver=**"
				],
				"js/ts.preferences.quoteStyle": "double",
				"editor.tabSize": 4,
				"editor.insertSpaces": false,
				"editor.detectIndentation": false,
				"[rust]": {
					"editor.insertSpaces": true
				},
				"[yaml]": {
					"editor.insertSpaces": true,
					"editor.tabSize": 2
				},
				"files.insertFinalNewline": true,
				"files.trimTrailingWhitespace": true,
				"remote.autoForwardPorts": false
			}
		}
	}
}
```
