#!/usr/bin/env bash
# ==================================================
# System Backup - Incremental rsync snapshots
# Filesystem: ext4
# Snapshot method: rsync --link-dest
#
# Amateour curated AI slop
# ==================================================

set -Eeuo pipefail
umask 077

# --------------------------------------------------
# WARNING
# --------------------------------------------------

read -r -n 1 -p "$(tput setaf 3)WARNING: I have no idea how this script works in detail. Continue? [y/N]: $(tput sgr0)" confirm
if [[ $confirm != [yY] ]]; then
  exit 0
fi

# --------------------------------------------------
# Configuration
# --------------------------------------------------

DEFAULT_DEST="/run/media/$USER/Backup"
DEST="${1:-$DEFAULT_DEST}"

SYSTEM_DIR="$DEST/Backups/System"
SNAPSHOT_DIR="$SYSTEM_DIR/snapshots"

CONFIG_FILE="$SYSTEM_DIR/backup.conf"
LOG_FILE="$SYSTEM_DIR/backup.log"
EXCLUDE_FILE="$SYSTEM_DIR/exclusions.txt"

TIMESTAMP=$(date '+%Y-%m-%d_%H%M%S')
SNAPSHOT_NAME="$TIMESTAMP"

STAGING=""
FINAL=""
PREVIOUS=""

# --------------------------------------------------
# Logging
# --------------------------------------------------

die() {
  printf '[ERROR] %s\n' "$*" >&2
  exit 1
}

log() {
  printf '[%s] %s\n' \
    "$(date '+%Y-%m-%d %H:%M:%S')" "$*"
}

# --------------------------------------------------
# Initial validation
# --------------------------------------------------

[[ $EUID -eq 0 ]] || die "Run this script as root."

[[ $# -le 1 ]] || die "Usage: $0 [destination]"

command -v rsync >/dev/null || die "rsync is not installed."
command -v findmnt >/dev/null || die "findmnt is unavailable."
command -v flock >/dev/null || die "flock is unavailable."

[[ -d "$DEST" ]] || die "Destination does not exist: $DEST"

mountpoint -q -- "$DEST" ||
  die "Destination is not a mountpoint."

read -r FSTYPE UUID < <(
  findmnt --mountpoint "$DEST" \
    --noheadings --output FSTYPE,UUID
)

[[ "$FSTYPE" == "ext4" ]] ||
  die "Expected ext4, found: $FSTYPE"

[[ -n "$UUID" ]] ||
  die "Could not determine filesystem UUID."

# --------------------------------------------------
# Repository validation
# --------------------------------------------------

[[ -f "$CONFIG_FILE" ]] ||
  die "Missing backup.conf. Initialize this repository first."

mapfile -t CONFIG_IDS < <(
  grep -E '^BACKUP_ID=[A-Za-z0-9._-]+$' "$CONFIG_FILE"
)

[[ ${#CONFIG_IDS[@]} -eq 1 ]] ||
  die "Invalid or ambiguous BACKUP_ID in backup.conf."

BACKUP_ID="${CONFIG_IDS[0]#BACKUP_ID=}"

mkdir -p "$SNAPSHOT_DIR"

# --------------------------------------------------
# Locking
# --------------------------------------------------

exec 9>"$SYSTEM_DIR/.backup.lock"

flock -n 9 ||
  die "Another backup process is already running."

# --------------------------------------------------
# Logging initialization
# --------------------------------------------------

exec > >(tee -a "$LOG_FILE") 2>&1

log "Starting backup: $BACKUP_ID"
log "Filesystem UUID: $UUID"
log "Destination: $DEST"

# --------------------------------------------------
# Exclusion file initialization
# --------------------------------------------------

if [[ ! -f "$EXCLUDE_FILE" ]]; then
  cat >"$EXCLUDE_FILE" <<'EOF'
# Caches and temporary application data
.cache/
.nv/
.npm/
.cargo/
.rustup/
.wget-hsts
.pulse-cookie
.oracle_jre_usage/

# Application data and development tools
.var/
.android/
.arduino15/
.arduinoIDE/
.java/
.mono/

# Games
.steam/
.lunarclient/
.wine/

# Other exclusions
.designer/
go/
.steampath
.steampid
EOF

  log "Created exclusions.txt"
fi

# --------------------------------------------------
# Disk space check
# --------------------------------------------------

AVAILABLE=$(
  df -PB1 "$DEST" | awk 'NR == 2 {print $4}'
)

[[ "$AVAILABLE" =~ ^[0-9]+$ ]] ||
  die "Could not determine available disk space."

((AVAILABLE > 0)) ||
  die "Backup destination has no free space."

log "Available space: $((AVAILABLE / 1024 / 1024)) MiB"

# --------------------------------------------------
# Snapshot preparation
# --------------------------------------------------

FINAL="$SNAPSHOT_DIR/$SNAPSHOT_NAME"
STAGING="$SNAPSHOT_DIR/.incomplete-$SNAPSHOT_NAME-$$"

[[ ! -e "$FINAL" ]] ||
  die "Snapshot already exists: $FINAL"

# Remove abandoned temporary snapshots from earlier runs.
for stale in "$SNAPSHOT_DIR"/.incomplete-*; do
  [[ -d "$stale" ]] || continue

  log "Removing incomplete snapshot: $(basename "$stale")"
  rm -rf -- "$stale"
done

# Locate the latest successful snapshot.
for candidate in "$SNAPSHOT_DIR"/20??-??-??_??????; do
  [[ -d "$candidate" ]] || continue
  [[ -f "$candidate/BACKUP_COMPLETE" ]] || continue

  PREVIOUS="$candidate"
done

if [[ -n "$PREVIOUS" ]]; then
  log "Previous snapshot: $(basename "$PREVIOUS")"
else
  log "No previous snapshot. Performing initial backup."
fi

mkdir -p "$STAGING/etc" "$STAGING/root" "$STAGING/home"

# --------------------------------------------------
# Cleanup on interruption or failure
# --------------------------------------------------

cleanup() {
  if [[ -n "$STAGING" && -d "$STAGING" ]]; then
    rm -rf -- "$STAGING"
    log "Removed incomplete snapshot."
  fi
}

trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# --------------------------------------------------
# Rsync configuration
# --------------------------------------------------

RSYNC_OPTS=(
  -aHAXS
  --numeric-ids
  --one-file-system
  --human-readable
  --stats
)

LINK_OPTS=()

if [[ -n "$PREVIOUS" ]]; then
  LINK_OPTS+=("--link-dest=$PREVIOUS")
fi

# --------------------------------------------------
# Backup sources
# --------------------------------------------------

log "Backing up /etc..."
rsync "${RSYNC_OPTS[@]}" "${LINK_OPTS[@]}" \
  /etc/ "$STAGING/etc/"

log "Backing up /root..."
rsync "${RSYNC_OPTS[@]}" "${LINK_OPTS[@]}" \
  /root/ "$STAGING/root/"

log "Backing up /home..."
rsync "${RSYNC_OPTS[@]}" "${LINK_OPTS[@]}" \
  --exclude-from="$EXCLUDE_FILE" \
  --exclude='/*/Android/Sdk/' \
  /home/ "$STAGING/home/"

# --------------------------------------------------
# Complete snapshot
# --------------------------------------------------

printf 'BACKUP_ID=%s\nUUID=%s\nDATE=%s\n' \
  "$BACKUP_ID" "$UUID" "$TIMESTAMP" \
  >"$STAGING/BACKUP_COMPLETE"

# Atomic rename: staging and final share a filesystem.
mv -T -- "$STAGING" "$FINAL"

STAGING=""

log "Backup completed successfully."
log "Snapshot: $SNAPSHOT_NAME"
log "Repository: $BACKUP_ID"
log "Location: $FINAL"

exit 0
