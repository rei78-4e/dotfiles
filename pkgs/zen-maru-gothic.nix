{
  lib,
  stdenvNoCC,
  fetchurl,
}:

let
  baseUrl = "https://raw.githubusercontent.com/googlefonts/zen-marugothic/553c872b216d1290e2902a466edcdc9682f0df6a/fonts/ttf";

  fonts = {
    light = fetchurl {
      url = "${baseUrl}/ZenMaruGothic-Light.ttf";
      hash = "sha256-xOb6EP9RffN8sMEwOP4oE/PEev5ld/pKVXMgDkUIssE=";
    };
    regular = fetchurl {
      url = "${baseUrl}/ZenMaruGothic-Regular.ttf";
      hash = "sha256-oMC1NUPgmTriIl5inIM/PVFJWtMXIGlP8RLOTOEREe8=";
    };
    medium = fetchurl {
      url = "${baseUrl}/ZenMaruGothic-Medium.ttf";
      hash = "sha256-PP25ihNXHt4X/Mdp9Qk6l8OLgKe5sqt1Sia02CIJKzs=";
    };
    bold = fetchurl {
      url = "${baseUrl}/ZenMaruGothic-Bold.ttf";
      hash = "sha256-/iRCa5yLVSOgFGqCNchnTszwSTrzVKU+yJXDWW2et0U=";
    };
    black = fetchurl {
      url = "${baseUrl}/ZenMaruGothic-Black.ttf";
      hash = "sha256-a9dP52zTnuDsGHdcNmHYRTQ/s/b4+gmjB2Y4QXuvdB8=";
    };
  };
in
stdenvNoCC.mkDerivation {
  pname = "zen-maru-gothic";
  version = "unstable-2024-08-02";

  dontUnpack = true;

  installPhase = ''
    runHook preInstall
    install -Dm644 ${fonts.light} "$out/share/fonts/truetype/ZenMaruGothic-Light.ttf"
    install -Dm644 ${fonts.regular} "$out/share/fonts/truetype/ZenMaruGothic-Regular.ttf"
    install -Dm644 ${fonts.medium} "$out/share/fonts/truetype/ZenMaruGothic-Medium.ttf"
    install -Dm644 ${fonts.bold} "$out/share/fonts/truetype/ZenMaruGothic-Bold.ttf"
    install -Dm644 ${fonts.black} "$out/share/fonts/truetype/ZenMaruGothic-Black.ttf"
    runHook postInstall
  '';

  meta = {
    description = "Zen Maru Gothic Japanese rounded font";
    homepage = "https://github.com/googlefonts/zen-marugothic";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
  };
}
