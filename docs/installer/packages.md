# Nuroneko Installer — Packages & Sources

Nuroneko Installer separates official repository packages from external sources:

- **Official Arch/Artix repositories (`pacman`)**
- **AUR** (`paru` / `yay` / `makepkg` fallback)
- **Flatpak**, **AppImage**, **GitHub Releases**, and **Vendor distributions** where appropriate

Gaming applications (Steam, Heroic, Lutris, Bottles) trigger read-only checks for Arch `[multilib]` / Artix `[lib32]`, 32-bit libraries, Vulkan, and GPU driver readiness before installation.

Third-party clients such as **Serein** display an explicit third-party warning before confirmation.
