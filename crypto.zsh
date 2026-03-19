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

# Where the async fetch will cache the latest price.
# Background jobs run in a subshell and cannot directly modify parent shell variables.
CRYPTO_CACHE_FILE="${ZSH_CACHE_DIR:-$HOME/.cache/oh-my-zsh}/crypto-price"
CRYPTO_CACHE_TTL=${CRYPTO_CACHE_TTL:-60}

# Read cached data (timestamp + price) from disk.
_crypto_cache_read() {
  if [[ -r "${CRYPTO_CACHE_FILE}" ]]; then
    CRYPTO_LAST_UPDATE=$(head -n1 "${CRYPTO_CACHE_FILE}")
    CRYPTO_CACHE=$(tail -n +2 "${CRYPTO_CACHE_FILE}" 2>/dev/null)
  else
    CRYPTO_CACHE=""
    CRYPTO_LAST_UPDATE=0
  fi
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

  # trigger async refresh when stale
  if (( now - CRYPTO_LAST_UPDATE > CRYPTO_CACHE_TTL )); then
    update_crypto_async
  fi

  # return immediately (no blocking)
  if [[ -n "$CRYPTO_CACHE" ]]; then
    echo "$CRYPTO_CACHE"
  else
    echo "n/a"
  fi
}
