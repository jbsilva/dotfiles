###############################################################################
#                                Completions
###############################################################################
# /usr/local is Intel Homebrew's prefix; Apple Silicon uses /opt/homebrew. On
# the Nix machines zsh-completions comes from nixpkgs (see the home-manager zsh
# module), so this is only for the non-Nix ones.
for _fp in /usr/local/share/zsh-completions /opt/homebrew/share/zsh-completions; do
  [[ -d $_fp ]] && fpath=($_fp $fpath)
done
unset _fp
fpath=($HOME/.zsh/completions $fpath)

# --- tool-generated completions ----------------------------------------------
#
# `eval "$(some-tool completion zsh)"` is the documented way to install these,
# but it makes every shell fork the tool and then *parse* the generated
# function. Parsing is the expensive half: 143 ms for pixi and 87 ms for uv,
# measured with `zsh -i -x` and PS4 timestamps.
#
# Written into a directory on $fpath instead, so compinit autoloads each one
# the first time that command is completed and startup pays nothing. Each file
# is regenerated only when its tool changes; see cache freshness below.
_zcompcache="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/completions"
# chmod because DSM gives every new directory under a home an inherited
# Synology ACL and renders it as mode 0777, whatever the umask. compinit reads
# those POSIX bits, finds an fpath directory the world can write and stops to
# ask. The ACL grants everyone traverse alone, so the bits are what is wrong,
# not the access. Both this directory and its parent are audited, and one
# mkdir -p creates the pair. A no-op on every other machine, and on the first
# run alone.
[[ -d $_zcompcache ]] ||
  { mkdir -p "$_zcompcache" && chmod go-w "$_zcompcache" "${_zcompcache:h}" }
fpath=("$_zcompcache" $fpath)

# --- cache freshness ---------------------------------------------------------
#
# What decides that a cached file is stale is the resolved path of the binary it
# came from, not that binary's mtime.
#
# Do not reach for an mtime test here, natural as it looks. Everything Nix
# installs is a symlink into /nix/store, and every file in the store carries
# mtime 1970-01-01, so a cache file written today is forever newer than the
# binary it came from and an upgrade is never noticed. The resolved path does
# work: a store path carries the package hash, Homebrew's Cellar path carries
# the version, and a self-installed binary such as uv moves on update, so `:A`
# plus this test covers all three.
#
# The key is kept beside the cache rather than inside it, because line 1 of a
# completion file is its `#compdef` tag and compinit reads it there. This
# directory is deliberately not on $fpath: compinit stats every file it finds.
_zcachekeys="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/cache-keys"
[[ -d $_zcachekeys ]] || mkdir -p "$_zcachekeys"

# _cache_stale <name> <key>: true when the stored key differs from <key>.
function _cache_stale() {
  local cached=
  [[ -s $_zcachekeys/$1 ]] && IFS= read -r cached < "$_zcachekeys/$1"
  [[ $cached != $2 ]]
}

# Set when a completion is (re)written, so compinit below rebuilds its dump
# instead of reusing a cached one that predates the new file.
_zcomp_fresh=0
function _gen_completion() {
  local name=$1 bin=$2
  shift 2
  (( $+commands[$bin] )) || return 0
  local out="$_zcompcache/_$name" key="${commands[$bin]:A}"
  [[ -s $out ]] && ! _cache_stale "comp-$name" "$key" && return 0
  if "$@" >| "$out" 2>/dev/null; then
    print -r -- "$key" >| "$_zcachekeys/comp-$name"
    _zcomp_fresh=1
  else
    rm -f "$out" "$_zcachekeys/comp-$name"
  fi
}

_gen_completion uv uv uv generate-shell-completion zsh
_gen_completion uvx uvx uvx --generate-shell-completion zsh
_gen_completion pixi pixi pixi completion --shell zsh

unfunction _gen_completion
unset _zcompcache

# --- cached tool init --------------------------------------------------------
#
# `eval "$(some-tool init zsh)"` forks the tool on every shell and then parses
# what it printed. The output only changes when the binary does, so write it out
# once and source the file after that. Same idea as the completion cache above,
# and the same freshness test.
#
# Used by starship, zoxide and atuin further down, where each is initialised in
# the order its keybindings need. Measured over a bare `zsh -f -c exit` of
# 4.2 ms, for those three plus mise: 46.8 ms of evals against 27.5 ms of source.
#
# No zcompile: `source <path>` does not look for a .zwc. That lookup happens for
# autoloaded functions and for files reached through $fpath, and an explicit
# path is neither, so a .zwc beside these would never be read. The saving here
# is the fork, not the parse.
_zinitcache="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/init"
[[ -d $_zinitcache ]] || mkdir -p "$_zinitcache"

# _cached_init <name> <bin> <command to generate the init snippet...>
function _cached_init() {
  local name=$1 bin=$2
  shift 2
  (( $+commands[$bin] )) || return 1
  local out="$_zinitcache/$name.zsh" key="${commands[$bin]:A}"
  if [[ ! -s $out ]] || _cache_stale "init-$name" "$key"; then
    if ! "$@" >| "$out" 2>/dev/null; then
      rm -f "$out" "$_zcachekeys/init-$name"
      return 1
    fi
    print -r -- "$key" >| "$_zcachekeys/init-$name"
  fi
  source "$out"
}

# compinit is the single most expensive step in zsh startup because it stats
# every file in $fpath. Rebuild the dump at most once a day and use the cached
# dump (-C skips the security audit) the rest of the time.
autoload -Uz compinit
_zcompdump="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump-${ZSH_VERSION}"
mkdir -p "${_zcompdump:h}"
# Glob qualifiers: N = null_glob, mh-24 = modified less than 24 hours ago. An
# array, because a glob inside [[ ]] needs extended_glob, which is not set yet.
_zcomp_recent=($_zcompdump(N.mh-24))
if (( ! _zcomp_fresh && $#_zcomp_recent )); then
  compinit -C -d "$_zcompdump"
else
  compinit -d "$_zcompdump"
  # compinit leaves an up-to-date dump alone, so mark it as checked today.
  touch "$_zcompdump"
  # Compile the dump so subsequent shells load bytecode instead of parsing it.
  { zcompile -R -- "$_zcompdump" } &!
fi
unset _zcompdump _zcomp_fresh _zcomp_recent
