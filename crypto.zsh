# CRYPTO_CACHE=""
# CRYPTO_LAST_UPDATE=0
# CRYPTO_UPDATING=0

# get_crypto_price() {
#   # replace with your CLI
#   local price=$(crypto-price-cli bitcoin 2>/dev/null)
#
#   # fallback if command fails
#   if [[ -z "$price" ]]; then
#     echo "N/A"
#   else
#     echo "$price"
#   fi
# }

# get_crypto_cached() {
#   local now=$(date +%s)
#
#   # refresh every 60 seconds
#   if (( now - CRYPTO_LAST_UPDATE > 60 )); then
#     CRYPTO_CACHE=$(get_crypto_price)
#     CRYPTO_LAST_UPDATE=$now
#   fi
#
#   echo "$CRYPTO_CACHE"
# }

CRYPTO_CACHE=""
CRYPTO_LAST_UPDATE=0
CRYPTO_UPDATING=0
CRYPTO_SPINNER_INDEX=0
CRYPTO_SPINNER_FRAMES=("⠋" "⠙" "⠹" "⠸" "⠼" "⠴" "⠦" "⠧" "⠇" "⠏")

# Where the async fetch will cache the latest price.
# Background jobs run in a subshell and cannot directly modify parent shell variables.
CRYPTO_CACHE_FILE="${ZSH_CACHE_DIR:-$HOME/.cache/oh-my-zsh}/crypto-price"
CRYPTO_CACHE_TTL=${CRYPTO_CACHE_TTL:-60}

# Read cached data (timestamp + price) from disk quickly using builtins.
# If data is stale, refresh async; if there is no data yet and async is ongoing, show spinner.
_crypto_cache_read() {
  if [[ -r "${CRYPTO_CACHE_FILE}" ]]; then
    local ts line
    CRYPTO_CACHE=""

    exec 3< "${CRYPTO_CACHE_FILE}"
    IFS= read -r ts <&3
    while IFS= read -r line <&3; do
      if [[ -z "$CRYPTO_CACHE" ]]; then
        CRYPTO_CACHE="$line"
      else
        CRYPTO_CACHE+=$'\n'$line
      fi
    done
    exec 3<&-

    if [[ "$ts" =~ ^[0-9]+$ ]]; then
      CRYPTO_LAST_UPDATE=$ts
    else
      CRYPTO_LAST_UPDATE=0
      CRYPTO_CACHE=""
    fi
  else
    CRYPTO_CACHE=""
    CRYPTO_LAST_UPDATE=0
  fi
}

_crypto_spinner_frame() {
  CRYPTO_SPINNER_INDEX=$(( (CRYPTO_SPINNER_INDEX + 1) % ${#CRYPTO_SPINNER_FRAMES[@]} ))
  echo "${CRYPTO_SPINNER_FRAMES[CRYPTO_SPINNER_INDEX]}"
}

update_crypto_async() {
  mkdir -p "${ZSH_CACHE_DIR:-$HOME/.cache/oh-my-zsh}"

  # prevent multiple concurrent updates using an atomic lock directory
  local lock_dir="${CRYPTO_CACHE_FILE}.lock"
  if ! mkdir "$lock_dir" 2>/dev/null; then
    return
  fi

  (
    trap 'rmdir -- "$lock_dir" 2>/dev/null' EXIT HUP INT TERM

    local price
    price=$(crypto-price-cli bitcoin 2>/dev/null)

    if [[ -n "$price" ]]; then
      local now
      now=$(date +%s)

      local tmp
      tmp=$(mktemp "${ZSH_CACHE_DIR:-$HOME/.cache/oh-my-zsh}/crypto-price.XXXXXX") || return

      print -r -- "$now" >| "$tmp"
      print -r -- "$price" >> "$tmp"
      mv -f "$tmp" "$CRYPTO_CACHE_FILE"
    fi

    # refresh prompt in interactive shells if possible
    if [[ -n "$ZLE_VERSION" ]]; then
      zle reset-prompt
    fi
  ) &
}

get_crypto() {
  local now
  now=$(date +%s)

  _crypto_cache_read

  # trigger async refresh when stale, but never block the prompt.
  if (( now - CRYPTO_LAST_UPDATE > CRYPTO_CACHE_TTL )); then
    update_crypto_async
  fi

  # return immediately (no blocking)
  if [[ -n "$CRYPTO_CACHE" ]]; then
    print -r -- "$CRYPTO_CACHE"
  elif [[ -d "${CRYPTO_CACHE_FILE}.lock" ]]; then
    print -r -- "$(_crypto_spinner_frame)"
  else
    print -r -- "n/a"
  fi
}
