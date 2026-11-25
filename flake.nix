{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfreePredicate = pkg: nixpkgs.lib.getName pkg == "osu-lazer-bin";
      };
      info = nixpkgs.lib.importJSON ./info.json;
      osu =
        stream:
        pkgs.osu-lazer-bin.overrideAttrs {
          inherit (info.${stream}) version;
          src = pkgs.fetchurl {
            url = "https://github.com/ppy/osu/releases/download/${info.${stream}.version}/osu.AppImage";
            inherit (info.${stream}) hash;
          };
        };
    in
    {
      packages.${system} = {
        default = self.packages.${system}.lazer;
        lazer = osu "lazer";
        tachyon = osu "tachyon";
      };
    };
}
