#!/usr/bin/env bash

cd vscode || { echo "'vscode' dir not found"; exit 1; }

if [[ -z "${VSCODE_SYSROOT_REPOSITORY}" ]]; then
  unset VSCODE_SYSROOT_REPOSITORY
fi

if [[ -z "${VSCODE_SYSROOT_VERSION}" ]]; then
  unset VSCODE_SYSROOT_VERSION
fi

if [[ -z "${VSCODE_SYSROOT_PREFIX}" ]]; then
  unset VSCODE_SYSROOT_PREFIX
fi

if [[ "${SHOULD_BUILD_DEB}" != "no" ]]; then
  npm run gulp "vscode-linux-${VSCODE_ARCH}-prepare-deb"
  npm run gulp "vscode-linux-${VSCODE_ARCH}-build-deb"
fi

if [[ "${SHOULD_BUILD_RPM}" != "no" ]]; then
  npm run gulp "vscode-linux-${VSCODE_ARCH}-prepare-rpm"
  npm run gulp "vscode-linux-${VSCODE_ARCH}-build-rpm"
fi

cd ..

if [[ "${CI_BUILD}" == "no" ]]; then
  . ./stores/snapcraft/build.sh

  if [[ "${SKIP_ASSETS}" == "no" ]]; then
    mv stores/snapcraft/build/*.snap assets/
  fi
fi

if [[ "${SHOULD_BUILD_TAR}" != "no" ]]; then
  echo "Building and moving TAR"
  cd "VSCode-linux-${VSCODE_ARCH}"

  SRC_DIR="../src/${VSCODE_QUALITY}/resources/linux"
  NAME_LONG=$(jq -r '.nameLong' resources/app/product.json)
  NAME_SHORT=$(jq -r '.nameShort' resources/app/product.json)
  NAME=$(jq -r '.applicationName' resources/app/product.json)
  ICON=$(jq -r '.linuxIconName' resources/app/product.json)
  URLPROTOCOL=$(jq -r '.urlProtocol' resources/app/product.json)

  mkdir -p share/applications share/icons/hicolor/512x512/apps share/icons/hicolor/scalable/apps
  cp "${SRC_DIR}/code.png" "share/icons/hicolor/512x512/apps/${ICON}.png"
  cp "${SRC_DIR}/code.svg" "share/icons/hicolor/scalable/apps/${ICON}.svg"
  cp "${SRC_DIR}/code.desktop" "share/applications/${NAME}.desktop"
  cp "${SRC_DIR}/code-url-handler.desktop" "share/applications/${NAME}-url-handler.desktop"

  sed -i \
    -e "s/@@NAME_LONG@@/${NAME_LONG}/g" \
    -e "s/@@NAME_SHORT@@/${NAME_SHORT}/g" \
    -e "s/@@NAME@@/${NAME}/g" \
    -e "s#@@EXEC@@#${NAME}#g" \
    -e "s/@@ICON@@/${ICON}/g" \
    -e "s#@@URLPROTOCOL@@#${URLPROTOCOL}#g" \
    share/applications/*.desktop

  if grep -q '@@' share/applications/*.desktop; then
    echo "Unsubstituted placeholder in the desktop entries" >&2
    exit 1
  fi

  tar czf "../assets/${PACKAGE_NAME_HYPHEN_UPPER}-linux-${VSCODE_ARCH}-${RELEASE_VERSION}.tar.gz" .

  cd ..
fi

if [[ "${SHOULD_BUILD_DEB}" != "no" ]]; then
  echo "Moving DEB"
  mv vscode/.build/linux/deb/*/deb/*.deb assets/
fi

if [[ "${SHOULD_BUILD_RPM}" != "no" ]]; then
  echo "Moving RPM"
  mv vscode/.build/linux/rpm/*/*.rpm assets/
fi
