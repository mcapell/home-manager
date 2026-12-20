{ config, pkgs, ... }:

let
    # Fedora's Vulkan drivers depend on Fedora libraries that the Nix app
    # cannot load. Use Nix Mesa for Herdr without changing the session.
    herdrDesktop = pkgs.symlinkJoin {
      name = "herdr-desktop";
      paths = [ pkgs.unstable.herdr-desktop ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram "$out/bin/herdr-app" \
          --set-default VK_DRIVER_FILES ${pkgs.unstable.mesa}/share/vulkan/icd.d
      '';
    };
in
{
    home.username = "marc";
    home.homeDirectory = "/home/marc";

    # Override Determinate Nix's system nixpkgs weekly path with this
    # channel-based configuration's matching nixpkgs release.
    nix.settings.nix-path =
      "nixpkgs=${config.home.homeDirectory}/.nix-defexpr/channels/nixpkgs";

    home.packages = with pkgs; [
        gcc
        libglvnd
        mesa
        gnumake

        nicotine-plus # music download
        herdrDesktop
        unstable.herdr-core # provides hc
    ];

    # Expose the launcher and icon in the user's XDG data directory so GNOME
    # can find them independently of the Nix profile symlink.
    xdg.dataFile = {
      "applications/herdr-app.desktop".source =
        "${pkgs.unstable.herdr-desktop}/share/applications/herdr-app.desktop";
      "icons/hicolor/scalable/apps/herdr-app.svg".source =
        "${pkgs.unstable.herdr-desktop}/share/icons/hicolor/scalable/apps/herdr-app.svg";
    };

    imports = [
       ../common/tools/index.nix
       ../common/terminal/index.nix
       ../common/editor/index.nix
       ../common/productivity/index.nix

       ../common/golang/index.nix
       ../common/rust/index.nix
       ../common/typescript/index.nix
       ../common/docker/index.nix
    ];
}

