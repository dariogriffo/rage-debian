![GitHub Release](https://img.shields.io/github/v/release/dariogriffo/rage-debian)
![GitHub Release Date](https://img.shields.io/github/release-date/dariogriffo/rage-debian)

# rage for Debian and Ubuntu

This repository contains build scripts that produce **unofficial** Debian and
Ubuntu packages (`.deb`) of the latest [rage](https://github.com/str4d/rage)
release, hosted at [deb.griffo.io](https://deb.griffo.io).

rage is a simple, modern and secure file encryption tool, a Rust
implementation of the [age](https://age-encryption.org) format: small
explicit keys, post-quantum keys by default, no config options and
UNIX-style composability. Its files are interchangeable with the Go `age`.

```sh
rage-keygen -o key.txt                        # post-quantum key pair (age1pq1...)
rage -r age1pq1... -o secret.age secret.txt
rage -R ~/.ssh/id_ed25519.pub -a < notes > notes.age
rage -d -i key.txt secret.age > secret.txt
rage-mount -t tar backup.tar.age /mnt/backup  # amd64 only
```

Supported suites: Debian **bookworm, trixie, forky, sid** and Ubuntu **jammy,
noble, questing, resolute, stonking**. Architectures: **amd64, arm64 and
armhf**, the ones upstream builds `.deb`s for. There is no i386 build.

## How it is built

- **Upstream's own release `.deb`s, repackaged.** One `.deb` per
  architecture for every suite, versioned `<version>-<build>~griffo`, from
  upstream's `rage_<version>-1_<arch>.deb`, which (unlike the tarballs)
  carries the man pages and bash, zsh, fish and elvish completions.
  Upstream ships its man pages twice (also under `man1/man1/`); only the
  normal copies are kept.
- **Dependencies**: `libc6 (>= 2.34)` and `libgcc-s1`, satisfied on every
  suite. On amd64 `rage-mount` is included too (upstream doesn't build it
  for arm), and it mounts through `fusermount3` or `fusermount`, so the
  amd64 package also depends on `fuse3 | fuse`.
  `rage-mount` mounts an encrypted tar or zip read-only; 0.13.0 panics
  on a tar with a `./` entry (`tar -C dir .`), so name the members.
- **`Conflicts: rage-musl`**, as upstream's own package has: that is
  upstream's static variant, installed by hand from its releases.
- **Archive package**: Debian forky and sid ship `rage` 0.13.0-2 (without
  `rage-mount`), which sorts above `0.13.0-1~griffo`: there apt keeps
  Debian's build of the same release until upstream's next one. No other
  suite has rage.
- **Tested before release**: each package is installed on jammy, bookworm,
  resolute and sid (arm64 and armhf under QEMU) next to the archive's Go
  `age`, then generates post-quantum and classic keys, round-trips files
  through them and ASCII armor, decrypts with `age` and back, and checks
  that `AGE_PQC_REQUIRED=YES` refuses a classic recipient.

### Upgrading from an older rage

0.13.0 makes `rage-keygen` generate post-quantum keys by default and warns
when an operation would be refused under `AGE_PQC_REQUIRED=YES`. Hardware
plugins must be updated to decrypt files encrypted to `age1tag1`/`age1tagpq1`
recipients by 0.13.0.

## Install / Update

### The Debian way (apt)

```sh
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://deb.griffo.io/EA0F721D231FDD3A0A17B9AC7808B4DD62C41256.asc | sudo gpg --dearmor --yes -o /etc/apt/keyrings/deb.griffo.io.gpg
echo "deb [signed-by=/etc/apt/keyrings/deb.griffo.io.gpg] https://deb.griffo.io/apt $(lsb_release -sc 2>/dev/null) main" | sudo tee /etc/apt/sources.list.d/deb.griffo.io.list
sudo apt update
sudo apt install rage
```

### Manual installation

1. Download the `.deb` for your architecture from the
   [Releases](https://github.com/dariogriffo/rage-debian/releases) page.
2. Install it:

```sh
sudo apt install ./rage_*.deb
```

## Building locally

Requires Docker and `dpkg-dev`:

```sh
./build_debian.sh 0.13.0 1 all   # -> rage_0.13.0-1~griffo_{amd64,arm64,armhf}.deb
./build_src.sh    0.13.0 1       # -> *.dsc / *.orig.tar.gz / *.debian.tar.xz
```

## How releases work

A scheduled workflow (`check-upstream.yml`) compares the latest rage release
with the latest release published here and, once upstream's three Linux
`.deb`s are attached, dispatches `release.yml`. That validates the upstream
licence (MIT OR Apache-2.0), builds the three packages and the source
package, smoke-tests them and publishes a GitHub Release tagged
`<version>+<build>`.

## Disclaimer

- This is an unofficial community packaging project, not affiliated with
  the rage or age projects. For rage itself, see
  [str4d/rage](https://github.com/str4d/rage).
- This repo is not for rage bug reports, only for the Debian packaging.
- Inspired by the packaging approach of
  [neovim-debian](https://github.com/dariogriffo/neovim-debian).
