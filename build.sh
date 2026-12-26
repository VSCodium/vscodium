#!/usr/bin/env bash
# shellcheck disable=SC1091

set -ex

. version.sh

if [[ "${SHOULD_BUILD}" == "yes" ]]; then
  echo "MS_COMMIT=\"${MS_COMMIT}\""

  export MAX_OLD_SPACE_SIZE="${MAX_OLD_SPACE_SIZE:-8192}"

  # if [[ "${OS_NAME}" == "linux" ]] && [[ "${IS_SPEARHEAD}" == "yes" ]]; then
  #   cd vscode || { echo "'vscode' dir not found"; exit 1; }

  #   for i in {1..5}; do # try 5 times
  #     npm ci --prefix build && break
  #     if [[ $i == 5 ]]; then
  #       echo "Npm install failed too many times" >&2
  #       exit 1
  #     fi
  #     echo "Npm install failed $i, trying again..."
  #   done

  #   source ./build/azure-pipelines/linux/setup-env.sh

  #   cd ..
  # fi

  . prepare_vscode.sh

  cd vscode || { echo "'vscode' dir not found"; exit 1; }

  export NODE_OPTIONS="--max-old-space-size=${MAX_OLD_SPACE_SIZE}"
  export VSCODE_PUBLISH_COUNTER=1

  node build/npm/electronTypes.ts

  npm run typecheck-client
  npm run gulp vscode-min-prepack

  if [[ "${OS_NAME}" == "osx" ]]; then
    VSCODE_PLATFORM="darwin"

    # remove win32 node modules
    rm -f .build/extensions/ms-vscode.js-debug/src/win32-app-container-tokens.*.node

    . ../package.sh

    find "../VSCode-darwin-${VSCODE_ARCH}" -print0 | xargs -0 touch -c

    . ../build_cli.sh
  elif [[ "${OS_NAME}" == "windows" ]]; then
    VSCODE_PLATFORM="win32"

    # in CI, packaging will be done by a different job
    if [[ "${CI_BUILD}" == "no" ]]; then
      . ../build/windows/rtf/make.sh

      if [[ "${VSCODE_ARCH}" == "x64" ]]; then
        . ../build/windows/install_inno_update.sh
      fi

      . ../package.sh

      if [[ "${VSCODE_ARCH}" != "x64" ]]; then
        SHOULD_BUILD_REH="no"
        SHOULD_BUILD_REH_WEB="no"
      fi

      . ../build_cli.sh
    fi
  else # linux
    VSCODE_PLATFORM="linux"

    # remove win32 node modules
    rm -f .build/extensions/ms-vscode.js-debug/src/win32-app-container-tokens.*.node

    # in CI, packaging will be done by a different job
    if [[ "${CI_BUILD}" == "no" ]] || [[ "${IS_SPEARHEAD}" == "yes" ]]; then
      # node build/azure-pipelines/distro/mixin-npm.ts

      . ../package.sh

      find "../VSCode-linux-${VSCODE_ARCH}" -print0 | xargs -0 touch -c

      . ../build_cli.sh
    fi
  fi

  if [[ "${SHOULD_BUILD_REH}" != "no" ]]; then
    npm run gulp "vscode-reh-${VSCODE_PLATFORM}-${VSCODE_ARCH}-min-packing"
  fi

  if [[ "${SHOULD_BUILD_REH_WEB}" != "no" ]]; then
    npm run gulp "vscode-reh-web-${VSCODE_PLATFORM}-${VSCODE_ARCH}-min-packing"
  fi

  cd ..
fi
