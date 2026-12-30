#!/usr/bin/env bash

set -ex

node build/dictation-runtime/produce.ts --vscode-platform="${VSCODE_PLATFORM}" --arch="${VSCODE_ARCH}"

if [[ "${FOSS_BUILD}" == "no" ]]; then
  . ../package_foss_no.sh
fi

# generate Group Policy definitions
npm run copy-policy-dto --prefix build
node build/lib/policies/policyGenerator.ts build/lib/policies/policyData.jsonc "${VSCODE_PLATFORM}"

npm run gulp "vscode-${VSCODE_PLATFORM}-${VSCODE_ARCH}-min-packing"
