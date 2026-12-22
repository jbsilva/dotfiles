{
  description = "macOS (nix-darwin) and Linux (home-manager) configurations";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    # Prebuilt nix-index database, refreshed weekly upstream. Without it,
    # `nix-index` has to crawl all of nixpkgs locally, which takes hours.
    nix-index-database.url = "github:nix-community/nix-index-database";
    nix-index-database.inputs.nixpkgs.follows = "nixpkgs";

    # nix-homebrew pins brew to a release tag, and `nix flake update` never
    # moves a tag. The floating core and cask taps then outrun it, and
    # `brew bundle` fails on formulae the old brew cannot read. Following
    # brew's main branch here lets `just update` move brew with the taps.
    # nix-homebrew still labels the package with the tag from its own lock.
    brew-src = {
      url = "github:Homebrew/brew/main";
      flake = false;
    };
    nix-homebrew = {
      url = "github:zhaofengli/nix-homebrew";
      inputs.brew-src.follows = "brew-src";
    };

    homebrew-core = {
      url = "github:homebrew/homebrew-core";
      flake = false;
    };
    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };
    # AeroSpace
    homebrew-nikitabobko = {
      url = "github:nikitabobko/homebrew-tap";
      flake = false;
    };
    # Docker (sbx)
    homebrew-docker = {
      url = "github:docker/homebrew-tap";
      flake = false;
    };
    # Whisky (fork of the archived upstream, which had no tap of its own)
    homebrew-frankea = {
      url = "github:frankea/homebrew-whisky";
      flake = false;
    };
    # ntfs-3g-mac. homebrew-core dropped the FUSE formulae, and this tap keeps
    # them, with bottles. The formula itself is commented out in
    # darwin/homebrew.nix; the tap stays so turning it back on is a one-file
    # change there.
    homebrew-gromgit = {
      url = "github:gromgit/homebrew-fuse";
      flake = false;
    };
    # fuse-t-sshfs. The fuse-t cask itself comes from homebrew/cask.
    homebrew-macos-fuse-t = {
      url = "github:macos-fuse-t/homebrew-cask";
      flake = false;
    };
    # Proton Pass CLI (pass-cli)
    homebrew-protonpass = {
      url = "github:protonpass/homebrew-tap";
      flake = false;
    };

    # A collection of `git-*` scripts, packaged in darwin/git-extra-commands.nix.
    #
    # An input rather than a `fetchFromGitHub` with a rev and a hash in the
    # module: Renovate cannot compute a fixed-output hash, so that form can only
    # be bumped by hand. flake.lock carries both, so `just update` moves it.
    git-extra-commands = {
      url = "github:unixorn/git-extra-commands";
      flake = false;
    };

    # Converts CBZ comics to KFX, packaged in darwin/cbz2scribecolor.nix. An
    # input for the same reason as git-extra-commands above.
    cbz2scribecolor = {
      url = "github:vertiman/CBZ2ScribeColor";
      flake = false;
    };

    # Decrypts the sops files in ../secrets/ at activation. See secrets/README.md.
    sops-nix.url = "github:Mic92/sops-nix";
    sops-nix.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    {
      self,
      nixpkgs,
      nix-darwin,
      nix-homebrew,
      home-manager,
      nix-index-database,
      homebrew-core,
      homebrew-cask,
      homebrew-nikitabobko,
      homebrew-docker,
      homebrew-frankea,
      homebrew-gromgit,
      homebrew-macos-fuse-t,
      homebrew-protonpass,
      git-extra-commands,
      cbz2scribecolor,
      sops-nix,
      ...
    }:
    let
      specialArgs = {
        inherit self nixpkgs;
        homebrewCore = homebrew-core;
        homebrewCask = homebrew-cask;
        homebrewNikitabobko = homebrew-nikitabobko;
        homebrewDocker = homebrew-docker;
        homebrewFrankea = homebrew-frankea;
        homebrewGromgit = homebrew-gromgit;
        homebrewMacosFuseT = homebrew-macos-fuse-t;
        homebrewProtonpass = homebrew-protonpass;
        gitExtraCommandsSrc = git-extra-commands;
        cbz2scribecolorSrc = cbz2scribecolor;
      };

      # A standalone home-manager configuration, for the machines that run
      # neither NixOS nor nix-darwin. They share this flake, and so flake.lock,
      # with the MacBook.
      #
      # Applied on the machine itself, or through the `just nas-switch` family:
      #   nix build ~/dotfiles/nix#homeConfigurations.\"julio@HOST\".activationPackage
      #   ./result/activate -b hm-bak
      mkHome =
        module:
        home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages."x86_64-linux";
          modules = [ module ];
        };

      # The machines that work on this repo: the MacBook, and WSL and CI.
      forEachSystem = nixpkgs.lib.genAttrs [
        "aarch64-darwin"
        "x86_64-linux"
      ];
    in
    {
      # The tools behind the git hooks. The .envrc at the repo root loads it
      # through direnv, and the CI lint job runs prek inside it.
      devShells = forEachSystem (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShellNoCC { packages = import ./lint-tools.nix pkgs; };
        }
      );

      # Update:  nix flake update
      # Rebuild: sudo darwin-rebuild --show-trace switch --flake .#M4
      # GC and store optimisation are handled automatically by nix.gc and nix.optimise.
      darwinConfigurations.M4 = nix-darwin.lib.darwinSystem {
        inherit specialArgs;
        modules = [
          ./darwin
          nix-homebrew.darwinModules.nix-homebrew
          home-manager.darwinModules.home-manager
          nix-index-database.darwinModules.nix-index
          sops-nix.darwinModules.sops
        ];
      };

      homeConfigurations = {
        # The Synology boxes, named after their hostnames: the RS2423+ and the
        # DS1522+. Single-user Nix, DSM rather than a distribution, and a store
        # on a bind-mounted volume. Both import home/synology.nix,
        # which carries the shims DSM needs.
        "julio@nas" = mkHome ./home/nas.nix;
        "julio@bkp" = mkHome ./home/bkp.nix;

        # Ubuntu under WSL on the work machine: ordinary x86_64 Linux with Nix.
        "julio@wsl" = mkHome ./home/wsl.nix;
      };
    };
}
