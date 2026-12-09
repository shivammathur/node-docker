set -euo pipefail

case "${PLATFORM:?}" in
  linux/amd64) suffix=amd64 ;;
  linux/arm64) suffix=arm64v8 ;;
  linux/arm/v7) suffix=arm32v7 ;;
  *) echo "Unsupported platform: $PLATFORM" >&2; exit 1 ;;
esac

IFS=, read -ra tags <<< "${TAGS:?}"
{
  echo 'ptags<<EOF'
  for tag in "${tags[@]}"; do
    echo "shivammathur/node:$tag-$suffix"
    echo "setupphp/node:$tag-$suffix"
  done
  echo EOF
  echo 'cache-from<<EOF'
  echo "type=registry,ref=shivammathur/node:${tags[0]}-$suffix"
  if [[ "${tags[0]}" != "$FILE-slim" ]]; then
    echo "type=registry,ref=shivammathur/node:$FILE-slim-$suffix"
  fi
  echo EOF
  echo "digest-file=${PLATFORM//\//-}"
} >> "$GITHUB_OUTPUT"
