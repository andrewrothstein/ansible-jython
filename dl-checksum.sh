#!/usr/bin/env sh
set -e
DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT
MIRROR=https://repo1.maven.org/maven2/org/python/jython-installer

dl_ver()
{
    ver=$1
    file="jython-installer-${ver}.jar"
    url="${MIRROR}/${ver}/${file}"
    lfile="${DIR}/${file}"
    curl -fsSL --proto '=https' --tlsv1.2 -o "$lfile" "$url"
    # Maven Central publishes <jar>.sha1 for every version; the download must match it
    rsha1=$(curl -fsSL --proto '=https' --tlsv1.2 "${url}.sha1" | awk 'NR == 1 {print $1}')
    lsha1=$(sha1sum "$lfile" | awk '{print $1}')
    if ! printf '%s' "$rsha1" | grep -Eq '^[0-9a-f]{40}$' || [ "$rsha1" != "$lsha1" ]; then
        echo "sha1 mismatch for ${url}: upstream '${rsha1}' vs downloaded '${lsha1}'" >&2
        exit 1
    fi
    sum=$(sha256sum "$lfile" | awk '{print $1}')
    rm -f "$lfile"
    if ! printf '%s' "$sum" | grep -Eq '^[0-9a-f]{64}$'; then
        echo "bad or missing checksum for ${url}: '${sum}'" >&2
        exit 1
    fi
    printf "  # %s\n" "$url"
    printf "  '%s': sha256:%s\n" "$ver" "$sum"
}

for v in "${@:-2.7.4}"; do
    dl_ver "$v"
done
