# Contributing

Contributions are welcome, including bug reports, reproducible fixes, documentation improvements, and pull requests.

## 1. Before opening a pull request

- Describe the problem and the expected behavior.
- Keep changes focused and modular.
- Avoid hardcoded usernames, home directories, device names, and machine-specific paths.
- Preserve compatibility with the supported init systems where the change affects installation or services.
- Update documentation when a command, option, component, or configuration path changes.
- Do not commit generated binaries or personal configuration data.

## 2. Development setup

Clone the repository and use symlink mode when you need the installed desktop to track edits in the checkout:

```bash
git clone https://github.com/AikoAii/nuroneko.git ~/Nuroneko
cd ~/Nuroneko
./install.sh --dry-run
./install.sh --symlink
```

Keep the checkout in a stable path while the symlinks are in use.

## 3. Recommended checks

Run the checks relevant to the files you changed:

```bash
bash -n ./install.sh
shellcheck ./install.sh
luac -p config/hypr/hyprland.lua
./install.sh --dry-run
```

For the Rust utilities:

```bash
cd packages/nuroneko-desktop
cargo fmt --check
cargo test
cargo build --release --bins
```

For broader changes, test the installation behavior on the affected distribution and init system. A dry-run and syntax checks are useful but do not replace a real session test.

## 4. Documentation changes

Keep the root `README.md` concise. Put detailed explanations in the relevant page under `docs/` and add a link to it from `docs/README.md` and the root README when it is a user-facing guide.

When documenting behavior, distinguish between:

- What the installer currently implements.
- What is available in the package manifests.
- What depends on hardware, external services, or the user's environment.
- What is planned but not yet implemented.

## 5. Pull request checklist

- [ ] The change has a clear purpose and does not include unrelated refactoring.
- [ ] Shell and Lua syntax checks pass for modified files.
- [ ] Rust formatting, tests, and build pass when Rust files change.
- [ ] Dry-run output was reviewed for installer changes.
- [ ] Relevant documentation was updated.
- [ ] No generated binaries, credentials, tokens, or personal data were added.
