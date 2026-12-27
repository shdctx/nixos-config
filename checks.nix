# `nix flake check` runs these, and so does CI.
{ self, pkgs }:
let
  inherit (pkgs) lib;

  # Runs `Hyprland --verify-config` on each host's generated config, so a
  # mistake in hyprland.lua fails CI instead of breaking the desktop
  hyprlandChecks = lib.concatMapAttrs (
    name: host:
    let
      inherit (host) config;
      homeFiles = config.home-manager.users.${config.my.user.name}.home-files;
    in
    lib.optionalAttrs config.my.desktop.hyprland.enable {
      "hyprland-config-${name}" = pkgs.runCommandLocal "check-hyprland-config-${name}" { } ''
        export HOME=$TMPDIR XDG_RUNTIME_DIR=$TMPDIR XDG_CONFIG_HOME=$TMPDIR/config
        mkdir -p $XDG_CONFIG_HOME
        cp -rL ${homeFiles}/.config/hypr $XDG_CONFIG_HOME/
        ${lib.getExe' config.programs.hyprland.package "Hyprland"} --verify-config \
          --config $XDG_CONFIG_HOME/hypr/hyprland.lua
        touch $out
      '';
    }
  ) self.nixosConfigurations;
in
{
  formatting = pkgs.runCommandLocal "check-formatting" { nativeBuildInputs = [ pkgs.nixfmt ]; } ''
    find ${self} -name '*.nix' -exec nixfmt --check {} +
    touch $out
  '';

  # Finds unused code (let bindings, function arguments)
  deadnix = pkgs.runCommandLocal "check-deadnix" { nativeBuildInputs = [ pkgs.deadnix ]; } ''
    deadnix --fail --no-lambda-pattern-names ${self}
    touch $out
  '';
}
// hyprlandChecks
