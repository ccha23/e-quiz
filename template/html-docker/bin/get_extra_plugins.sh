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

# --- mod_choicegroup (ndunand, pinned stable tag 2026062400) ---
# See https://github.com/ndunand/moodle-mod_choicegroup/tags
wget https://github.com/ndunand/moodle-mod_choicegroup/archive/refs/tags/2026062400.tar.gz \
    -O /tmp/choicegroup.tgz \
&& mkdir -p "$PUB/mod/choicegroup" \
&& tar -zxf /tmp/choicegroup.tgz \
    -C "$PUB/mod/choicegroup" --strip-components=1 \
&& rm /tmp/choicegroup.tgz

# --- editor_marklar (bfh, pinned stable tag 1.0.6) ---
# NOTE: Moodle stores editors under lib/editor/ (NOT editor/). Native editors
# (tiny/textarea) live in $PUB/lib/editor/.
# See https://github.com/bfh/moodle-editor_marklar/tags
wget https://github.com/bfh/moodle-editor_marklar/archive/refs/tags/1.0.6.tar.gz \
    -O /tmp/marklar.tgz \
&& mkdir -p "$PUB/lib/editor/marklar" \
&& tar -zxf /tmp/marklar.tgz \
    -C "$PUB/lib/editor/marklar" --strip-components=1 \
&& rm /tmp/marklar.tgz

# --- qtype_drawing (tuwien-llt, pinned stable tag v5.2.0-r.3+tuwien) ---
# Drawing-based question type (SVG canvas; needs GD ext — present in php:8.3.37-fpm-alpine).
# Creates mdl_qtype_drawing + mdl_qtype_drawing_annotations. No core conflicts.
# See https://github.com/tuwien-llt/moodle-qtype_drawing/tags
wget https://github.com/tuwien-llt/moodle-qtype_drawing/archive/refs/tags/v5.2.0-r.3+tuwien.tar.gz \
    -O /tmp/drawing.tgz \
&& mkdir -p "$PUB/question/type/drawing" \
&& tar -zxf /tmp/drawing.tgz \
    -C "$PUB/question/type/drawing" --strip-components=1 \
&& rm /tmp/drawing.tgz

# --- qtype_oumultiresponse (catalyst, PINNED to unmerged PR branch-tip SHA) ---
# OU multiple response question type. The user requested the PR branch
# 'mdl53-compat+codechecker-fixes' (fixes Moodle 5.2/5.3 — not yet merged).
# We pin the exact branch-tip COMMIT SHA (immutable on GitHub) rather than the
# mutable branch, so a fresh build is reproducible. If the PR merges, repin to
# the release tag. Depends on qtype_multichoice (core).
# branch: mdl53-compat+codechecker-fixes, tip = 6053cd893df8a60a81cf49f6dda779fdf8a8cd6e
wget https://github.com/catalyst/moodle-qtype_oumultiresponse/archive/6053cd893df8a60a81cf49f6dda779fdf8a8cd6e.tar.gz \
    -O /tmp/oumr.tgz \
&& mkdir -p "$PUB/question/type/oumultiresponse" \
&& tar -zxf /tmp/oumr.tgz \
    -C "$PUB/question/type/oumultiresponse" --strip-components=1 \
&& rm /tmp/oumr.tgz

# --- aiprovider_openaicompatible (ADORSYS-GIS, main branch — no tags) ---
rm -rf "$PUB/aiprovider/openaicompatible"
git clone --depth 1 --branch main "https://github.com/ADORSYS-GIS/moodle-aiprovider_openaicompatible.git" "$PUB/aiprovider/openaicompatible"
