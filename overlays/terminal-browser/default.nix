{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  xdg-utils,
  alsa-lib,
  at-spi2-atk,
  at-spi2-core,
  cairo,
  cups,
  dbus,
  expat,
  glib,
  gtk3,
  libdrm,
  libgbm,
  libGL,
  libnotify,
  libpulseaudio,
  libsecret,
  libxkbcommon,
  nspr,
  nss,
  pango,
  udev,
  libx11,
  libxcb,
  libxcomposite,
  libxcursor,
  libxdamage,
  libxext,
  libxfixes,
  libxi,
  libxrandr,
  libxrender,
  libxscrnsaver,
  libxshmfence,
  libxtst,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "terminal-browser";
  version = "0.19.0";

  src = fetchurl {
    url = "https://terminal-browser.sh/install/dl/stable/v${finalAttrs.version}/terminal-browser-linux-x64.tar.gz";
    hash = "sha256-kkRmG3kFxS3x1Up7HoZHsxasgeMXPIspcbZXl3LR2ns=";
  };

  sourceRoot = "terminal-browser";

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [
    alsa-lib
    at-spi2-atk
    at-spi2-core
    cairo
    cups
    dbus
    expat
    glib
    gtk3
    libdrm
    libgbm
    libGL
    libnotify
    libpulseaudio
    libsecret
    libxkbcommon
    nspr
    nss
    pango
    stdenv.cc.cc.lib
    udev
    libx11
    libxscrnsaver
    libxcomposite
    libxcursor
    libxdamage
    libxext
    libxfixes
    libxi
    libxrandr
    libxrender
    libxtst
    libxcb
    libxshmfence
  ];

  dontBuild = true;
  dontConfigure = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/libexec/terminal-browser" "$out/bin"
    cp -a . "$out/libexec/terminal-browser/"

    # A setuid root chrome-sandbox helper cannot work from the Nix store.
    # Chromium will use the unprivileged user-namespace sandbox instead.
    rm -f "$out/libexec/terminal-browser/electron/chrome-sandbox"

    # Updates are managed by Nix, not the upstream installer.
    substituteInPlace "$out/libexec/terminal-browser/cli/dist/main.js" \
      --replace-fail \
      'const current = installedVersion();' \
      'const current = installedVersion();
  if (process.env.TERMINAL_BROWSER_DIST_ROOT?.startsWith("/nix/store/")) {
    console.error("terminal-browser is managed by Nix; update it through your Nix configuration.");
    return 0;
  }'

    makeWrapper "$out/libexec/terminal-browser/bin/terminal-browser" "$out/bin/terminal-browser" \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath finalAttrs.buildInputs}" \
      --prefix PATH : "${lib.makeBinPath [xdg-utils]}"

    runHook postInstall
  '';

  meta = {
    description = "A real Chromium browser that runs inside the terminal via the Kitty graphics protocol";
    homepage = "https://terminal-browser.com";
    license = lib.licenses.mit;
    sourceProvenance = [lib.sourceTypes.binaryNativeCode];
    mainProgram = "terminal-browser";
    platforms = ["x86_64-linux"];
  };
})
