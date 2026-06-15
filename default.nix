{ pkgs ? import <nixpkgs> {} }:

pkgs.runCommand "gothic-a1-nerd-font" {} ''
  if [ ! -d ${./GothicA1NerdFont} ]; then
    echo "ERROR: ${./GothicA1NerdFont} does not exist." >&2
    echo "Run ./fonts/generate-gothic-a1-nerd.sh first to generate the patched fonts." >&2
    exit 1
  fi

  mkdir -p $out/share/fonts/truetype
  cp ${./GothicA1NerdFont}/*.ttf $out/share/fonts/truetype/
''
