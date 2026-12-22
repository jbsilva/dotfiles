###############################################################################
# Options
###############################################################################
# --- directories ---
setopt autocd            # Allow changing directories without `cd`
setopt auto_pushd        # `cd` pushes onto the stack, so `cd -` and `d` work
setopt pushd_ignore_dups # Dont push copies of the same dir on stack.
setopt pushd_minus       # Reference stack entries with "-".
setopt pushd_silent      # No stack dump after every cd
setopt pushd_to_home     # Bare `pushd` goes home, like bare `cd`
setopt cdable_vars       # `cd myvar` when myvar holds a path
setopt extended_glob

# `d` lists the stack; 1-9 jump to an entry.
alias d='dirs -v'
for _i in {1..9}; do alias "$_i"="cd -$_i"; done
unset _i

# --- interactive niceties ---
setopt interactive_comments # Allow `# comment` on the command line
setopt combining_chars      # Draw accented characters as one glyph
setopt rc_quotes            # 'Henry''s' instead of 'Henry'\''s'
unsetopt mail_warning

# --- job control ---
setopt long_list_jobs   # `jobs` in the long format
setopt auto_resume      # Resume a suspended job instead of starting a new one
unsetopt hup            # Background jobs survive the shell exiting
unsetopt check_jobs     # No "you have running jobs" nag on exit


###############################################################################
# History
###############################################################################
HISTFILE=~/.zsh_history
# HISTSIZE is the in-memory list, SAVEHIST is how much of it reaches HISTFILE,
# so SAVEHIST can never exceed HISTSIZE. These were 5000/10000, which silently
# capped the file at 5000 -- half of what SAVEHIST asked for.
HISTSIZE=20000
SAVEHIST=10000
setopt append_history         # Dont overwrite history
setopt extended_history       # Also record time and duration of commands.
setopt share_history          # Share history between multiple shells
setopt hist_expire_dups_first # Clear duplicates when trimming internal hist.
setopt hist_find_no_dups      # Dont display duplicates during searches.
setopt hist_ignore_dups       # Ignore consecutive duplicates.
setopt hist_ignore_all_dups   # Remember only one unique copy of the command.
setopt hist_reduce_blanks     # Remove superfluous blanks.
setopt hist_save_no_dups      # Omit older commands in favor of newer ones.
setopt hist_ignore_space      # A leading space keeps a command out of history.
setopt hist_verify            # Show `!!` expansions instead of running them.
