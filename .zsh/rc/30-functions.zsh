###############################################################################
# More Functions
###############################################################################

# Colorful messages
function iHeader()     { echo -e "\033[1m$@\033[0m";  }
function iStep()       { echo -e "  \033[1;33m➜\033[0m $@"; }
function iFinishStep() { echo -e "  \033[1;32m✔\033[0m $@"; }
function iGood()       { echo -e "    \033[1;32m✔\033[0m $@"; }
function iBad()        { echo -e "    \033[1;31m✖\033[0m $@"; }

# Every file in ~/.zsh/functions defines the function it is named after. zsh
# reads the file at the first call, so a new helper needs no line here and costs
# nothing at startup. -U keeps the aliases of this shell out of the definition.
#
# Glob qualifiers: N = null_glob (no error when nothing matches), . = plain files.
_fn_files=("$HOME"/.zsh/functions/*(N.))
(( $#_fn_files )) && autoload -Uz $_fn_files
unset _fn_files
