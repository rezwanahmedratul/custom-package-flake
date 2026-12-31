#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCES_FILE="${SCRIPT_DIR}/sources.json"

upstream="zen-browser/desktop"
repo="${GITHUB_REPOSITORY:?GITHUB_REPOSITORY must be set}"
system="x86_64-linux"
asset_name="zen.linux-x86_64.tar.xz"
scratch=""

cleanup() {
  if [[ -n "${scratch}" && -d "${scratch}" ]]; then
    rm -rf "${scratch}"
  fi
}
trap cleanup EXIT

output() {
  local key="$1" value="$2"
  if [[ -n "${GITHUB_OUTPUT:-}" ]]; then
    printf '%s=%s\n' "$key" "$value" >>"$GITHUB_OUTPUT"
  fi
}

release_asset() {
  jq -ec --arg name "${asset_name}" '
    [.assets[] | select(.name == $name)] |
    if length == 1 then .[0] | {id, updated_at, digest}
    else error("expected exactly one release asset named " + $name)
    end |
    select((.id | type == "number") and (.updated_at | type == "string")
           and (.digest | strings | test("^sha256:[0-9a-f]{64}$")))
  ' <<<"$1"
}

download_asset() {
  local asset="$1" path="$2" id digest actual
  id="$(jq -er .id <<<"${asset}")"
  digest="$(jq -er .digest <<<"${asset}")"
  gh api -H 'Accept: application/octet-stream' "repos/${upstream}/releases/assets/${id}" >"${path}"
  actual="$(sha256sum "${path}")"
  if [[ "sha256:${actual%% *}" != "${digest}" ]]; then
    echo "Release asset ${id} no longer matches its recorded SHA-256" >&2
    return 1
  fi
}

prefetch() {
  local url="$1" result platform_ini milestone=""
  result="$(nix store prefetch-file --json --hash-type sha256 --name "${asset_name}" --unpack "${url}")"
  platform_ini="$(jq -er .storePath <<<"${result}")/platform.ini"
  if [[ -f "${platform_ini}" ]]; then
    milestone="$(sed -n 's/^Milestone=//p' "${platform_ini}" | tr -d '[:space:]')"
  fi
  jq -ec --arg milestone "${milestone}" '
    {sha256: .hash} + (if $milestone == "" then {} else {firefoxVersion: $milestone} end)
  ' <<<"${result}"
}

prepare() {
  local only_check="$1"
  local tags beta_tag beta_version beta_sha beta twilight twilight_version
  local beta_asset twilight_asset beta_changed=false twilight_changed=false
  local candidate stamp release_tag data updated

  tags="$(gh api "repos/${upstream}/tags")"
  beta_tag="$(jq -ec 'first(.[] | select(.name | test("^([0-9]+[.])+[0-9]+b$")))' <<<"${tags}")"
  beta_version="$(jq -er '.name' <<<"${beta_tag}")"
  beta_sha="$(jq -er '.commit.sha | select(test("^[0-9a-f]{40}$"))' <<<"${beta_tag}")"
  beta="$(gh api "repos/${upstream}/releases/tags/${beta_version}")"
  twilight="$(gh api "repos/${upstream}/releases/tags/twilight-1")"
  twilight_version="$(jq -er '.name | match("([0-9]+[.])+[0-9]+(t|-t[.][0-9]+)").string' <<<"${twilight}")"

  beta_asset="$(release_asset "${beta}")"
  twilight_asset="$(release_asset "${twilight}")"

  candidate="$(jq -c . "${SOURCES_FILE}")"

  if jq -e --arg system "${system}" --arg sha "${beta_sha}" --argjson asset "${beta_asset}" '
    .variants.beta[$system].sha1 != $sha or .metadata_for.beta.assets[$system] != $asset
  ' <<<"${candidate}" >/dev/null; then
    beta_changed=true
  fi

  if jq -e --arg system "${system}" --argjson asset "${twilight_asset}" '
    .metadata_for.twilight.assets[$system] != $asset
  ' <<<"${candidate}" >/dev/null; then
    twilight_changed=true
  fi

  if [[ "${beta_changed}" == "false" && "${twilight_changed}" == "false" ]]; then
    output should_update false
    echo "Zen Browser is already up to date."
    return
  fi

  output should_update true
  if [[ "${only_check}" == "true" ]]; then
    echo "Update detected (beta=${beta_changed}, twilight=${twilight_changed})."
    return
  fi

  stamp="$(jq -er '.updated_at | fromdateiso8601' <<<"${twilight_asset}")"
  release_tag="$(printf '[%s]' "${twilight_asset}" | sha256sum)"
  release_tag="zen-twilight-${twilight_version}-${stamp}-${release_tag:0:12}"

  scratch="$(mktemp -d)"

  if [[ "${beta_changed}" == "true" ]]; then
    local beta_url="https://github.com/${upstream}/releases/download/${beta_version}/${asset_name}"
    download_asset "${beta_asset}" "${scratch}/beta-${asset_name}"
    data="$(prefetch "file://${scratch}/beta-${asset_name}")"
    updated="$(jq -cS --arg version "${beta_version}" --arg sha "${beta_sha}" --arg url "${beta_url}" '
      {$version, sha1: $sha, $url} + .
    ' <<<"${data}")"
    candidate="$(jq -c --arg system "${system}" --argjson data "${updated}" --argjson asset "${beta_asset}" '
      .variants.beta[$system] = $data |
      .metadata_for.beta.assets[$system] = $asset
    ' <<<"${candidate}")"
  fi

  local mirror_asset=""
  if [[ "${twilight_changed}" == "true" ]]; then
    local source_url="https://github.com/${upstream}/releases/download/twilight-1/${asset_name}"
    local mirror_url="https://github.com/${repo}/releases/download/${release_tag}/${asset_name}"
    download_asset "${twilight_asset}" "${scratch}/twilight-${asset_name}"
    data="$(prefetch "file://${scratch}/twilight-${asset_name}")"
    candidate="$(jq -c --arg system "${system}" --arg version "${twilight_version}" \
      --arg source "${source_url}" --arg mirror "${mirror_url}" --argjson data "${data}" --argjson asset "${twilight_asset}" '
      .variants["twilight-official"][$system] = ({$version, url: $source} + $data) |
      .variants.twilight[$system] = (.variants["twilight-official"][$system] | .url = $mirror) |
      .metadata_for.twilight.assets[$system] = $asset
    ' <<<"${candidate}")"
    mirror_asset="${twilight_asset}"
  fi

  local message="chore(zen):"
  if [[ "${beta_changed}" == "true" ]]; then
    message+=" beta to ${beta_version}"
  fi
  if [[ "${twilight_changed}" == "true" ]]; then
    [[ "${beta_changed}" == "true" ]] && message+=","
    message+=" twilight to ${twilight_version}#${stamp}"
  fi

  output sources "${candidate}"
  output mirror_tag "${release_tag}"
  output mirror_asset "${mirror_asset}"
  output twilight_changed "${twilight_changed}"
  output commit_message "${message}"
  echo "Prepared: ${message}"
}

publish_mirror() {
  local tag="${CANDIDATE_MIRROR_TAG:-}"
  local asset="${CANDIDATE_MIRROR_ASSET:-}"
  if [[ -z "${tag}" || -z "${asset}" ]]; then
    echo "No twilight mirror to publish."
    return
  fi

  scratch="$(mktemp -d)"

  download_asset "${asset}" "${scratch}/${asset_name}"

  if gh release view "${tag}" --repo "${repo}" >/dev/null 2>&1; then
    echo "Release ${tag} already exists; skipping upload."
    return
  fi

  gh release create "${tag}" "${scratch}/${asset_name}" \
    --repo "${repo}" \
    --title "Zen Twilight ${tag}" \
    --notes "Immutable mirror of upstream Zen Browser Twilight (${system}) for reproducible Nix builds." \
    --prerelease
  echo "Published twilight mirror release ${tag}."
}

case "${1:-}" in
  --only-check) prepare true ;;
  --prepare) prepare false ;;
  --publish-mirror) publish_mirror ;;
  *)
    echo "Usage: $0 [--only-check | --prepare | --publish-mirror]" >&2
    exit 1
    ;;
esac
