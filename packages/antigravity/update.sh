#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUTPUT_JSON="${SCRIPT_DIR}/versions.json"

log_info() { echo "[INFO] $*" >&2; }
log_error() { echo "[ERROR] $*" >&2; }

if [[ ! -f "${OUTPUT_JSON}" ]]; then
  echo "{}" >"${OUTPUT_JSON}"
fi

changed=false
updates=()

get_sri_sha256() {
  local url="$1"
  local name_arg="${2:-}"
  local raw
  if [[ -n "${name_arg}" ]]; then
    raw="$(nix-prefetch-url --type sha256 --name "${name_arg}" "${url}")"
  else
    raw="$(nix-prefetch-url --type sha256 "${url}")"
  fi
  nix hash to-sri --type sha256 "${raw}"
}

update_app() {
  local name="$1"
  local version="$2"
  local url="$3"
  local name_arg="${4:-}"

  local current_url current_version
  current_url="$(jq -r --arg n "${name}" '.[$n]["x86_64-linux"].url // empty' "${OUTPUT_JSON}")"
  current_version="$(echo "${current_url}" | grep -oP '[0-9]+\.[0-9]+\.[0-9]+-[0-9]+' || echo "")"

  if [[ "${current_version}" == "${version}" ]]; then
    log_info "${name} is already at ${version}."
    return 0
  fi

  log_info "Updating ${name}: ${current_version:-none} -> ${version}"
  local sri_hash
  sri_hash="$(get_sri_sha256 "${url}" "${name_arg}")"

  local tmp_json
  tmp_json="$(mktemp)"
  jq --arg n "${name}" --arg url "${url}" --arg hash "${sri_hash}" \
    '.[$n] = {"x86_64-linux": {url: $url, hash: $hash}}' "${OUTPUT_JSON}" >"${tmp_json}"
  mv "${tmp_json}" "${OUTPUT_JSON}"

  changed=true
  updates+=("${name} ${version}")
}

APP_VER="$(curl -fsSL "https://antigravity-hub-auto-updater-974169037036.us-central1.run.app/releases" | jq -r '.[0] | .version + "-" + .execution_id')"
IDE_VER="$(curl -fsSL "https://antigravity-ide-auto-updater-974169037036.us-central1.run.app/releases" | jq -r '.[0] | .version + "-" + .execution_id')"

if [[ -z "${APP_VER}" || "${APP_VER}" == "null-null" ]]; then
  log_error "Failed to fetch Antigravity 2.0 version"
  exit 1
fi
if [[ -z "${IDE_VER}" || "${IDE_VER}" == "null-null" ]]; then
  log_error "Failed to fetch Antigravity IDE version"
  exit 1
fi

update_app \
  "Antigravity 2.0" \
  "${APP_VER}" \
  "https://storage.googleapis.com/antigravity-public/antigravity-hub/${APP_VER}/linux-x64/Antigravity.tar.gz"

update_app \
  "Antigravity IDE" \
  "${IDE_VER}" \
  "https://edgedl.me.gvt1.com/edgedl/release2/j0qc3/antigravity/stable/${IDE_VER}/linux-x64/Antigravity%20IDE.tar.gz" \
  "Antigravity_IDE.tar.gz"

CLI_MANIFEST="$(curl -fsSL "https://antigravity-cli-auto-updater-974169037036.us-central1.run.app/manifests/linux_amd64.json")"
CLI_URL="$(jq -r '.url' <<<"${CLI_MANIFEST}")"
CLI_SHA512="$(jq -r '.sha512' <<<"${CLI_MANIFEST}")"
CLI_VER="$(echo "${CLI_URL}" | grep -oP 'antigravity-cli/\K[0-9.]+-[0-9]+' || echo "")"
CURRENT_CLI_URL="$(jq -r '.["Antigravity CLI"]["x86_64-linux"].url // empty' "${OUTPUT_JSON}")"
CURRENT_CLI_VER="$(echo "${CURRENT_CLI_URL}" | grep -oP 'antigravity-cli/\K[0-9.]+-[0-9]+' || echo "")"

if [[ -n "${CLI_VER}" && "${CURRENT_CLI_VER}" != "${CLI_VER}" ]]; then
  log_info "Updating Antigravity CLI: ${CURRENT_CLI_VER:-none} -> ${CLI_VER}"
  tmp_json="$(mktemp)"
  jq --arg url "${CLI_URL}" --arg hash "sha512-${CLI_SHA512}" \
    '.["Antigravity CLI"] = {"x86_64-linux": {url: $url, hash: $hash}}' "${OUTPUT_JSON}" >"${tmp_json}"
  mv "${tmp_json}" "${OUTPUT_JSON}"
  changed=true
  updates+=("CLI ${CLI_VER}")
else
  log_info "Antigravity CLI is already at ${CURRENT_CLI_VER:-unknown}."
fi

if [[ -n "${GITHUB_OUTPUT:-}" ]]; then
  echo "changed=${changed}" >>"${GITHUB_OUTPUT}"
  if [[ "${changed}" == "true" ]]; then
    msg="feat(antigravity): update $(IFS=', '; echo "${updates[*]}")"
    echo "commit_message=${msg}" >>"${GITHUB_OUTPUT}"
  fi
fi

if [[ "${changed}" == "true" ]]; then
  log_info "Updated: ${updates[*]}"
else
  log_info "All Antigravity packages are up to date."
fi
