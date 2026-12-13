#!/usr/bin/env bash
# Build and install Nuroneko Rust utilities from packages/nuroneko-desktop.

build_rust_tools() {
  local crate_dir="$ROOT_DIR/packages/nuroneko-desktop"
  [[ -f "$crate_dir/Cargo.toml" ]] || return 0

  step "Building Nuroneko Rust tools"

  if ! command -v cargo >/dev/null 2>&1; then
    warn "cargo not found; skipping Rust tools build (install 'rust' package)"
    return 0
  fi

  local bin_dir="$HOME/.local/bin"
  ensure_dir "$bin_dir"

  if [[ "${DRY_RUN:-false}" == "true" ]]; then
    printf '[DRY-RUN] (cd %s && cargo build --release --bins --locked)\n' "$crate_dir"
    local bin
    for bin in wallpaper-theme sysinfo media-title; do
      printf '[DRY-RUN] install -Dm755 %s/target/release/%s %s/%s\n' "$crate_dir" "$bin" "$bin_dir" "$bin"
    done
    return 0
  fi

  local -a cargo_args=(build --release --bins)
  [[ -f "$crate_dir/Cargo.lock" ]] && cargo_args+=(--locked)

  (
    cd "$crate_dir" &&
      RUSTFLAGS="${RUSTFLAGS:-} --remap-path-prefix=$HOME=/build" cargo "${cargo_args[@]}"
  ) || {
    warn "Failed to build Nuroneko Rust tools"
    return 1
  }

  local bin
  for bin in wallpaper-theme sysinfo media-title; do
    if [[ -f "$crate_dir/target/release/$bin" ]]; then
      install -Dm755 "$crate_dir/target/release/$bin" "$bin_dir/$bin"
      ok "Installed Rust tool: $bin"
    else
      warn "Expected binary not found: $bin"
    fi
  done
}
