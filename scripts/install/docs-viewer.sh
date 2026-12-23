#!/usr/bin/env bash
# Offline Markdown documentation browser (PLAN-04).

docs_installer_dir() {
  printf '%s/docs/installer' "${ROOT_DIR:-.}"
}

open_installer_doc() {
  local filename="$1"
  local doc_path
  doc_path="$(docs_installer_dir)/$filename"
  if [[ ! -r "$doc_path" ]]; then
    ui_notice "Documentation file not available: $filename"
    return 1
  fi
  ui_pager "$doc_path"
}

show_docs_menu() {
  while true; do
    ui_header "Documentation" "Offline Nuroneko Installer guides."
    local choice=""
    choice=$(ui_choose "Select a guide:" \
      "Overview (overview.md)" \
      "Profiles (profiles.md)" \
      "Safety & Rules (safety.md)" \
      "Packages & Sources (packages.md)" \
      "Recovery & Troubleshooting (recovery.md)" \
      "Back") || return 0

    case "$choice" in
      *"overview.md"*) open_installer_doc "overview.md" || true ;;
      *"profiles.md"*) open_installer_doc "profiles.md" || true ;;
      *"safety.md"*)   open_installer_doc "safety.md" || true ;;
      *"packages.md"*) open_installer_doc "packages.md" || true ;;
      *"recovery.md"*) open_installer_doc "recovery.md" || true ;;
      *) return 0 ;;
    esac
  done
}
