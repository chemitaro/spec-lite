#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  ./spec-lite/install.sh [--force] [target_path]
  ./spec-lite/install.sh --help

Description:
  Install spec-lite toolkit assets into:
    - current directory (when target_path is omitted)
    - target_path (when provided)

Options:
  --force   Overwrite existing installed files.
  --help    Show this message.
EOF
}

force=0
declare -a positional_args=()

for arg in "$@"; do
  case "$arg" in
    --force)
      force=1
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    -*)
      echo "[error] unknown option: $arg" >&2
      usage >&2
      exit 1
      ;;
    *)
      positional_args+=("$arg")
      ;;
  esac
done

if [[ "${#positional_args[@]}" -gt 1 ]]; then
  echo "[error] too many positional arguments; expected zero or one target_path" >&2
  usage >&2
  exit 1
fi

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"

if [[ "${#positional_args[@]}" -eq 0 ]]; then
  target_root="$(pwd -P)"
else
  target_input="${positional_args[0]}"
  if [[ ! -e "$target_input" ]]; then
    echo "[error] target path does not exist: $target_input" >&2
    exit 1
  fi
  if [[ ! -d "$target_input" ]]; then
    echo "[error] target path is not a directory: $target_input" >&2
    exit 1
  fi
  target_root="$(cd "$target_input" && pwd -P)"
fi

# Prevent accidental self-install into the source kit directory tree.
case "${target_root}/" in
  "${script_dir}/"*)
    echo "[error] unsafe target path: ${target_root}" >&2
    echo "[error] target must not be the source kit directory or its subdirectory: ${script_dir}" >&2
    exit 1
    ;;
esac

kit_root="${script_dir}/assets"
spec_lite_assets="${kit_root}/spec-lite"
workflow_assets="${kit_root}/github/workflows"
skill_asset_file="${kit_root}/codex/skills/spec-driven-tdd-workflow/workflow-skill.md"

for required in "${spec_lite_assets}" "${workflow_assets}" "${skill_asset_file}"; do
  if [[ ! -e "$required" ]]; then
    echo "[error] required asset is missing: $required" >&2
    exit 1
  fi
done

copy_file() {
  local src="$1"
  local dst="$2"

  mkdir -p "$(dirname "$dst")"
  if [[ -e "$dst" ]]; then
    if [[ "$force" -eq 1 ]]; then
      cp "$src" "$dst"
      echo "[overwrite] $dst"
      overwritten=$((overwritten + 1))
    else
      echo "[skip] $dst (already exists)"
      skipped=$((skipped + 1))
    fi
    return 0
  fi
  cp "$src" "$dst"
  echo "[create] $dst"
  created=$((created + 1))
}

created=0
overwritten=0
skipped=0

copy_tree() {
  local src_root="$1"
  local dst_root="$2"
  local src rel dst

  while IFS= read -r -d '' src; do
    rel="${src#${src_root}/}"
    dst="${dst_root}/${rel}"

    if [[ -d "$src" ]]; then
      mkdir -p "$dst"
      continue
    fi

    mkdir -p "$(dirname "$dst")"
    copy_file "$src" "$dst"
  done < <(find "$src_root" -mindepth 1 -print0)
}

echo "[info] asset source: $script_dir"
echo "[info] install target: $target_root"
echo "[info] force mode: $force"

copy_tree "$spec_lite_assets" "$target_root/spec-lite"

mkdir -p "$target_root/spec-lite/completed"
if [[ ! -d "$target_root/spec-lite/current" ]]; then
  cp -R "$target_root/spec-lite/templates" "$target_root/spec-lite/current"
  echo "[create] $target_root/spec-lite/current (from templates)"
  created=$((created + 1))
elif [[ "$force" -eq 1 ]]; then
  rm -rf "$target_root/spec-lite/current"
  cp -R "$target_root/spec-lite/templates" "$target_root/spec-lite/current"
  echo "[overwrite] $target_root/spec-lite/current (from templates)"
  overwritten=$((overwritten + 1))
else
  echo "[skip] $target_root/spec-lite/current (already exists)"
  skipped=$((skipped + 1))
fi

copy_tree "$workflow_assets" "$target_root/.github/workflows"
copy_file "$skill_asset_file" "$target_root/.codex/skills/spec-driven-tdd-workflow/SKILL.md"

chmod +x "$target_root/spec-lite/scripts/spec-lite-close.sh"

cat <<EOF

[done] spec-lite install completed
  created:    $created
  overwritten:$overwritten
  skipped:    $skipped

Notes:
  - AGENTS.md and CLAUDE.md are not modified automatically.
  - If you want to replace existing files, rerun with: ./spec-lite/install.sh --force
EOF
