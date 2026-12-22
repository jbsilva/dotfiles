###############################################################################
#                                Starship
###############################################################################
# Sourced from the cache written by _cached_init in the Completions section,
# rather than eval'd, so no shell forks starship to find out how to start it.
_cached_init starship starship starship init zsh


###############################################################################
#                                Zoxide
# Smarter cd that learns your habits. `z foo` jumps, `zi` picks interactively.
# Loaded after compinit so its completions register correctly.
###############################################################################
_cached_init zoxide zoxide zoxide init zsh


###############################################################################
#                                Atuin
# SQLite-backed shell history: records exit code, duration, cwd and session,
# and gives Ctrl-R a fuzzy search over all of it.
#
# Configured declaratively on the Nix machines, see
# nix/home/programs/atuin.nix
#
# Initialised here rather than by home-manager so it runs after the keybindings
# section and therefore claims Ctrl-R, and so non-Nix machines pick it up too.
#
# --disable-up-arrow keeps Up bound to zsh-history-substring-search, which
# matches on the prefix already typed. Ctrl-R is the full search.
###############################################################################
_cached_init atuin atuin atuin init zsh --disable-up-arrow

# The init helpers have no callers past this point.
unfunction _cached_init _cache_stale
unset _zinitcache _zcachekeys


###############################################################################
#                                Carapace
#
# Deliberately not enabled globally. `carapace _carapace zsh` compdefs itself
# onto ~400 commands, and it matches prefixes internally rather than consulting
# zsh's matcher-list, so those commands lose the case-insensitive, partial-word
# and substring matching configured in the completion section above --
# `ls nix/home/pack<TAB>` stops finding darwin-packages.nix. Prefix-only is the best it
# offers; CARAPACE_MATCH=CASE_INSENSITIVE recovers case but not substring.
#
# Almost everything worth completing already ships a zsh function (_ls, _git,
# _docker, _gh, _just, _cargo ...), which the matcher-list does apply to.
#
# For a tool that genuinely has no completion, enable it for that command only:
#   source <(carapace some-tool zsh)
###############################################################################
