{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";

    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    # Pinned to the 0.57.0 build that is installed: newer builds keep failing on this
    # machine because of bad RAM (rustc crashes on bit flips), not upstream bugs.
    # Unpin (drop the /rev) once the memory is replaced.
    solidcraft.url = "github:tangency-labs/solidcraft/62aa6c14b6c7f3fa3cd3727312bb228c7a5f33a8";

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim.url = "github:rapprocks/nixvim/main";
  };

  outputs = inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);
}
