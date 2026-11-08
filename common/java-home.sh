#!/bin/bash

# ── JAVA_HOME nel .bashrc (cross-distro) ─────
# L'installazione del JDK è specifica per distro e va fatta prima dal chiamante.
# Esegui con: bash java-home.sh

set -euo pipefail
PART_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "$PART_DIR/lib.sh"

# Calcolato dal java attivo a ogni shell, così segue l'aggiornamento del JDK.
# Un JAVA_HOME già impostato dall'utente (es. un JDK diverso per le build
# Android) ha la precedenza e resta com'è.
write_bashrc_d java << 'EOF'
if [ -z "${JAVA_HOME:-}" ] && command -v java >/dev/null; then
    JAVA_HOME="$(dirname "$(dirname "$(readlink -f "$(command -v java)")")")"
    export JAVA_HOME
fi
EOF
ok "JAVA_HOME configurato (~/.bashrc.d/java.sh)"
