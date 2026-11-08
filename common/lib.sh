#!/bin/bash

# ─────────────────────────────────────────────
#  HELPER CONDIVISI — output colorato + utilità
#  Va sourcato dagli altri script, non eseguito da solo.
# ─────────────────────────────────────────────

# Usati dai file che sorgono questa lib (shellcheck non lo vede analizzandola sola)
# shellcheck disable=SC2034
GREEN='\033[0;32m'
# shellcheck disable=SC2034
YELLOW='\033[1;33m'
# shellcheck disable=SC2034
CYAN='\033[0;36m'
# shellcheck disable=SC2034
NC='\033[0m'

step() { echo -e "\n${CYAN}──────────────────────────────${NC}"; echo -e "${YELLOW}  $1${NC}"; echo -e "${CYAN}──────────────────────────────${NC}"; }
ok()   { echo -e "${GREEN}  ✓ $1${NC}"; }
info() { echo -e "  ${YELLOW}→${NC} $1"; }

# Riepilogo finale: ogni blocco completato registra la propria voce, così il
# riepilogo resta veritiero anche quando qualcosa è disattivato via WITH_*.
SUMMARY=()
done_item() { SUMMARY+=("$1"); }
# Con la verifica fallita (argomento diverso da 0) il titolo non dichiara successo.
print_summary() {
    local title="Setup completato con successo!" color="$GREEN"
    if [ "${1:-0}" != 0 ]; then
        title="Setup terminato, ma la verifica ha trovato problemi (vedi sopra)"
        color="$YELLOW"
    fi
    echo ""
    echo -e "${color}═══════════════════════════════════════${NC}"
    echo -e "${color}  ${title}${NC}"
    echo -e "${color}═══════════════════════════════════════${NC}"
    echo ""
    echo -e "  ${CYAN}Installato:${NC}"
    local item
    for item in "${SUMMARY[@]}"; do
        echo -e "  ${GREEN}✓${NC} $item"
    done
    echo ""
}

backup_if_exists() {
    if [ -f "$1" ]; then
        cp "$1" "$1.bak.$(date +%Y%m%d_%H%M%S)"
        info "Backup di $(basename "$1") salvato"
    fi
}

backup_bashrc() { backup_if_exists "$HOME/.bashrc"; }

# Configurazione della shell: ogni modulo ha il proprio file in ~/.bashrc.d,
# riscritto a ogni esecuzione con il contenuto letto da stdin. Le righe accodate
# a ~/.bashrc con guardie grep saltavano l'aggiornamento appena la stringa
# cercata compariva per altri motivi.
write_bashrc_d() {
    mkdir -p "$HOME/.bashrc.d"
    cat > "$HOME/.bashrc.d/$1.sh"
    # Il .bashrc di default di Fedora carica già ~/.bashrc.d: niente doppione
    if ! grep -qF '.bashrc.d' "$HOME/.bashrc" 2>/dev/null; then
        cat >> "$HOME/.bashrc" << 'EOF'

# Configurazioni in ~/.bashrc.d (un file per strumento, scritti da linux-dev-setup)
for rc in ~/.bashrc.d/*.sh; do
    [ -f "$rc" ] && . "$rc"
done
unset rc
EOF
    fi
}

# Una source apt di terze parti rotta (PPA stantio, repo giù) fa uscire
# 'apt update' con errore: con 'set -e' fermerebbe tutto lo script.
apt_update() {
    sudo apt update || info "apt update con errori (una source è rotta?): proseguo con gli indici disponibili"
}

# Rileva il desktop environment attivo, normalizzato a: gnome | kde | "".
# Usa XDG_CURRENT_DESKTOP (standard freedesktop) con fallback su
# XDG_SESSION_DESKTOP e DESKTOP_SESSION. Restituisce stringa vuota se ignoto
# (sessione non grafica, SSH, TTY): chi chiama decide se saltare o degradare.
detect_desktop() {
    local d="${XDG_CURRENT_DESKTOP:-${XDG_SESSION_DESKTOP:-${DESKTOP_SESSION:-}}}"
    case "${d,,}" in
        *gnome*)        echo gnome ;;
        *kde*|*plasma*) echo kde ;;
        *)              echo "" ;;
    esac
}

# Chiede la password sudo una volta e la tiene viva finché lo script gira,
# così i download lunghi non fanno scadere il timestamp e ricomparire il prompt
# a metà esecuzione. Va chiamata dai soli script principali (non dalle parti).
keep_sudo_alive() {
    sudo -v
    while true; do sudo -n true; sleep 50; kill -0 "$$" 2>/dev/null || exit; done &
}

# Verifica lo sha256 di un file: interrompe (ed elimina il file) se non combacia
# con l'hash atteso. Usato per i binari scaricati da release pinnate.
verify_sha256() {
    local file="$1" expected="$2" actual
    actual="$(sha256sum "$file" | awk '{print $1}')"
    if [ "$actual" != "$expected" ]; then
        echo "ERRORE: checksum sha256 non valido per $(basename "$file")" >&2
        echo "  atteso:  $expected" >&2
        echo "  trovato: $actual" >&2
        rm -f "$file"
        exit 1
    fi
}

# Vero se <binario> esiste ed è alla versione pinnata (cercata nell'output di
# '<binario> [argomenti]', di default --version). Così alzare il pin aggiorna
# davvero, e una copia altrove nel PATH non fa saltare l'installazione nel path
# atteso. Uso: has_pinned_version /usr/local/bin/act "$ACT_VERSION"
has_pinned_version() {
    local bin="$1" version="$2"
    shift 2
    [ $# -gt 0 ] || set -- --version
    [ -x "$bin" ] && [[ "$("$bin" "$@" 2>&1)" == *"$version"* ]]
}
