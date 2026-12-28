#!/usr/bin/env bash
# shellcheck disable=SC1091,2154

set -e

if [[ "${VSCODE_QUALITY}" == "insider" ]]; then
  cp -rp src/insider/* vscode/
else
  cp -rp src/stable/* vscode/
fi

cp -f LICENSE vscode/LICENSE.txt

cd vscode || { echo "'vscode' dir not found"; exit 1; }

{ set +x; } 2>/dev/null

# {{{ product.json
cp product.json{,.bak}

setpath() {
  { set +x; } 2>/dev/null
  local jsonTmp
  jsonTmp=$( jq --arg 'value' "${3}" "setpath(path(.${2}); \$value)" "${1}.json" )
  echo "${jsonTmp}" > "${1}.json"
  set -x
}

setpath_json() {
  { set +x; } 2>/dev/null
  local jsonTmp
  jsonTmp=$( jq --argjson 'value' "${3}" "setpath(path(.${2}); \$value)" "${1}.json" )
  echo "${jsonTmp}" > "${1}.json"
  set -x
}

setpath "product" "checksumFailMoreInfoUrl" "https://go.microsoft.com/fwlink/?LinkId=828886"
setpath "product" "documentationUrl" "https://go.microsoft.com/fwlink/?LinkID=533484#vscode"
setpath_json "product" "extensionsGallery" '{"serviceUrl": "https://open-vsx.org/vscode/gallery", "itemUrl": "https://open-vsx.org/vscode/item", "latestUrlTemplate": "https://open-vsx.org/vscode/gallery/{publisher}/{name}/latest", "controlUrl": "https://raw.githubusercontent.com/EclipseFdn/publish-extensions/refs/heads/master/extension-control/extensions.json"}'

setpath "product" "introductoryVideosUrl" "https://go.microsoft.com/fwlink/?linkid=832146"
setpath "product" "keyboardShortcutsUrlLinux" "https://go.microsoft.com/fwlink/?linkid=832144"
setpath "product" "keyboardShortcutsUrlMac" "https://go.microsoft.com/fwlink/?linkid=832143"
setpath "product" "keyboardShortcutsUrlWin" "https://go.microsoft.com/fwlink/?linkid=832145"
setpath "product" "licenseUrl" "https://github.com/VSCodium/vscodium-ai/blob/master/LICENSE"
setpath_json "product" "linkProtectionTrustedDomains" '["https://open-vsx.org"]'
setpath "product" "releaseNotesUrl" "https://go.microsoft.com/fwlink/?LinkID=533483#vscode"
setpath "product" "reportIssueUrl" "https://github.com/VSCodium/vscodium-ai/issues/new"
setpath "product" "requestFeatureUrl" "https://go.microsoft.com/fwlink/?LinkID=533482"
setpath "product" "tipsAndTricksUrl" "https://go.microsoft.com/fwlink/?linkid=852118"
setpath "product" "twitterUrl" "https://go.microsoft.com/fwlink/?LinkID=533687"

if [[ "${DISABLE_UPDATE}" != "yes" ]]; then
  setpath "product" "updateUrl" "https://raw.githubusercontent.com/VSCodium/versions-ai/refs/heads/master"

  if [[ "${VSCODE_QUALITY}" == "insider" ]]; then
    setpath "product" "downloadUrl" "https://github.com/VSCodium/vscodium-ai-insiders/releases"
  else
    setpath "product" "downloadUrl" "https://github.com/VSCodium/vscodium-ai/releases"
  fi
fi

# if [[ "${OS_NAME}" == "windows" ]]; then
#   setpath_json "product" "win32VersionedUpdate" "true"
# fi

if [[ "${VSCODE_QUALITY}" == "insider" ]]; then
  setpath "product" "nameShort" "VSCodium AI - Insiders"
  setpath "product" "nameLong" "VSCodium AI - Insiders"
  setpath "product" "applicationName" "codium-ai-insiders"
  setpath "product" "dataFolderName" ".vscodium-ai-insiders"
  setpath "product" "linuxIconName" "vscodium-ai-insiders"
  setpath "product" "quality" "insider"
  setpath "product" "urlProtocol" "vscodium-ai-insiders"
  setpath "product" "serverApplicationName" "codium-ai-server-insiders"
  setpath "product" "serverDataFolderName" ".vscodium-ai-server-insiders"
  setpath "product" "darwinBundleIdentifier" "com.vscodium.VSCodiumAIInsiders"
  setpath "product" "win32AppUserModelId" "VSCodium.VSCodiumAIInsiders"
  setpath "product" "win32DirName" "VSCodium AI Insiders"
  setpath "product" "win32MutexName" "vscodiumaiinsiders"
  setpath "product" "win32NameVersion" "VSCodium AI Insiders"
  setpath "product" "win32RegValueName" "VSCodiumAIInsiders"
  setpath "product" "win32ShellNameShort" "VSCodium AI Insiders"
  setpath "product" "win32AppId" "{{55F86F74-14A4-4165-9615-7C1A0CA0D899}"
  setpath "product" "win32x64AppId" "{{1E7B4B5D-82CB-4564-91E5-7762D0361522}"
  setpath "product" "win32arm64AppId" "{{95FFB61D-7594-4B09-ADCF-974895ED1823}"
  setpath "product" "win32UserAppId" "{{51DFCDEA-B4D6-4959-A1F9-648D2023AD25}"
  setpath "product" "win32x64UserAppId" "{{63427AD2-F369-4F12-AD52-A8C6D61E3056}"
  setpath "product" "win32arm64UserAppId" "{{DD7B7B8C-4378-4752-AA4D-CFF9F3BC8B30}"
  setpath "product" "tunnelApplicationName" "codium-ai-insiders-tunnel"
  setpath "product" "win32TunnelServiceMutex" "vscodiumaiinsiders-tunnelservice"
  setpath "product" "win32TunnelMutex" "vscodiumaiinsiders-tunnel"
  setpath "product" "win32ContextMenu.x64.clsid" "C235D50F-9C9A-47F3-80D7-F147E60BE818"
  setpath "product" "win32ContextMenu.arm64.clsid" "FE81D943-12A0-45DD-9866-98F8AA4FBF43"
else
  setpath "product" "nameShort" "VSCodium AI"
  setpath "product" "nameLong" "VSCodium AI"
  setpath "product" "applicationName" "codium-ai"
  setpath "product" "dataFolderName" ".vscodium-ai"
  setpath "product" "linuxIconName" "vscodium-ai"
  setpath "product" "quality" "stable"
  setpath "product" "urlProtocol" "vscodium-ai"
  setpath "product" "serverApplicationName" "codium-ai-server"
  setpath "product" "serverDataFolderName" ".vscodium-ai-server"
  setpath "product" "darwinBundleIdentifier" "com.vscodium.VSCodiumAI"
  setpath "product" "win32AppUserModelId" "VSCodium.VSCodium.VSCodiumAI"
  setpath "product" "win32DirName" "VSCodium AI"
  setpath "product" "win32MutexName" "vscodiumai"
  setpath "product" "win32NameVersion" "VSCodium AI"
  setpath "product" "win32RegValueName" "VSCodiumAI"
  setpath "product" "win32ShellNameShort" "VSCodium AI"
  setpath "product" "win32AppId" "{{C1705714-4D99-4E53-B904-25BAB9E7237B}"
  setpath "product" "win32x64AppId" "{{1EA66321-3C6E-460F-9049-FB659AC321A1}"
  setpath "product" "win32arm64AppId" "{{47B4C6B5-EEA9-4771-B026-0706D1E086BB}"
  setpath "product" "win32UserAppId" "{{CD1EB79E-C4D7-4458-8E3D-EF6D8A4AB368}"
  setpath "product" "win32x64UserAppId" "{{199A6732-D624-460E-B29C-DEC1C9FB7529}"
  setpath "product" "win32arm64UserAppId" "{{0A92FADD-2A61-405B-8F26-B8AFF36BB8E9}"
  setpath "product" "tunnelApplicationName" "codium-ai-tunnel"
  setpath "product" "win32TunnelServiceMutex" "vscodium-ai-tunnelservice"
  setpath "product" "win32TunnelMutex" "vscodium-ai-tunnel"
  setpath "product" "win32ContextMenu.x64.clsid" "724672E3-69F0-4118-9FA2-124FCC1FA294"
  setpath "product" "win32ContextMenu.arm64.clsid" "6ED79A1E-F941-4457-A5CA-9CC9DA294B30"
fi

setpath_json "product" "tunnelApplicationConfig" '{}'

{ set +x; } 2>/dev/null
jsonTmp=$( jq -s '.[0] * .[1]' product.json ../product.json )
echo "${jsonTmp}" > product.json && unset jsonTmp
set -x

# cat product.json
# }}}

{ set +x; } 2>/dev/null

# include common functions
. ../utils.sh

# {{{ apply patches
echo "APP_NAME=\"${APP_NAME}\""
echo "PACKAGE_NAME_EMPTY_UPPER=\"${PACKAGE_NAME_EMPTY_UPPER}\""
echo "PACKAGE_NAME_HYPHEN_UPPER=\"${PACKAGE_NAME_HYPHEN_UPPER}\""
echo "PACKAGE_NAME_HYPHEN_LOWER=\"${PACKAGE_NAME_HYPHEN_LOWER}\""
echo "ASSETS_REPOSITORY=\"${ASSETS_REPOSITORY}\""
echo "BINARY_NAME=\"${BINARY_NAME}\""
echo "FOSS_BUILD=\"${FOSS_BUILD}\""
echo "GH_REPO_PATH=\"${GH_REPO_PATH}\""
echo "GLOBAL_DIRNAME=\"${GLOBAL_DIRNAME}\""
echo "ORG_NAME=\"${ORG_NAME}\""
echo "TUNNEL_APP_NAME=\"${TUNNEL_APP_NAME}\""

if [[ "${DISABLE_UPDATE}" == "yes" ]]; then
  apply_patch ../patches/00-update-disable.patch.yet
fi

apply_patch_dir "../patches"

apply_patch_dir "../patches/foss-${FOSS_BUILD}"

if [[ "${VSCODE_QUALITY}" == "insider" ]]; then
  apply_patch_dir "../patches/insider"
fi

if [[ -d "../patches/${OS_NAME}/" ]]; then
  apply_patch_dir "../patches/${OS_NAME}"

  apply_patch_dir "../patches/${OS_NAME}/foss-${FOSS_BUILD}"
fi

apply_patch_dir "../patches/user"
# }}}

set -x

# {{{ install dependencies
export ELECTRON_SKIP_BINARY_DOWNLOAD=1
export PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1

if [[ "${OS_NAME}" == "linux" ]]; then
  export VSCODE_SKIP_NODE_VERSION_CHECK=1

  if [[ "${npm_config_arch}" == "arm" ]]; then
    export npm_config_arm_version=7
  fi
elif [[ "${OS_NAME}" == "windows" ]]; then
  if [[ "${npm_config_arch}" == "arm" ]]; then
    export npm_config_arm_version=7
  fi
else
  if [[ "${CI_BUILD}" != "no" ]]; then
    clang++ --version
  fi
fi

node build/npm/preinstall.ts

for i in {1..5}; do # try 5 times
  if [[ "${CI_BUILD}" != "no" && "${OS_NAME}" == "osx" ]]; then
    CXX=clang++ npm ci && break
  else
    npm ci && break
  fi

  if [[ $i == 5 ]]; then
    echo "Npm install failed too many times" >&2
    exit 1
  fi
  echo "Npm install failed $i, trying again..."

  sleep $(( 15 * (i + 1)))
done
# }}}

# package.json
cp package.json{,.bak}

setpath "package" "version" "${RELEASE_VERSION%-insider}"

replace 's|Microsoft Corporation|VSCodium|' package.json
replace "s|--max-old-space-size=8192|--max-old-space-size=${MAX_OLD_SPACE_SIZE}|" package.json

cp resources/server/manifest.json{,.bak}

if [[ "${VSCODE_QUALITY}" == "insider" ]]; then
  setpath "resources/server/manifest" "name" "VSCodium - Insiders"
  setpath "resources/server/manifest" "short_name" "VSCodium - Insiders"
else
  setpath "resources/server/manifest" "name" "VSCodium"
  setpath "resources/server/manifest" "short_name" "VSCodium"
fi

# announcements
replace "s|\\[\\/\\* BUILTIN_ANNOUNCEMENTS \\*\\/\\]|$( tr -d '\n' < ../announcements-builtin.json )|" src/vs/workbench/contrib/welcomeGettingStarted/browser/gettingStarted.ts

../undo_telemetry.sh

replace 's|Microsoft Corporation|VSCodium|' build/lib/electron.ts
replace 's|([0-9]) Microsoft|\1 VSCodium|' build/lib/electron.ts

if [[ "${OS_NAME}" == "linux" ]]; then
  # microsoft adds their apt repo to sources
  # unless the app name is code-oss
  # as we are renaming the application to vscodium
  # we need to edit a line in the post install template
  if [[ "${VSCODE_QUALITY}" == "insider" ]]; then
    sed -i "s/code-oss/codium-ai-insiders/" resources/linux/debian/postinst.template
  else
    sed -i "s/code-oss/codium-ai/" resources/linux/debian/postinst.template
  fi

  # fix the packages metadata
  # code.appdata.xml
  sed -i 's|Visual Studio Code|VSCodium AI|g' resources/linux/code.appdata.xml
  sed -i 's|https://code.visualstudio.com/docs/setup/linux|https://github.com/VSCodium/vscodium-ai#download-install|' resources/linux/code.appdata.xml
  sed -i 's|https://code.visualstudio.com/home/home-screenshot-linux-lg.png|https://vscodium.com/img/vscodium.png|' resources/linux/code.appdata.xml
  sed -i 's|https://code.visualstudio.com|https://vscodium.com|' resources/linux/code.appdata.xml

  # control.template
  sed -i 's|Microsoft Corporation <vscode-linux@microsoft.com>|VSCodium Team https://github.com/VSCodium/vscodium-ai/graphs/contributors|'  resources/linux/debian/control.template
  sed -i 's|Visual Studio Code|VSCodium AI|g' resources/linux/debian/control.template
  sed -i 's|https://code.visualstudio.com/docs/setup/linux|https://github.com/VSCodium/vscodium-ai#download-install|' resources/linux/debian/control.template
  sed -i 's|https://code.visualstudio.com|https://vscodium.com|' resources/linux/debian/control.template

  # code.spec.template
  sed -i 's|Microsoft Corporation|VSCodium Team|' resources/linux/rpm/code.spec.template
  sed -i 's|Visual Studio Code Team <vscode-linux@microsoft.com>|VSCodium Team https://github.com/VSCodium/vscodium-ai/graphs/contributors|' resources/linux/rpm/code.spec.template
  sed -i 's|Visual Studio Code|VSCodium AI|' resources/linux/rpm/code.spec.template
  sed -i 's|https://code.visualstudio.com/docs/setup/linux|https://github.com/VSCodium/vscodium-ai#download-install|' resources/linux/rpm/code.spec.template
  sed -i 's|https://code.visualstudio.com|https://vscodium.com|' resources/linux/rpm/code.spec.template

  # snapcraft.yaml
  sed -i 's|Visual Studio Code|VSCodium AI|' resources/linux/rpm/code.spec.template
elif [[ "${OS_NAME}" == "windows" ]]; then
  # code.iss
  sed -i 's|https://code.visualstudio.com|https://vscodium.com|' build/win32/code.iss
  sed -i 's|Microsoft Corporation|VSCodium|' build/win32/code.iss
fi

cd ..
