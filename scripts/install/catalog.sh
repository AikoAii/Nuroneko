#!/usr/bin/env bash
# Nuroneko Installer — Application Catalog loader & schema validator (PLAN-06).

catalog_default_path() {
  printf '%s/packages/catalog/apps.tsv' "${ROOT_DIR:-.}"
}

catalog_get_row() {
  local app_id="$1" file="${2:-$(catalog_default_path)}"
  [[ -r "$file" ]] || return 1
  awk -F'\t' -v id="$app_id" 'NR > 1 && $1 == id { print; found=1; exit } END { exit !found }' "$file"
}

catalog_get_field() {
  local app_id="$1" col="$2" file="${3:-$(catalog_default_path)}"
  local row
  row=$(catalog_get_row "$app_id" "$file") || return 1
  printf '%s\n' "$row" | awk -F'\t' -v c="$col" '{ print $c }'
}

# Validate schema integrity, uniqueness, enums, and Signal exclusion.
catalog_validate() {
  local file="${1:-$(catalog_default_path)}"
  [[ -r "$file" ]] || { printf 'Catalog file not readable: %s\n' "$file" >&2; return 1; }

  local -A seen=()
  local line_no=0 errors=0 line
  local app_id pkg source arch method avail crit integrity consent deps conflicts url risk

  while IFS= read -r line || [[ -n "$line" ]]; do
    ((++line_no))
    [[ $line_no -eq 1 ]] && continue
    [[ -z "$line" ]] && continue

    local ncols
    ncols=$(awk -F'\t' '{ print NF }' <<< "$line")
    if [[ "$ncols" -ne 13 ]]; then
      printf 'Line %d: expected 13 columns, got %d\n' "$line_no" "$ncols" >&2
      ((++errors))
      continue
    fi

    IFS=$'\t' read -r app_id pkg source arch method avail crit integrity consent deps conflicts url risk <<< "$line"

    if [[ -n "${seen[$app_id]:-}" ]]; then
      printf 'Line %d: duplicate app_id: %s\n' "$line_no" "$app_id" >&2
      ((++errors))
    fi
    seen["$app_id"]=1

    if [[ "$app_id" == "signal" ]]; then
      printf 'Line %d: excluded application present: signal\n' "$line_no" >&2
      ((++errors))
    fi

    if ! is_valid_source "$source"; then
      printf 'Line %d (%s): invalid source: %s\n' "$line_no" "$app_id" "$source" >&2
      ((++errors))
    fi

    if ! is_valid_criticality "$crit"; then
      printf 'Line %d (%s): invalid criticality: %s\n' "$line_no" "$app_id" "$crit" >&2
      ((++errors))
    fi

    if [[ -z "$pkg" || -z "$arch" || -z "$method" || -z "$avail" || -z "$integrity" || -z "$url" ]]; then
      printf 'Line %d (%s): missing required field\n' "$line_no" "$app_id" >&2
      ((++errors))
    fi
    : "$consent" "$deps" "$conflicts" "$risk"
  done < "$file"

  (( errors == 0 ))
}
