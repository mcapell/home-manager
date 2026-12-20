{ config, pkgs, lib, ... }:

let
    apps = pkgs.buildEnv {
      name = "home-manager-applications";
      paths = config.home.packages;
      pathsToLink = "/Applications";
    };
    appsDir = "${config.home.homeDirectory}/Applications/Home Manager Apps";
in
{
    home.username = "marc";
    home.homeDirectory = "/Users/marc";

    # Ships Herdr.app.
    home.packages = [ pkgs.unstable.herdr-desktop ];

    # Spotlight does not index symlinks into /nix/store, so copy the app
    # bundles instead of using Home Manager 24.11's symlinked directory.
    # Remove this when upgrading to a release with targets.darwin.copyApps.
    home.file."Applications/Home Manager Apps".enable = false;
    home.activation.copyApps = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      if [ -L "${appsDir}" ]; then
        run rm "${appsDir}"
      fi
      run mkdir -p "${appsDir}"
      run ${pkgs.rsync}/bin/rsync --archive --checksum --copy-unsafe-links \
        --delete --chmod=u+w --no-group --no-owner \
        ${apps}/Applications/ "${appsDir}/"
    '';

    imports = [
       ../common/terminal/index.nix 
       ../common/editor/index.nix 
       ../common/tools/index.nix 
       ../common/writing/index.nix 

       ../common/golang/index.nix 
       ../common/typescript/index.nix 

       ../common/productivity/index.nix
    ];
}
