{
  description = "Odin development flake.";
  inputs = {
    nixpkgs-unstable.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
  };

  outputs = { self, nixpkgs-unstable }:
  let 
    system = "x86_64-linux";
    pkgs = nixpkgs-unstable.legacyPackages.${system};
  in
  {
    devShells.${system}.default = pkgs.mkShell.override {
      stdenv = pkgs.clangStdenv;
    } {
      name = "odin";
      packages = with pkgs; [
        # Odin language stuff.
        odin
        lldb
        git
        valgrind
        
        # Nix tools.
        nixd
        nil
      ];
      shellHook = ''
      '';
    };
  };
}
