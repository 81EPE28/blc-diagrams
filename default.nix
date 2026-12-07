{ system ? builtins.currentSystem }:
let
  inputs = import ./nix/tamal { inherit system; };
  pkgs = import inputs.nixpkgs { inherit system; };
  aitSrc = pkgs.fetchFromGitHub {
    owner = "tromp";
    repo = "AIT";
    rev = "master";
    hash = "sha256-tjt4eLOmuXWJudhWNpol+XB8+uX6ucgFahWtP4h9zRs=";
  };
  ghcEnv = pkgs.ghc.withPackages (ps: [ ps.dlist ps.array ps.mtl ]);
in
pkgs.stdenv.mkDerivation {
  pname = "blc-diagram-cli";
  version = "0.2.0";
  src = ./.;
  nativeBuildInputs = [ ghcEnv pkgs.pkg-config ];
  buildInputs = [ pkgs.zlib ];
  buildPhase = ''
    runHook preBuild
    make AIT_DIR=${aitSrc}
    runHook postBuild
  '';
  installPhase = ''
    runHook preInstall
    mkdir -p $out/bin
    cp blc-diagram blc-png $out/bin/
    runHook postInstall
  '';
}
