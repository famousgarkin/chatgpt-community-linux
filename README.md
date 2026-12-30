# ChatGPT Community

This repository contains a GitHub Actions workflow that builds an AppImage
from [ilysenko/codex-desktop-linux](https://github.com/ilysenko/codex-desktop-linux).

The visible packaging name is **ChatGPT Community** because the packaged
application is ChatGPT. The upstream Linux packaging project still uses
`codex-desktop` for its internal package name, executable path, window identity,
and protocol handlers. Those compatibility-sensitive identifiers remain
unchanged; only the published wrapper-facing name and asset filename use
`chatgpt-community`.

The upstream project downloads and verifies OpenAI's current signed Linux
payload during `make build-app`. This repository does not mirror or vendor that
payload. The daily workflow checks the signed package metadata and source
revisions first. If a release already exists for that fingerprint, it skips the
build. Otherwise it builds and publishes the AppImage.

## Setup

Create an empty GitHub repository, then push this repository to it. The default
`GITHUB_TOKEN` is sufficient; no personal access token or secret is required.

After the first push, run **Actions → Build AppImage → Run workflow** once to
test it. Later runs happen daily at 05:17 UTC. Gear Lever can install the
AppImage from the Releases page of your repository.

## Local build

With Docker Compose or Podman Compose installed, run:

```bash
make appimage
```

This builds the same upstream AppImage in a Fedora container and writes the
result to `upstream/dist/`. The container downloads the upstream builder and
the current `appimagetool` automatically.

On Fedora Atomic desktops, run the command from a Toolbox with Podman pointed
at the host socket. The Compose volume uses SELinux relabeling automatically.
The Makefile runs `podman compose version` first and uses Podman only when that
wrapper reports the `podman-compose` provider. If it reports Docker Compose, or
Podman is unavailable, the Makefile uses working `docker compose` instead.

## Release provenance

- **ChatGPT** supplies the signed Linux package, identified by its version and
  package SHA-256.
- **Linux packager** ([ilysenko/codex-desktop-linux](https://github.com/ilysenko/codex-desktop-linux))
  verifies the package, applies Linux integration changes, and builds the AppImage.
- **Release wrapper** (this repository) provides the Fedora build environment,
  invokes the packager, and publishes the AppImage and release notes.

The **release fingerprint** is the first 16 hexadecimal characters of the
SHA-256 of these four lines, in order, with a newline after every line.
Both Git commits use their full hashes.

```text
version=<ChatGPT version>
package_sha256=<ChatGPT package SHA-256>
packager_commit=<Linux packager commit>
wrapper_commit=<release wrapper commit>
```

The title is `ChatGPT Community VERSION-FINGERPRINT`, the tag is
`vVERSION-FINGERPRINT`, and the download is
`chatgpt-community-VERSION-FINGERPRINT-x86_64.AppImage`. The release description
lists the fingerprint and its full inputs, with links to both source revisions.

This is an unofficial build of an OpenAI application. Review the upstream
project and its licensing terms before using or redistributing the artifacts.
The current pipeline intentionally targets x86_64 and follows the latest Fedora
base image, AppImage tooling, upstream builder, and signed OpenAI payload. The
local and CI outer engines may differ, but both use this repository's same
Fedora builder image, Compose file, and `make appimage` target.
