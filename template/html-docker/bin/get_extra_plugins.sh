#!/bin/bash

# Download local + extra plugins that are NOT part of the forcedcache/coderunner/stack
# named-plugin set. These are installed into the Moodle public tree at build time so a
# freshly-rendered course gets a full plugin set without any post-install step.
#
# Sources (latest-stable-compatible, see 2026-11-29 test_26b baseline decision):
#   local plugins  : clone from dive4dec (main branch — no tags)
#   adminer/filtercodes : pinned stable tags
#   openaicompatible    : clone main (no tags in upstream)

set -eux

PUB=/var/www/html/public

# --- local plugins (dive4dec, main branch) ---
for pair in "local_hermesagent:local/hermesagent" "local_pwa:local/pwa" "local_ltigroups:local/ltigroups"; do
  repo="${pair%%:*}"
  dest="${pair##*:}"
  rm -rf "$PUB/$dest"
  git clone --depth 1 --branch main "https://github.com/dive4dec/${repo}.git" "$PUB/$dest"
done

# --- auth plugin (dive4dec, main branch) ---
rm -rf "$PUB/auth/ltilogin"
git clone --depth 1 --branch main "https://github.com/dive4dec/auth_ltilogin.git" "$PUB/auth/ltilogin"

# --- local_adminer (grabs, pinned stable tag 5.2.5) ---
# See https://github.com/grabs/moodle-local_adminer/tags
wget https://github.com/grabs/moodle-local_adminer/archive/refs/tags/5.2.5.tar.gz \
    -O /tmp/adminer.tgz \
&& mkdir -p "$PUB/local/adminer" \
&& tar -zxf /tmp/adminer.tgz \
    -C "$PUB/local/adminer" --strip-components=1 \
&& rm /tmp/adminer.tgz

# --- filter_filtercodes (michael-milette, pinned stable tag v3.1.0) ---
# See https://github.com/michael-milette/moodle-filter_filtercodes/tags
wget https://github.com/michael-milette/moodle-filter_filtercodes/archive/refs/tags/v3.1.0.tar.gz \
    -O /tmp/filtercodes.tgz \
&& mkdir -p "$PUB/filter/filtercodes" \
&& tar -zxf /tmp/filtercodes.tgz \
    -C "$PUB/filter/filtercodes" --strip-components=1 \
&& rm /tmp/filtercodes.tgz

# --- aiprovider_openaicompatible (ADORSYS-GIS, main branch — no tags) ---
rm -rf "$PUB/aiprovider/openaicompatible"
git clone --depth 1 --branch main "https://github.com/ADORSYS-GIS/moodle-aiprovider_openaicompatible.git" "$PUB/aiprovider/openaicompatible"
