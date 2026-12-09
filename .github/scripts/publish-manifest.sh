set -euo pipefail

IFS=, read -ra tags <<< "${TAGS:?}"
IFS=, read -ra platforms <<< "${PLATFORMS:?}"
args=()
for tag in "${tags[@]}"; do
  args+=(--tag "shivammathur/node:$tag" --tag "setupphp/node:$tag")
done
for platform in "${platforms[@]}"; do
  digest=$(cat "${DIGEST_DIR:?}/${platform//\//-}")
  if ! [[ "$digest" =~ ^sha256:[0-9a-f]{64}$ ]]; then
    echo "Invalid image digest for $platform" >&2
    exit 1
  fi
  args+=("shivammathur/node@$digest")
done
docker buildx imagetools create "${args[@]}"
