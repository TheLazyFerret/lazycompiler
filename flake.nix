{
  description = "C++ development flake.";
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
      #stdenv = pkgs.stdenv;
    } {
      name = "cpp";
      packages = with pkgs; [
        # Cplusplus tools.
        cmake 
        ninja
        clang-tools
        valgrind
        gdb
        lldb
        git

        # Cplus plus Libraries.
        boost
        
        # Nix tools.
        nixd
        nil
      ];
      shellHook = ''
      '';
    };
  };
}
