#!/usr/bin/env bash

set -ex

node build/agent-sdk/produce.ts --vscode-platform="${VSCODE_PLATFORM}" --arch="${VSCODE_ARCH}"

rm -rf .build/extensions/copilot

mkdir -p .build/tmp-copilot

cd extensions/copilot
npx vsce package -o copilot-chat.vsix
mv copilot-chat.vsix ../../.build/tmp-copilot

cd ../../.build/tmp-copilot

if [[ "${VSCODE_PLATFORM}" == "win32" ]]; then
  7z.exe x copilot-chat.vsix
else
  unzip copilot-chat.vsix
fi

mv extension ../extensions/copilot

cd ../..

rm -rf .build/tmp-copilot
