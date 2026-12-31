# mise
if command -v mise >/dev/null 2>&1; then
  eval "$(mise activate bash)"
fi

# Load secrets from local file (not tracked in git)
if [ -f ~/.secrets ]; then
  . ~/.secrets
fi
