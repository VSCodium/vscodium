#!/usr/bin/env bash

APP_NAME="${APP_NAME:-VSCodium AI}"
PACKAGE_NAME_EMPTY_UPPER=$( echo "${APP_NAME}" | sed 's/ //g' )
PACKAGE_NAME_HYPHEN_UPPER=$( echo "${APP_NAME}" | sed 's/ /-/g' )
PACKAGE_NAME_HYPHEN_LOWER=$( echo "${PACKAGE_NAME_HYPHEN_UPPER}" | sed 's/./\L&/g' )
ASSETS_REPOSITORY="${ASSETS_REPOSITORY:-VSCodium/vscodium-ai}"
BINARY_NAME="${BINARY_NAME:-codium-ai}"
FOSS_BUILD="${FOSS_BUILD:-yes}"
GH_REPO_PATH="${GH_REPO_PATH:-VSCodium/vscodium-ai}"
ORG_NAME="${ORG_NAME:-VSCodium}"
TUNNEL_APP_NAME="${TUNNEL_APP_NAME:-"${BINARY_NAME}-tunnel"}"

if [[ "${VSCODE_QUALITY}" == "insider" ]]; then
  GLOBAL_DIRNAME="${GLOBAL_DIRNAME:-"${PACKAGE_NAME_HYPHEN_LOWER}"}-insiders"
else
  GLOBAL_DIRNAME="${GLOBAL_DIRNAME:-"${PACKAGE_NAME_HYPHEN_LOWER}"}"
fi

# All common functions can be added to this file

apply_actions() {
  jq -c '.[]' "$1" | while IFS= read -r ENTRY; do
    ENTRY_ACTION=$( jq -r '.action // empty' <<< "${ENTRY}" )

    case "${ENTRY_ACTION}" in
      remove)
        jq -r '.paths[]' <<< "${ENTRY}" | while IFS= read -r ENTRY_PATH; do
          ENTRY_PATH="${ENTRY_PATH%$'\r'}"

          if [[ -e "${ENTRY_PATH}" ]]; then
            if rm -rf -- "${ENTRY_PATH}"; then
              echo "Removed: ${ENTRY_PATH}"
            else
              echo "Failed to remove: ${ENTRY_PATH}" >&2
              exit 4
            fi
          else
            echo "Not found: ${ENTRY_PATH}" >&2
            exit 4
          fi
        done
      ;;
    esac
  done
}

apply_patch() {
  if [[ -z "$2" ]]; then
    echo applying patch: "$1";
  fi
  # grep '^+++' "$1"  | sed -e 's#+++ [ab]/#./vscode/#' | while read line; do shasum -a 256 "${line}"; done

  cp $1{,.bak}

  replace "s|!!APP_NAME!!|${APP_NAME}|g" "$1"
  replace "s|!!ASSETS_REPOSITORY!!|${ASSETS_REPOSITORY}|g" "$1"
  replace "s|!!BINARY_NAME!!|${BINARY_NAME}|g" "$1"
  replace "s|!!GH_REPO_PATH!!|${GH_REPO_PATH}|g" "$1"
  replace "s|!!GLOBAL_DIRNAME!!|${GLOBAL_DIRNAME}|g" "$1"
  replace "s|!!ORG_NAME!!|${ORG_NAME}|g" "$1"
  replace "s|!!PACKAGE_NAME_EMPTY_UPPER!!|${PACKAGE_NAME_EMPTY_UPPER}|g" "$1"
  replace "s|!!PACKAGE_NAME_HYPHEN_LOWER!!|${PACKAGE_NAME_HYPHEN_LOWER}|g" "$1"
  replace "s|!!PACKAGE_NAME_HYPHEN_UPPER!!|${PACKAGE_NAME_HYPHEN_UPPER}|g" "$1"
  replace "s|!!RELEASE_VERSION!!|${RELEASE_VERSION}|g" "$1"
  replace "s|!!TUNNEL_APP_NAME!!|${TUNNEL_APP_NAME}|g" "$1"

  if ! git apply --ignore-whitespace "$1"; then
    echo failed to apply patch "$1" >&2
    exit 1
  fi

  mv -f $1{.bak,}
}

apply_patch_dir() {
  echo "apply_patch_dir: $1"

  for file in "$1"/*.json; do
    if [[ -f "${file}" ]]; then
      apply_actions "${file}"
    fi
  done

  for file in "$1"/*.patch; do
    if [[ -f "${file}" ]]; then
      apply_patch "${file}"
    fi
  done
}

exists() { type -t "$1" &> /dev/null; }

is_gnu_sed() {
  sed --version &> /dev/null
}

replace() {
  if is_gnu_sed; then
    sed -i -E "${1}" "${2}"
  else
    sed -i '' -E "${1}" "${2}"
  fi
}

if ! exists gsed; then
  if is_gnu_sed; then
    function gsed() {
      sed -i -E "$@"
    }
  else
    function gsed() {
      sed -i '' -E "$@"
    }
  fi
fi
