# Unfolded Circle Integration Template

A template repository for creating [Unfolded Circle Remote Two/3](https://www.unfoldedcircle.com/) integration drivers using the [ucapi-framework](https://github.com/jackjpowell/ucapi-framework).

## Getting Started

1. **Clone or use this template** to create your own integration repository
2. **Rename the integration folder** from `intg-template` to `intg-yourdevice`
3. **Update the following files** with your device-specific information:
   - `driver.json` - Integration metadata (name, description, developer info)
   - `intg-template/const.py` - Device configuration and constants
   - `intg-template/device.py` - Device communication logic
   - `intg-template/media_player.py` - Media player entity implementation
   - `intg-template/setup.py` - Setup flow and configuration forms
   - `intg-template/discover.py` - Device discovery (if applicable)

## Project Structure

```
├── driver.json              # Integration metadata and configuration
├── intg-template/           # Main integration code (rename this folder)
│   ├── const.py             # Constants and device configuration dataclass
│   ├── device.py            # Device communication and state management
│   ├── discover.py          # Network device discovery
│   ├── driver.py            # Main entry point
│   ├── media_player.py      # Media player entity
│   └── setup.py             # Setup flow and user configuration
├── config/                  # Runtime configuration storage
├── Dockerfile               # Container build configuration
├── pyproject.toml           # Python dependencies and tool groups
└── uv.lock                  # Preferred dependency baseline
```

## Development

### Prerequisites

- Python 3.14 for development and builds (the application declares Python 3.11+)
- [uv](https://docs.astral.sh/uv/getting-started/installation/) (latest; CI and Docker also use latest)
- Docker (optional, for containerized deployment)

### Local Development

1. Install runtime and development dependencies:
   ```bash
   uv sync
   ```

2. Enable the tag version check once per clone:
   ```bash
   bash setup.sh
   ```

3. Run the integration:
   ```bash
   uv run python intg-template/driver.py
   ```

Declare runtime dependencies with `uv add LIBRARY` and tooling with
`uv add --group test TOOL`, `uv add --group lint TOOL`, or `uv add --group typing TOOL`.
Commit both `pyproject.toml` and `uv.lock`. The `dev` group includes these groups
and `build`; `build` retains `pip-licenses` for license generation.
See [code guidelines](docs/code_guidelines.md) for tool commands.

`uv sync`, `uv run`, and `uv lock` automatically refresh stale lockfile metadata,
including version-only changes. Existing compatible pins remain preferred; use
`uv lock --upgrade-package PACKAGE` for deliberate upgrades. CI and Docker may
refresh their own lockfile copies without committing them back. Keep the committed
lockfile current to reduce differences between separately resolved builds.

The existing development container and Core Simulator can be started with:

```bash
docker compose -f dev/docker-compose.yml up --build
```

It retains nodemon reload and the `/app` source mount; dependencies are installed
at image build time in `/opt/venv` outside that mount. Rebuild after dependency
changes. Update `.python-version` and both existing Docker base images together
when changing Python versions.

### Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `UC_LOG_LEVEL` | Logging level (DEBUG, INFO, WARNING, ERROR) | `DEBUG` |
| `UC_CONFIG_HOME` | Configuration directory path | `/config` |
| `UC_INTEGRATION_INTERFACE` | Network interface to bind | `0.0.0.0` |
| `UC_INTEGRATION_HTTP_PORT` | HTTP port for the integration | `9090` |
| `UC_DISABLE_MDNS_PUBLISH` | Disable mDNS advertisement | `false` |

## Deployment

### Install on Remote

1. Build the integration package (tar.gz file)
2. Upload via the Remote's web configurator under Integrations
3. Configure your device through the setup wizard

### Releases

Update `driver.json`, `[project].version` in `pyproject.toml`, and `CHANGELOG.md`
(with a `## vX.Y.Z` heading, optionally followed by a date), then run `uv lock` and commit the changes. Push a
`vX.Y.Z` tag at that commit, or run **Build & Release** manually with `X.Y.Z`
(without `v`) on the matching commit. The hook checks the tagged commit, and CI
checks the checked-out release metadata. No release-please workflow is used.

The workflow builds natively on `ubuntu-22.04-arm` (glibc 2.35) with Python 3.14:

```bash
uv run --no-dev --group build pyinstaller --clean --onedir \
  --name intg-your_device_driver --collect-all zeroconf intg-template/driver.py
```

It packages `uc-intg-<driver_id>-<version>-aarch64.tar.gz` with `driver.json` and
`bin/driver` plus `bin/_internal/` directly at the archive root. The installer hash
file uses `sha256  <digest>  <archive>`. Docker builds for `linux/amd64` and
`linux/arm64` run concurrently, publishing to the existing GHCR destination with
`latest` and `vX.Y.Z` tags for both tag and manual releases. The public, non-draft,
non-prerelease GitHub release waits for both builds and uses that version's changelog.

uv intentionally tracks the latest release in CI and Docker; independently started
builds may therefore use different tool versions. The lockfile remains committed.
Before accepting a release, run ARM64 CI, inspect the interpreter, bootloader and
native libraries against the glibc baseline, verify both Docker architectures, and
test on a device with glibc 2.38. A local x86_64 build does not establish device compatibility.

### Docker

```bash
docker run -d \
  --name=uc-intg-yourdevice \
  --network host \
  -v $(pwd)/config:/config \
  --restart unless-stopped \
  ghcr.io/yourusername/uc-intg-yourdevice:latest
```

### Docker Compose

Both images and the development reload command explicitly use
`/opt/venv/bin/python`, so a persisted `PATH` cannot select a different Python.
After upgrading an existing deployment, remove any persisted custom startup
command to use the image default, or replace it with
`/opt/venv/bin/python -u intg-template/driver.py` (keep any application arguments).
For Compose, the equivalent override is
`command: ["/opt/venv/bin/python", "-u", "intg-template/driver.py"]`.
Recreate the container with its existing configuration volume mounted at `/config`;
retain the same host directory or named volume and do not delete it (avoid
`docker compose down -v`). Keep existing ports and other deployment settings.

```yaml
services:
  uc-intg-yourdevice:
    image: ghcr.io/yourusername/uc-intg-yourdevice:latest
    container_name: uc-intg-yourdevice
    network_mode: host
    volumes:
      - ./config:/config
    restart: unless-stopped
```

## Customization Guide

### Adding Entity Types

The template includes a Media Player entity. To add additional entity types:

1. Create a new entity file (e.g., `light.py`, `switch.py`, `climate.py`)
2. Import and add the entity class to `driver.py`:
   ```python
   driver = BaseIntegrationDriver(device_class=Device, entity_classes=[DeviceMediaPlayer, DeviceLight])
   ```

### Implementing Device Communication

In `device.py`, implement the communication methods for your device:

1. `connect()` - Establish connection to the device
2. `disconnect()` - Clean up connection
3. `verify_connection()` - Check device availability and get current state
4. Device-specific methods (power control, volume, etc.)

### Customizing the Setup Flow

In `setup.py`, modify the `_MANUAL_INPUT_SCHEMA` to add fields for your device's configuration (IP, port, credentials, etc.).

## Resources

- [UC Integration Python Library](https://github.com/aitatoi/integration-python-library)
- [UCAPI Framework](https://github.com/jackjpowell/ucapi-framework)
- [Unfolded Circle Developer Documentation](https://github.com/unfoldedcircle/core-api)

## License

Mozilla Public License Version 2.0 - see [LICENSE](LICENSE) for details.
