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
  pname = "blc-diagram";
  version = "0.1.0";
  src = ./.;
  buildInputs = [ ghcEnv ];
  buildPhase = ''
    runHook preBuild
    cp ${aitSrc}/Lambda.lhs ${aitSrc}/AIT.lhs .
    ghc -O2 --make src/Main.lhs -o blc-diagram
    runHook postBuild
  '';
  installPhase = ''
    runHook preInstall
    mkdir -p $out/bin
    cp blc-diagram $out/bin/
    runHook postInstall
  '';
}
