#!/usr/bin/env zsh
#
# Assertions run inside an interactive zsh that has already sourced ~/.zshrc.
# Used by scripts/test-shell-docker.sh to check the shell config on platforms
# that are not this MacBook (WSL, Synology DSM, plain Linux).
#
# Exits non-zero if any required check fails. Checks that depend on optional
# packages report as "skip" rather than failing, because the whole point of the
# portable plugin loader is that a machine with none of them still works.

emulate -L zsh
setopt no_unset

typeset -i failures=0

pass() { print -r -- "  ok    $1" }
fail() { print -r -- "  FAIL  $1"; (( failures++ )) }
skip() { print -r -- "  skip  $1" }

expect_platform="${1:-}"

print -r -- "--- platform ---"
if [[ -n $expect_platform ]]; then
  if [[ $DOTFILES_PLATFORM == $expect_platform ]]; then
    pass "DOTFILES_PLATFORM = $DOTFILES_PLATFORM"
  else
    fail "DOTFILES_PLATFORM = ${DOTFILES_PLATFORM:-<unset>}, expected $expect_platform"
  fi
else
  pass "DOTFILES_PLATFORM = ${DOTFILES_PLATFORM:-<unset>}"
fi

print -r -- "--- functions defined by .zshrc ---"
for fn in extract up addToPathStart addToPathEnd; do
  (( $+functions[$fn] )) && pass "$fn" || fail "$fn is not defined"
done

print -r -- "--- every file in ~/.zsh/functions autoloads ---"
# +X loads the file without calling the function. A file whose name does not
# match its function leaves the stub in place, or a body that defines another
# function and does nothing on the first call.
typeset fn_file fn_name
typeset -a fn_bad=()
for fn_file in ~/.zsh/functions/*(.); do
  fn_name=${fn_file:t}
  if (( ! $+functions[$fn_name] )) || ! autoload +X -Uz $fn_name 2>/dev/null \
    || ! grep -qE "^(function )?${fn_name} *\\(\\)" $fn_file; then
    fn_bad+=($fn_name)
  fi
done
(( $#fn_bad == 0 )) && pass "all functions load" || fail "do not load: $fn_bad"

print -r -- "--- zle widgets ---"
(( $+widgets[edit-command-line] )) && pass "edit-command-line" \
  || fail "edit-command-line widget missing"

print -r -- "--- optional plugins (skip = not installed on this image) ---"
(( $+functions[_zsh_autosuggest_start] )) && pass "zsh-autosuggestions" \
  || skip "zsh-autosuggestions not installed"
(( $+functions[_zsh_highlight] )) && pass "zsh-syntax-highlighting" \
  || skip "zsh-syntax-highlighting not installed"
(( $+widgets[history-substring-search-up] )) && pass "history-substring-search" \
  || skip "zsh-history-substring-search not installed"

print -r -- "--- a fresh interactive shell starts silently ---"
# Every check above asks "is this defined", which a shell that printed three
# errors on the way up still answers yes to. This catches the errors: a clean
# start writes nothing to stderr. Run as a child so the assertion is about a
# shell starting from scratch, not the one already running this script.
#
# This only holds in the container images, which is the only place this script
# runs. On the Mac, `fzf --zsh` restores the full option list through `eval`,
# and `zle` cannot be set without a terminal, so a tty-less start there prints
# "can't change option: zle" twice from inside fzf's own integration. A real
# terminal never sees it.
typeset startup_stderr
startup_stderr="$(zsh -i -c exit 2>&1 >/dev/null)"
if [[ -z $startup_stderr ]]; then
  pass "no output on stderr during startup"
else
  fail "startup wrote to stderr:"
  print -r -- "$startup_stderr" | sed 's/^/          | /'
fi

print -r -- "--- \$PATH is de-duplicated ---"
typeset -i dupes
dupes=$(print -rl -- $path | sort | uniq -d | wc -l)
(( dupes == 0 )) && pass "no duplicate PATH entries" \
  || fail "$dupes duplicate PATH entries"

print -r -- "--- terminfo ---"
# Both halves of it: the search path .zshenv widens, and the .zshrc fallback for
# whatever is still unresolved.
[[ ":${TERMINFO_DIRS:-}:" == *":$HOME/.terminfo:"* ]] \
  && pass "~/.terminfo is on \$TERMINFO_DIRS" \
  || fail "~/.terminfo is not on \$TERMINFO_DIRS (${TERMINFO_DIRS:-<unset>})"
zmodload zsh/terminfo
(( ${#terminfo} )) && pass "\$TERM=$TERM resolves to a terminfo entry" \
  || fail "\$TERM=$TERM has no terminfo entry, so this shell has no line editor"

# A $TERM that resolves nowhere. The check above cannot see this: .zshrc has
# already repaired $TERM, and its child inherits the repaired value.
#
# Via `env`, not a `TERM=... cmd` prefix: $TERM is special, so the prefix form
# would re-run terminal setup in *this* shell and report the failure from here.
typeset -a unknown_term_out
unknown_term_out=(
  "$(env -u TERMINFO_DIRS TERM=nonexistent-term-xyz zsh -i -c 'zmodload zsh/terminfo; print -rn -- "$TERM ${#terminfo}"' 2>/dev/null)"
  "$(env -u TERMINFO_DIRS TERM=nonexistent-term-xyz zsh -i -c exit 2>&1 >/dev/null)"
)
if [[ $unknown_term_out[1] == "nonexistent-term-xyz "* ]]; then
  fail "an unresolvable \$TERM was left in place: no line editor"
elif [[ $unknown_term_out[1] != *" 0" ]]; then
  pass "an unresolvable \$TERM falls back to ${unknown_term_out[1]% *}"
else
  fail "an unresolvable \$TERM resolved to nothing: ${unknown_term_out[1]}"
fi
if [[ -z $unknown_term_out[2] ]]; then
  pass "an unresolvable \$TERM starts silently"
else
  fail "an unresolvable \$TERM wrote to stderr:"
  print -r -- "$unknown_term_out[2]" | sed 's/^/          | /'
fi

case $DOTFILES_PLATFORM in
synology)
  print -r -- "--- synology ---"
  [[ -n ${SYNO_VOLUME:-} ]] && pass "SYNO_VOLUME=$SYNO_VOLUME" || fail "SYNO_VOLUME unset"
  (( $+aliases[syno-services] )) && pass "DSM aliases" || fail "DSM aliases missing"
  if [[ -d /opt/bin ]]; then
    # $HOME/bin outranks Entware, and Entware outranks DSM's own tools.
    [[ $path[1] == $HOME/bin ]] && pass "\$HOME/bin is first in PATH" \
      || fail "\$HOME/bin is not first in PATH (got $path[1])"
    [[ ${path[(i)/opt/bin]} -lt ${path[(i)/usr/bin]} ]] \
      && pass "/opt/bin comes before /usr/bin" \
      || fail "/opt/bin does not come before /usr/bin"
    if [[ -d /opt/share/terminfo ]]; then
      [[ ":${TERMINFO_DIRS:-}:" == *":/opt/share/terminfo:"* ]] \
        && pass "Entware terminfo is on \$TERMINFO_DIRS" \
        || fail "Entware terminfo is not on \$TERMINFO_DIRS (${TERMINFO_DIRS:-<unset>})"
    else
      skip "Entware terminfo not present"
    fi
  else
    skip "Entware (/opt/bin) not present"
  fi
  ;;
wsl)
  print -r -- "--- wsl ---"
  (( $+aliases[explorer] )) && pass "interop aliases" || fail "interop aliases missing"
  # Windows PATH entries must have been stripped, except the allowed ones.
  typeset -i bad
  bad=0
  for d in $path; do
    case $d in
      /mnt/c/Windows|/mnt/c/Windows/System32) ;;
      /mnt/*) (( bad++ )) ;;
    esac
  done
  (( bad == 0 )) && pass "stray Windows PATH entries removed" \
    || fail "$bad Windows PATH entries left in \$PATH"
  ;;
esac

print -r -- ""
if (( failures )); then
  print -r -- "FAILED: $failures check(s)"
  exit 1
fi
print -r -- "All checks passed."
