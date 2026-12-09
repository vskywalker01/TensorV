{
  description = "LaTeX automatic compilation environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };

    in
    {
      devShells.${system}.default = pkgs.mkShell {
        packages = [
          pkgs.texliveMedium
          pkgs.inotify-tools
          pkgs.gnumake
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

