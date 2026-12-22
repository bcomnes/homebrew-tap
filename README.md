# bcomnes Homebrew Tap

Homebrew formulae for command-line tools maintained by [Bret Comnes](https://github.com/bcomnes).

Formulae in this tap either build locally from immutable GitHub tag archives with Go (`gogogo`, `gostgrator`, `goversion`) or install checksum-verified prebuilt release binaries (`imgbuild`, which bundles platform microVM and QEMU assets).

## Install

Install a formula directly:

```console
brew install bcomnes/tap/gogogo
brew install bcomnes/tap/gostgrator
brew install bcomnes/tap/goversion
brew install bcomnes/tap/imgbuild
```

The `gogogo` formula installs both the `gogogo` and shorter `ggg` commands.
This automatically adds the tap.

Alternatively, add the tap first:

```console
brew tap bcomnes/tap
brew install gogogo gostgrator goversion imgbuild
```

In a `Brewfile`:

```ruby
tap "bcomnes/tap"
brew "gogogo"
brew "gostgrator"
brew "goversion"
brew "imgbuild"
```

## Available formulae

| Formula | Description | Source |
| --- | --- | --- |
| `gogogo` | Create projects from tar-based templates | [`bcomnes/gogogo`](https://github.com/bcomnes/gogogo) |
| `gostgrator` | Run PostgreSQL and SQLite database migrations | [`bcomnes/gostgrator`](https://github.com/bcomnes/gostgrator) |
| `goversion` | Manage semantic version bumps in Go projects | [`bcomnes/goversion`](https://github.com/bcomnes/goversion) |
| `imgbuild` | Customize flashable Linux disk images on macOS and Linux | [`bcomnes/imgbuild`](https://github.com/bcomnes/imgbuild) |

## Update

Homebrew updates this tap through its normal update process:

```console
brew update
brew upgrade gogogo gostgrator goversion imgbuild
```

## How formulae are built

Most formulae download a tagged source archive, verify its SHA-256 checksum, install Go as a build-only dependency, and run `go build` (resolving modules through the normal Go module proxy and verifying `go.sum`).

`imgbuild` installs the prebuilt `-tags embedassets` release binary for your OS and architecture (`darwin`/`linux`, `arm64`/`amd64`), verifies its SHA-256 checksum, and applies the macOS `Virtualization.framework` entitlements automatically (with `--HEAD` still building from source).

## Maintaining the tap

The `update formulae` workflow polls the latest published GitHub Releases for `gogogo`, `gostgrator`, `goversion`, and `imgbuild` every day.
It can also be run manually from the Actions tab with `workflow_dispatch`.

When a newer release exists, the workflow uses `brew bump-formula-pr` to update the formula URL and SHA-256, then opens a pull request.
Each formula uses one deterministic automation branch, so a newer release refreshes the existing open pull request instead of creating stale version-specific pull requests.
The workflow explicitly dispatches `brew test-bot` for the updated branch because pull requests created with `GITHUB_TOKEN` do not trigger normal pull request workflows.

The repository must allow GitHub Actions to create pull requests under **Settings → Actions → General → Workflow permissions**.
No personal access token is required.

To update locally without a GitHub Actions runner, install Homebrew, `gh`, and `jq`, and authenticate with `gh auth login`. From this checkout, run:

```console
./scripts/update-formulae.sh              # update all formulae
./scripts/update-formulae.sh imgbuild     # update one formula
```

The script fetches the latest GitHub releases and writes formula changes locally; it does not commit, push, or create a pull request. Check for uncommitted changes first: the `imgbuild` script rewrites its formula. For the other formulae, this checkout must be Homebrew's installed `bcomnes/tap` checkout (check with `brew --repository bcomnes/tap`).

Review the changes with `git diff`, then validate the updated formula, for example:

```console
brew audit --strict --online bcomnes/tap/gogogo
brew install --build-from-source bcomnes/tap/gogogo
brew test bcomnes/tap/gogogo
```

## Documentation

See the [Homebrew documentation](https://docs.brew.sh) for general usage and troubleshooting.
