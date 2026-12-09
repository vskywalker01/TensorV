{
  description = "LaTeX automatic compilation environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };

      tex = pkgs.texlive.combine {
        inherit (pkgs.texlive)
          scheme-medium
          latexmk
          collection-latexrecommended
          collection-latexextra
          collection-fontsrecommended
          collection-bibtexextra
          collection-langitalian;
      };
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        packages = [
          tex
          pkgs.inotify-tools
          gnumake
        ];

        shellHook = ''
            echo "Latex environment ready"    
        '';

        buildInputs = [ ];

        shellInit = ''
        '';
      };
    };
}

