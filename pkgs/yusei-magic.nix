{
  lib,
  stdenvNoCC,
  fetchurl,
}:

stdenvNoCC.mkDerivation {
  pname = "yusei-magic";
  version = "unstable-2024-10-31";

  src = fetchurl {
    url = "https://raw.githubusercontent.com/tanukifont/YuseiMagic/d622b0ea84059a411a1344bd2f948d9e0df92a1b/fonts/ttf/YuseiMagic-Regular.ttf";
    hash = "sha256-ggmGFfOe2dpqjMxnS5AG5Jxw3Vt3WnoWl/a+3SLOJaI=";
  };

  dontUnpack = true;

  installPhase = ''
    runHook preInstall
    install -Dm644 "$src" "$out/share/fonts/truetype/YuseiMagic-Regular.ttf"
    runHook postInstall
  '';

  meta = {
    description = "Yusei Magic Japanese font";
    homepage = "https://github.com/tanukifont/YuseiMagic";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
  };
}
