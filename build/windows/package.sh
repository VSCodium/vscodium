#!/usr/bin/env bash
# shellcheck disable=SC1091

set -ex

if [[ "${CI_BUILD}" == "no" ]]; then
  exit 1
fi

tar -xzf ./vscode.tar.gz

cd vscode || { echo "'vscode' dir not found"; exit 1; }

export VSCODE_PLATFORM='win32'
export VSCODE_PUBLISH_COUNTER=1

for i in {1..5}; do # try 5 times
  npm ci && break
  if [[ $i == 5 ]]; then
    echo "Npm install failed too many times" >&2
    exit 1
  fi
  echo "Npm install failed $i, trying again..."
done

node build/azure-pipelines/distro/mixin-npm.ts

# delete native files built in the `compile` step
find .build/extensions -type f -name '*.node' -print -delete

. ../build/windows/rtf/make.sh

if [[ "${VSCODE_ARCH}" == "x64" ]]; then
  . ../build/windows/install_inno_update.sh
fi

. ../package.sh

. ../build_cli.sh

if [[ "${VSCODE_ARCH}" == "x64" ]]; then
  if [[ "${SHOULD_BUILD_REH}" != "no" ]]; then
    echo "Building REH"
    npm run gulp vscode-reh-min-prepack

    if [[ "${FOSS_BUILD}" == "no" ]]; then
      . ../package_foss_no.sh
    fi

    npm run gulp "vscode-reh-win32-${VSCODE_ARCH}-min-packing"
  fi

  if [[ "${SHOULD_BUILD_REH_WEB}" != "no" ]]; then
    echo "Building REH-web"
    npm run gulp vscode-reh-min-prepack

    if [[ "${FOSS_BUILD}" == "no" ]]; then
      . ../package_foss_no.sh
    fi

    npm run gulp "vscode-reh-win32-${VSCODE_ARCH}-min-packing"
  fi
fi

cd ..
