{
  lib,
  stdenvNoCC,
  fetchurl,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "arturia-software-center-installer";
  version = "2.13.0.3440";

  src = fetchurl {
    url = "https://dl.arturia.net/products/asc/soft/Arturia_Software_Center__${lib.replaceStrings ["."] ["_"] finalAttrs.version}.exe";
    hash = "sha256-ryPasX5DU/SX2FYQ/EFeUG2Qo2R2p3/CJjRrOfwBdY4=";
  };

  dontUnpack = true;

  installPhase = ''
    runHook preInstall
    install -Dm644 "$src" "$out/share/arturia-software-center-installer/Arturia_Software_Center.exe"
    runHook postInstall
  '';

  meta = {
    description = "Installer for Arturia Software Center";
    homepage = "https://www.arturia.com/support/downloads-manuals/product/asc";
    license = lib.licenses.unfree;
    sourceProvenance = [lib.sourceTypes.binaryNativeCode];
    platforms = lib.platforms.all;
  };
})
