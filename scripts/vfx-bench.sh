#!/bin/sh
# Mantiene el comando anterior. El ensayo ya usa directamente el módulo del cliente.
set -eu
cat "$(dirname "$0")/vfx-bench.luau"
