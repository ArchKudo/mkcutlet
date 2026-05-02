#!/usr/bin/env bash

set -euo pipefail


package_name=${1:-ont-standalone-minknow-release}
output_root=${2:-/workspace/dist}

repo_key_url=${APT_KEY_URL:-https://cdn.oxfordnanoportal.com/apt/ont-repo.pub}
repo_url=${APT_REPO_URL:-http://cdn.oxfordnanoportal.com/apt}
repo_suite=${APT_SUITE:-noble-stable}

apt update
apt install -y --no-install-recommends ca-certificates wget gpg apt-rdepends zip dpkg-dev

# Don't know if this is better than mkdir
install -d -m 0755 /etc/apt/keyrings

wget -O- "$repo_key_url" | tee /etc/apt/keyrings/mkcutlet.asc > /dev/null

cat <<EOF > /etc/apt/sources.list.d/mkcutlet.sources
Types: deb
URIs: $repo_url
Suites: $repo_suite
Components: non-free
Signed-By: /etc/apt/keyrings/mkcutlet.asc
EOF

apt update


# Always use the latest candidate version
package_version=$(apt-cache policy "$package_name" | awk '/Candidate:/ { print $2; exit }')

if [[ -z "$package_version" || "$package_version" == "(none)" ]]; then
  echo "Unable to resolve a candidate version for $package_name" >&2
  exit 1
fi


package_spec="${package_name}=${package_version}"
bundle_dir="$output_root/bundle"
tree_file="$output_root/dependency-tree.txt"
zip_file="$output_root/bundle.zip"
cache_dir=$(mktemp -d)
trap 'rm -rf "$cache_dir"' EXIT

mkdir -p "$output_root"
rm -rf "$bundle_dir"
mkdir -p "$bundle_dir"
mkdir -p "$cache_dir/partial"

printf 'Dependency tree for %s %s\n\n' "$package_name" "$package_version" > "$tree_file"
apt-rdepends --follow=Depends,PreDepends "$package_name" >> "$tree_file"

apt install \
  --download-only \
  --yes \
  --no-install-recommends \
  -o Dir::Cache::archives="$cache_dir" \
  "$package_spec"

find "$cache_dir" -maxdepth 1 -type f -name '*.deb' -exec cp {} "$bundle_dir"/ \;

deb_count=$(find "$bundle_dir" -maxdepth 1 -type f -name '*.deb' | wc -l | tr -d ' ')
if [[ "$deb_count" -eq 0 ]]; then
  echo "No .deb files were downloaded for $package_spec" >&2
  exit 1
fi

rm -f "$zip_file"
(
  cd "$output_root"
  zip -r -q "bundle_${package_version}.zip" "bundle" dependency-tree.txt
)

if [[ -n "${HOST_UID:-}" && -n "${HOST_GID:-}" ]]; then
  chown -R "$HOST_UID:$HOST_GID" "$output_root"
fi

echo "Bundle directory: $bundle_dir"
echo "Dependency tree: $tree_file"
echo "Zip file: $zip_file"
echo "Debian packages: $deb_count"
