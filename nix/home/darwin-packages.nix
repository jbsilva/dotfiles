{ pkgs, ... }:
{
  # CLI and developer tools that only the Mac needs. What other machines need as
  # well is in common.nix. Homebrew has the GUI apps and the formulae that move
  # faster than nixpkgs, see ../darwin/homebrew.nix.
  home.packages = with pkgs; [
    # -------------------------------------------------------------------------
    # Nix workflow
    # -------------------------------------------------------------------------
    nh # friendlier darwin-rebuild/home-manager wrapper: `nh darwin switch .`
    nix-output-monitor # tree-structured build output (`nom`); nh uses it
    nvd # diffs two generations: shows exactly what a rebuild changed
    nix-tree # interactive dependency explorer for a store path
    nil # Nix language server
    nixd # Nix language server with flake-aware completion
    nixfmt # official Nix formatter
    statix # lints Nix for antipatterns
    deadnix # finds unused Nix bindings (e.g. an unused `pkgs` argument)

    # -------------------------------------------------------------------------
    # Secrets & safety
    # -------------------------------------------------------------------------
    gitleaks # secret scanner; run by the pre-commit hook
    age # modern, small file encryption
    sops # encrypted secrets in git, works with age

    # -------------------------------------------------------------------------
    # Modern replacements for classic tools
    # These do not shadow the originals; see .zshrc for the opt-in aliases.
    # -------------------------------------------------------------------------
    sd # sed for humans: literal strings by default, no escaping hell
    dust # visual `du`
    duf # readable `df`. Alternative: `dysk`
    btop # .zshrc aliases htop -> btop
    procs # `ps` with colour, tree view and search
    dua # interactive disk usage browser -- the terminal DaisyDisk
    ouch # one command to (de)compress any archive format
    hexyl # hex viewer
    chafa # renders images in the terminal; backs the `icat` alias
    zsh-patina # shell syntax highlighter; CLI for themes and `check`
    oath-toolkit # provides oathtool, behind the otp/otp8/otp8hex aliases

    # -------------------------------------------------------------------------
    # Git
    # -------------------------------------------------------------------------
    # lazygit     # Fork is the git UI
    # difftastic  # delta is the configured diff renderer
    jujutsu # `jj`: git-compatible VCS; skips git hooks, so run `just lint`
    # Not enabled, but worth a look one day:
    # gh-dash   # TUI dashboard of GitHub PRs and issues, reusing the gh auth

    # -------------------------------------------------------------------------
    # Navigation & fuzzy finding
    # -------------------------------------------------------------------------
    yazi # fast terminal file manager with previews

    # -------------------------------------------------------------------------
    # Data wrangling
    # -------------------------------------------------------------------------
    jless # pager for large JSON, like `less` for structured data
    jnv # interactive jq: build the filter with live preview of the result
    gron # flattens JSON into greppable lines
    csvlens # `less` for CSV -- paging, column align, search, no spreadsheet
    miller # awk/sed/cut for CSV, TSV and JSON, keeping the structure

    # -------------------------------------------------------------------------
    # Development
    # -------------------------------------------------------------------------
    just-lsp # language server; the VS Code extension expects it on $PATH
    watchexec # re-run a command when files change
    mprocs # run several long-running commands side by side in one terminal
    hyperfine # statistically sound benchmarking
    tokei # lines-of-code stats
    shfmt # shell script formatter
    # From nixpkgs rather than Homebrew, so `just lint` and the CI lint job run
    # the same build. Every other hook binary already comes from here, and the
    # workflow calls `nix shell nixpkgs#shellcheck`.
    shellcheck # shell script linter; run by the pre-commit hook
    stylua # Lua formatter
    ruff # Python linter/formatter
    typos # source-code spell checker
    actionlint # linter for GitHub Actions workflows
    # zizmor  # `uv tool install zizmor`: PyPI ships releases nixpkgs has not packaged yet
    prek # runs the git hooks in prek.toml; drop-in pre-commit replacement in Rust
    ast-grep # structural search & rewrite, by syntax tree rather than regex
    tealdeer # `tldr` client: practical examples instead of full man pages
    prettier # formats JS/TS, JSON, CSS, Markdown and YAML
    tailwindcss_4 # standalone Tailwind CSS v4 CLI (`tailwindcss`; unversioned `tailwindcss` is v3)
    openapi-generator-cli # generates clients and servers from an OpenAPI spec
    dotnetCorePackages.sdk_8_0-bin # .NET, prebuilt: the source build needs Swift, often uncached on darwin

    # -------------------------------------------------------------------------
    # Containers
    # Aimed at driving the dockerized Synology over SSH as much as local work.
    # -------------------------------------------------------------------------
    lazydocker # terminal UI for docker/compose
    dive # inspect a container image layer by layer
    ctop # top-like live metrics per container
    lnav # log navigator: merges/parses container and system logs

    # -------------------------------------------------------------------------
    # Synology / remote
    # -------------------------------------------------------------------------
    croc # send a file between two machines with a one-time code

    # -------------------------------------------------------------------------
    # Networking
    # -------------------------------------------------------------------------
    xh # ergonomic HTTP client (HTTPie-compatible, Rust-fast)
    hurl # HTTP requests as plain text files: chain, assert, run in CI
    trippy # traceroute and ping in one TUI; the tool for "why is the NAS slow"
    curlFull # curl with every optional protocol compiled in
    wget # non-interactive downloader
    mosh # SSH that survives roaming and suspend; for the NAS, `mosh-nix`
    iperf # bandwidth measurement between two hosts
    rsync # incremental file transfer

    # -------------------------------------------------------------------------
    # Infrastructure
    # -------------------------------------------------------------------------
    awscli2 # AWS CLI
    terraform
    opentofu # open-source Terraform fork, run as `tofu`
    terragrunt # Terraform wrapper: DRY configs and state locking
    tflint # Terraform linter
    hclfmt # formatter for HCL (Terraform, Terragrunt)

    # -------------------------------------------------------------------------
    # Languages & runtimes
    # -------------------------------------------------------------------------
    go
    nodejs_24
    pnpm # Node package manager with a shared content-addressed store

    # rustup, not a nixpkgs toolchain: only it honours rust-toolchain.toml and
    # offers nightly and `rustup target add`. Toolchains live in ~/.rustup,
    # outside Nix; `just rust-setup` bootstraps them and .zshrc puts
    # ~/.cargo/bin first so the shims win.
    rustup

    # -------------------------------------------------------------------------
    # Files, archives & media
    # -------------------------------------------------------------------------
    # the-unarchiver # MacPacker (Homebrew cask) covers archives
    file-rename # Perl `rename`: bulk renames by regex
    f3 # f3write and f3read catch fake-capacity flash cards; f3probe is Linux-only
    # yt-dlp        # via Homebrew: updates far more often than nixpkgs

    # -------------------------------------------------------------------------
    # Terminal & editors
    # -------------------------------------------------------------------------
    # tmux        # zellij is the multiplexer
    # wezterm     # Rex is the terminal
    # sesh        # session picker, only ever used via tmux
    glow # render markdown in the terminal
  ];
}
