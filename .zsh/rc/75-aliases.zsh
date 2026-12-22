###############################################################################
# Aliases
###############################################################################
# alias sudo='sudo '
alias please='sudo $(fc -ln -1)' # Last command with sudo

alias list='du -shc *'
alias listh='du -shc * | sort -h'

alias back='cd "$OLDPWD"'
alias ..='cd ../'
alias ...='cd ../../'
alias ....='cd ../../../'
alias .....='cd ../../../../'
alias ......='cd ../../../../../'

alias dir='ls -1'           # Show one entry per line
alias lah='ls -alh'         # Show all human-readable
alias ld='ls -ld'           # Show info about the directory
alias lla='ls -lAFh'        # Show hidden all files
alias ll='ls -lF'           # Show long file information
alias la='ls -AF'           # Show hidden files
alias lx='ls -lXB'          # Sort by extension
alias lk='ls -lSr'          # Sort by size, biggest last
alias lc='ls -ltcr'         # Sort by and show change time, most recent last
alias lu='ls -ltur'         # Sort by and show access time, most recent last
alias lt='ls -ltr'          # Sort by date, most recent last
alias lr='ls -lR'           # Recursive ls
alias lsr='find . -mindepth 2 -maxdepth 2 -type d -exec ls -ld "{}" \;' # ls dirs with depth 2

alias cls="clear"

# Set editor preference to nvim if available.
if which nvim &>/dev/null; then
  alias vim='() { $(whence -p nvim) $@ }'
else
  alias vim='() { $(whence -p vim) $@ }'
fi

alias difff='/usr/bin/diff'
alias rot13="tr '[A-Za-z]' '[N-ZA-Mn-za-m]'"
alias d755="find . -mindepth 1 -type d -not \( -name '#recycle' -prune \) -not \( -name '@eaDir' -prune \) -exec chmod 755 {} \;"
alias d750="find . -mindepth 1 -type d -not \( -name '#recycle' -prune \) -not \( -name '@eaDir' -prune \) -exec chmod 750 {} \;"
alias f644="find . -type d -not \( -name '#recycle' -prune \) -not \( -name '@eaDir' -prune \) -o -type f -exec chmod 644 {} \;"
alias f640="find . -type d -not \( -name '#recycle' -prune \) -not \( -name '@eaDir' -prune \) -o -type f -exec chmod 640 {} \;"
alias now='date +"%T"'
alias nowdate='date +"%d-%m-%Y"'
alias sha1='openssl sha1'
alias sha256='shasum -a 256'
alias wget='wget -c' # Resume wget by default

alias ack='ack --ignore-dir=".mypy_cache"'

# noglob: type unquoted globs without zsh expanding them first,
# e.g. `find . -name *.txt` or `scp host:*.log .`
alias find='noglob find'
alias locate='noglob locate'
alias rsync='noglob rsync'
alias scp='noglob scp'
alias sftp='noglob sftp'

alias unzipall="unzip '*.zip'"

alias git-remove-untracked='git fetch --prune && git branch -r | awk "{print \$1}" | egrep -v -f /dev/fd/0 <(git branch -vv | grep origin) | awk "{print \$1}" | xargs git branch -d'
alias git-remove-merged='git branch --merged master | grep -E -v "(^\*|master|main|dev|develop|testing)" | xargs git branch -d'
alias git-remove-remote-merged-to-master-keep='git fetch --prune origin && git branch -r --merged | grep -E -v "(^\*|master|main|dev|develop|testing)" | sed "s/origin\///" | xargs -n 1 git push --delete origin'
alias git-remove-remote-merged-to-master='git fetch --prune origin && git branch -r --merged | grep -E -v "(^\*|master|main)" | sed "s/origin\///" | xargs -n 1 git push --delete origin'

# eza provides k/kk. `lt` stays `ls -ltr` from above.
if (( $+commands[eza] )); then
  alias k='eza --long --header --group-directories-first --git'
  alias kk='eza --long --header --group-directories-first --git --all'
  alias ltree='eza --tree --level=3'
  # eza respects .gitignore and colours by file type.
  (( ! $+commands[tree] )) && alias tree='eza --tree'
fi

# btop under the old name, out of muscle memory.
if (( $+commands[btop] )) && (( ! $+commands[htop] )); then
  alias htop='btop'
fi

# Paste clipboard in new vim file
# On Linux, pbcopy/pbpaste are aliased to wl-copy/xclip further up.
alias paste2vim='pbpaste | nvim -'

# Open AuTHentication (OATH) one-time password
alias otp='oathtool --totp -b'
alias otp8='oathtool --totp=SHA1 -b -d 8 -s 60'
alias otp8hex='oathtool --totp -s 60 -v -d8'

# Backup
alias bkp='rsync --recursive --links --times --compress-level=0 --info=flist2,name,progress --human-readable'
alias bkpd='rsync --recursive --links --times --compress-level=0 --info=flist2,name,progress --human-readable --delete'

# Renamers
alias recc='rename -X -c --rews --camelcase --nows'
alias qmvv='qmv --format=dc --options=spaces,width=40,autowidth'
alias qmvo='qmv --format=destination-only'
alias qmvor='qmv -R --format=destination-only'
# photo-sort names photos and videos for their date and files them under YYYY/MM, with their Live
# Photo videos, edits, .AAE files and clip sidecars. It comes from PyPI: `uv tool install photo-sort`.
alias exif_sort='photo-sort'
alias exif_move='photo-sort --keep-names'
alias exif_rename='photo-sort --in-place'
alias exif_copyright="exiftool -G1 -Artist -Copyright -IPTC:By-line -IPTC:CopyrightNotice -IPTC:Credit -XMP-dc:Creator -XMP-dc:Rights -XMP-iptcCore:CreatorWorkEmail -XMP-iptcCore:CreatorWorkURL -XMP-plus:CopyrightOwnerName -XMP-plus:CopyrightStatus -XMP-plus:ImageCreatorName -XMP-plus:LicensorName -XMP-xmpRights:Marked -XMP-xmpRights:Owner -XMP-xmpRights:UsageTerms"


###############################################################################
# Terminal images
#
# Ghostty replaced kitty, so `kitty +kitten icat` is gone, and Rex then replaced
# Ghostty. timg/chafa pick the best image protocol the terminal speaks and fall
# back to character art.
###############################################################################
if (( $+commands[timg] )); then
  alias icat='timg'
elif (( $+commands[chafa] )); then
  alias icat='chafa'
fi

# Clipboard. Reads stdin into the clipboard when piped to, and always prints the
# clipboard, so it works as both `foo | clipboard` and a bare `clipboard`.
# pbcopy/pbpaste are native on macOS and aliased onto wl-copy/xclip (Linux) or
# clip.exe/powershell (WSL) further up.
alias clipboard='if [ -p /dev/stdin ]; then pbcopy &> /dev/null; fi; pbpaste'

# Split files
alias split_80_20='gawk '"'"'BEGIN {srand()} {f = FILENAME (rand() <= 0.8 ? ".80" : ".20"); print > f}'"'"''
alias split_70_30='gawk '"'"'BEGIN {srand()} {f = FILENAME (rand() <= 0.7 ? ".70" : ".30"); print > f}'"'"''

# See open ports. `ss` is Linux-only; macOS needs lsof.
if (( $+commands[ss] )); then
  alias open_ports='sudo ss -tulpn | grep LISTEN'
else
  alias open_ports='sudo lsof -nP -iTCP -sTCP:LISTEN'
fi


###############################################################################
#                                     FUN
###############################################################################
alias rainbow='yes "$(seq 16 231)" | while read i; do printf "\x1b[48;5;${i}m\n"; sleep .02; done'
alias fucking='sudo'
alias emacs='echo "segmentation fault"'
alias more='less'
alias CAT='echo "=^.^=\n"'
