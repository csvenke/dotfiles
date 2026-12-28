final: prev:

let
  inherit (prev)
    lib
    fetchFromGitHub
    fetchNpmDeps
    fetchurl
    makeWrapper
    symlinkJoin
    callPackage
    pi-coding-agent
    ;

  inherit (callPackage ./utils.nix { })
    mkGitHubPiExtension
    mkLocalPiExtension
    extensionFlags
    ;

  piExtensions = [
    (mkGitHubPiExtension {
      pname = "pi-direnv";
      owner = "edmundmiller";
      repo = "dotfiles";
      rev = "3c0c1b34c029661aea823558147176244c8c6849";
      rootDir = "packages/pi-packages/pi-direnv";
      hash = "sha256-IXRocuhYxquKnrYOcNpIzorSwdsfQc8boOelpT668/E=";
    })
    (mkGitHubPiExtension {
      pname = "pi-subagents";
      version = "0.91.0";
      owner = "nicobailon";
      repo = "pi-subagents";
      hash = "sha256-OuqiWwfX6fuO5z1Bfimtv2mIvp8nAeCdeSPVGcCB+UE=";
    })
    (mkLocalPiExtension {
      npmRoot = ./pi-tidy;
    })
  ];

  pi-pinned = pi-coding-agent.overrideAttrs (old: rec {
    version = "1.12.0";
    src = fetchFromGitHub {
      owner = "earendil-works";
      repo = "pi";
      tag = "v1.12.0";
      hash = "sha256-ivbJVyL22LtbPofPM7DuOa0G54Vq6iHL6gAtwnRBVfk=";
    };
    npmDeps = fetchNpmDeps {
      inherit src;
      name = "pi-coding-agent-${version}-npm-deps";
      hash = "sha256-JWqS+tRJQpaG5Jnb2+8ECpWKoDSmLWl4WOYA3ngzqqQ=";
    };
    modelData = fetchurl {
      url = "https://registry.npmjs.org/@earendil-works/pi-ai/-/pi-ai-1.12.0.tgz";
      hash = "sha256-3qgR1nWpa3LXD3V+3Vzp/dV8MUt/qiAqxXDSZFMonAM=";
    };
  });

in
{
  pi-coding-agent = symlinkJoin {
    name = "pi-coding-agent";
    paths = [ pi-pinned ];
    nativeBuildInputs = [ makeWrapper ];
    postBuild = ''
      rm $out/bin/pi
      makeWrapper ${lib.getExe pi-pinned} $out/bin/pi \
        ${extensionFlags piExtensions}
    '';
    meta = pi-pinned.meta;
  };
}
