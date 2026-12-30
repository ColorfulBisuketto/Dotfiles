#!/usr/bin/env bash
# Made by Me (https://github.com/ColorfulBisuketto)
#
# I'm not going to do interpolation between these values, as it is not really
# worth it an would require complex stuff to account for rounding issues and
# calculating brightness values or storing state somewhere.

# vcp options for readability. Depends on the specific monitor.
BRIGHTNESS=10
CONTRAST=12

# display brightness levels
INTERNAL_LEVELS=(25 50 75)
EXTERNAL_LEVELS=(0 25 50)

# determine current level
get_current_level() {
  cur_internal_percent=$((($(brightnessctl g) * 100) / $(brightnessctl m)))
  for i in "${!INTERNAL_LEVELS[@]}"; do
    level="${INTERNAL_LEVELS[$i]}"
    if [[ "$level" -eq "$cur_internal_percent" ]]; then
      echo "$i"
      return 0
    fi
  done

  # Medium brightness is the default
  echo "1"
}

set_level() {
  level="$1"
  external_level="${EXTERNAL_LEVELS[$level]}"
  internal_level="${INTERNAL_LEVELS[$level]}"

  ddcutil setvcp \
    $BRIGHTNESS $external_level \
    $CONTRAST $external_level \
    >/dev/null
  brightnessctl s "${internal_level}%" \
    >/dev/null

  exit 0
}

increase() {
  cur_level="$(get_current_level)"
  new_level="$((cur_level + 1))"
  if [[ "$new_level" -lt "${#INTERNAL_LEVELS[@]}" ]]; then
    set_level "$new_level"
  fi

  exit 0
}

decrease() {
  cur_level="$(get_current_level)"
  new_level="$((cur_level - 1))"
  if [[ "$new_level" -ge 0 ]]; then
    set_level "$new_level"
  fi

  exit 0
}

main() {
  local -
  set +eu

  case "$1" in
  "LOW") set_level 0 ;;
  "MID" | "") set_level 1 ;;
  "HIGH") set_level 2 ;;
  "increase" | "i") increase ;;
  "decrease" | "d") decrease ;;
  *) echo "Usage: $(basename $0) [ LOW | MID | HIGH | increase | decrease ] Default: MID" ;;
  esac
}

main "$@"
