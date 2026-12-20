{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchYarnDeps,
  yarnConfigHook,
  yarnBuildHook,
  nodejs,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "yuki-code";
  version = "0.2.0-unstable-2025-11-04";

  src = fetchFromGitHub {
    owner = "makenowjust";
    repo = "yuki-code";
    rev = "cf230c886cad0bced55371f2079679454a6e1cde";
    hash = "sha256-MesK7SFr+zl3v6i8RvoACf4bR0Ph0eFfp3XBBvhNn0w=";
  };

  yarnOfflineCache = fetchYarnDeps {
    yarnLock = "${finalAttrs.src}/yarn.lock";
    hash = "sha256-iqUrTArBRq3J0URa1wPxd+kCxwF8cho8TBW+oYM2p4A=";
  };

  nativeBuildInputs = [
    nodejs
    yarnConfigHook
    yarnBuildHook
  ];

  installPhase = ''
    runHook preInstall
    install -Dm644 output/YukiCode-Regular.otf \
      "$out/share/fonts/opentype/YukiCode-Regular.otf"
    runHook postInstall
  '';

  meta = {
    description = "Monospaced programming font with Japanese and ligature support";
    homepage = "https://github.com/makenowjust/yuki-code";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
  };
})
