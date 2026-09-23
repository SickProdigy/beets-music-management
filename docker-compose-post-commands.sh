#!/usr/bin/env bash
set -Eeuo pipefail

# The LinuxServer image supplies Beets and FFmpeg. Install only optional Python
# dependencies used by this profile; repeated container starts remain safe.
python3 -m pip install --disable-pip-version-check --no-cache-dir \
    "beets[fetchart,lastgenre,lyrics]" \
    pyacoustid

echo "Beets optional dependencies are ready."

# Compose overrides the image command with this script, so start the configured
# web service here instead of holding the container open with tail.
exec beet -c /config/config.yaml web
