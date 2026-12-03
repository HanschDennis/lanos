{
  description = "Games of our LAN group";

  inputs.lanos.url = "github:acidg/lanos";

  outputs =
    { self, lanos }:
    lanos.lib.mkGroup {
      inherit self;
      name = "my-group";
      library = {
        # Output of `nix key convert-secret-to-public` for the library's signing key.
        publicKey = "my-group-1:replace-me";
      };
      games = [
        # ./games/some-game
      ];
    };
}
