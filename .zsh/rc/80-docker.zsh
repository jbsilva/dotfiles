###############################################################################
# Docker
#
# Inspiration: https://github.com/webyneter/docker-aliases
###############################################################################

# --- Images ---
alias di='docker images'
alias dbu='docker build'
alias drmi='docker rmi'
alias drmi_all='docker rmi $* $(docker images -a -q)'
alias drmi_dang='docker rmi $* $(docker images -q -f "dangling=true")'
alias dhi='docker history $*'

# Layers of an image, largest first.
dhi_neat() {
  docker history "${1}" \
    --format "{{ .Size }}\t{{ .CreatedBy }}" \
    ${2:-} |
    sort --key=1 --human-numeric-sort --reverse
}

# --- Containers ---
alias dps='docker ps'
alias dpsa='docker ps -a'
alias drit='docker run -it'
alias deit='docker exec -it'
alias dlog='docker logs'
alias dip='docker inspect --format "{{ .NetworkSettings.IPAddress }}" $*'
alias dstop_all='docker stop $* $(docker ps -q -f "status=running")'
alias drm='docker rm'
alias drm_stopped='docker rm $* $(docker ps -q -f "status=exited")'
alias drmv_stopped='docker rm -v $* $(docker ps -q -f "status=exited")'
alias drm_all='docker rm $* $(docker ps -a -q)'
alias drmv_all='docker rm -v $* $(docker ps -a -q)'

# --- Volumes ---
alias dvls='docker volume ls $*'
alias dvrm_all='docker volume rm $(docker volume ls -q)'
alias dvrm_dang='docker volume rm $(docker volume ls -q -f "dangling=true")'

# --- Housekeeping ---
alias dnorestart='docker update --restart=no $* $(docker ps -q)'
alias dprune='docker system prune --volumes'
# --format rather than awk over the table: docker renames the table's columns
# between releases (REPOSITORY became IMAGE), so anything that cuts a field by
# position or greps the header away breaks on upgrade.
alias dupgrade="docker images --format '{{.Repository}}:{{.Tag}}' | grep -v '<none>' | xargs -n1 docker pull"

# --- Compose ---
alias dcu='docker compose up -d'
alias dcd='docker compose down'
alias dcl='docker compose logs -f --tail=100'
alias dcr='docker compose restart'
