{
  lib,
  stdenv,
  fetchurl,
  aspell,
  aspellDicts,
}:

stdenv.mkDerivation {
  pname = "aspell-dict-en-computers";
  version = "0-unstable-2017-11-12";

  src = fetchurl {
    url = "https://gist.githubusercontent.com/tjni/f5de9d2fc08dd1c6f5ba0269818b3b09/raw/46f86a86f25aeb49a674bbd8d266c8b87819832d/computer.dic";
    hash = "sha256-S3Bti4uMUl5wNM5WWdNu8O3LWl7q9lcNCzlVths78+8=";
  };

  strictDeps = true;
  nativeBuildInputs = [ aspell ];
  propagatedUserEnvPackages = [ aspellDicts.en ];

  dontUnpack = true;

  # Aspell can't handle multiple data-dirs, so copy everything it might need
  buildPhase = ''
    runHook preBuild
    cp -a ${aspell}/lib/aspell/* ${aspellDicts.en}/lib/aspell/* .
    export ASPELL_CONF="data-dir $(pwd)"
    awk -F'\t' '{print $1}' $src | sort | uniq | grep -a -v '#' \
      | aspell create --dont-validate-words --lang=en master ./en-computers.rws
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dt $out/lib/aspell en-computers.rws
    runHook postInstall
  '';

  meta = {
    description = "Aspell dictionary for English Computer Jargon";
    # Original: https://mrsatterly.com/spelling.html (computer.dic at
    # https://mrsatterly.com/computer.dic). The domain is dead and now serves
    # a gambling site, so the dictionary is fetched from a mirror gist instead
    # (see NixOS/nixpkgs#192590).
    homepage = "https://gist.github.com/tjni/f5de9d2fc08dd1c6f5ba0269818b3b09";
    license = lib.licenses.wtfpl;
    platforms = lib.platforms.all;
  };
}
