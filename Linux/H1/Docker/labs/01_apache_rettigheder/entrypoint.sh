#!/bin/sh
set -eu
if [ ! -f /srv/demo/.initialized ]; then
  /usr/local/bin/seed_lab.sh
fi
exec apache2ctl -D FOREGROUND
