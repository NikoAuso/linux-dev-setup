# linux-dev-setup

[![shellcheck](https://github.com/NikoAuso/linux-dev-setup/actions/workflows/shellcheck.yml/badge.svg)](https://github.com/NikoAuso/linux-dev-setup/actions/workflows/shellcheck.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Script di setup per un ambiente di sviluppo completo, su **Ubuntu** e **Fedora**.
Un solo comando installa e configura toolchain, database, servizi web e utility da riga di comando,
in modo **idempotente** (rilanciabile senza rompere nulla).

## Cosa installa

**Linguaggi e runtime**
- PHP + estensioni (mbstring, xml, curl, zip, gd, intl, bcmath, opcache, pdo, mysql, pgsql, xdebug, redis, imagick, soap, bz2, sqlite)
- `php.ini` di sviluppo pronto: Xdebug su `127.0.0.1:9003` (modo `trigger`), errori visibili, limiti alzati
- Composer + Pint e `laravel new` globali (blocco `laravel`). PHPStan, PHPUnit, php-cs-fixer & co. vanno nel `require-dev` di ogni progetto: l'alias `stan` usa `./vendor/bin/phpstan`, così Larastan viene caricato
- phpenv + php-build (per compilare/gestire più versioni di PHP)
- Node.js LTS via nvm (default `lts/*`), nel PATH anche per app grafiche, IDE e `bash -lc`: nvm è caricato da `~/.profile` (`~/.bash_profile` su Fedora)
- Python 3 + pip + pipx
- Java (OpenJDK 25, con fallback)

**Database e servizi**
- MySQL Server (l'autenticazione di root non viene toccata)
- PostgreSQL, con un ruolo superuser per il tuo utente: `psql -d postgres` entra via socket senza password
- Redis
- Docker + Docker Compose (rotazione dei log dei container, porte pubblicate solo su `127.0.0.1`)
- Docker Desktop (opt-in con `--dockerdesktop`, richiede KVM)
- Apache (httpd/apache2) con moduli rewrite/ssl/headers, in ascolto solo su `127.0.0.1`
- phpMyAdmin (solo da localhost, `http://localhost:8008/phpMyAdmin`, su Ubuntu `/phpmyadmin`)
- Mailpit (email testing locale: UI su `127.0.0.1:8025`, SMTP su `:1025` raggiungibile anche dai container via `host.docker.internal`) — `mail()` di PHP ci finisce dentro

**Strumenti da terminale**
- Starship prompt + Tmux + Nerd Font (JetBrainsMono, impostata come font di Ptyxis e GNOME Terminal)
- bat, eza, fzf, ripgrep, fd, jq, httpie, sqlite3, lazygit, git-delta, shellcheck
- gitleaks con hook pre-commit globale (`core.hooksPath`): blocca i commit che contengono segreti
- direnv, mkcert (HTTPS locale), GitHub CLI (`gh`), act (GitHub Actions in locale)
- cloudflared: tunnel HTTPS verso i siti locali, es. per provarli dal telefono (`cloudflared tunnel --url http://localhost:8000`)
- `mycli` / `pgcli` dal gestore pacchetti (solo se il database corrispondente è attivo)
- Alias per git, Docker, Laravel e i tool moderni

**Applicazioni desktop**
- VS Code + estensioni (PHP Tools, Laravel, Blade, Docker, DevDB, Python, Java, ecc.)
- JetBrains Toolbox (PhpStorm & co.) — opt-in con `--jetbrains`
- Postman — opt-in con `--postman`
- Chrome, Telegram, VLC, MEGAsync + clipboard manager (GPaste su GNOME, su Plasma c'è già Klipper)
- Organizzazione automatica del menu applicazioni in cartelle (solo GNOME; Plasma raggruppa già per categoria)

**Git**
- Configurazione globale con delta come pager e alias utili

## Requisiti

- **Ubuntu** 24.04+ oppure **Fedora** 44+
- Desktop: **GNOME** e **KDE Plasma** supportati senza modifiche. Gli script rilevano il desktop e adattano i passi specifici (menu applicazioni, clipboard manager, database); su altri DE i passi GNOME-only vengono saltati senza errori.
- Utente normale con privilegi `sudo` (**non** eseguire come root)
- Connessione a internet

## Uso

```bash
# Ubuntu
bash setup-dev-ubuntu.sh

# Fedora
bash setup-dev-fedora.sh
```

### Scegliere cosa installare

Ogni blocco è attivo di default (`bash setup-dev-<distro>.sh` senza argomenti installa tutto).
Le opzioni servono soprattutto a togliere:

```bash
bash setup-dev-fedora.sh --help          # elenco dei blocchi

# solo PostgreSQL, senza app desktop
bash setup-dev-fedora.sh --no-mysql --no-desktop

# ambiente minimo: niente desktop, niente IDE, niente phpenv
bash setup-dev-ubuntu.sh --no-desktop --no-vscode --no-phpenv

# aggiungere i blocchi opt-in (disattivi di default)
bash setup-dev-ubuntu.sh --jetbrains --postman --dockerdesktop
```

| Blocco | Cosa comprende |
|---|---|
| `terminal` | Starship + Tmux + Nerd Font |
| `phpenv` | phpenv + php-build + dipendenze di compilazione |
| `laravel` | Pint e `laravel/installer` globali |
| `node` | Node.js LTS via nvm |
| `python` | Python 3 + pip + pipx |
| `java` | OpenJDK |
| `mysql` | MySQL Server + mycli (su KDE usa il MariaDB preinstallato da Akonadi) |
| `postgres` | PostgreSQL + pgcli |
| `redis` | Redis |
| `docker` | Docker + Docker Compose |
| `dockerdesktop` | Docker Desktop — **opt-in**, attiva con `--dockerdesktop` |
| `apache` | Apache |
| `phpmyadmin` | phpMyAdmin (forzato off senza `apache` o `mysql`) |
| `mailpit` | Mailpit + `sendmail_path` di PHP |
| `vscode` | VS Code + estensioni |
| `jetbrains` | JetBrains Toolbox — **opt-in**, attiva con `--jetbrains` |
| `postman` | Postman — **opt-in**, attiva con `--postman` |
| `act` | act |
| `desktop` | Chrome, Telegram, VLC, MEGAsync, clipboard manager (GPaste su GNOME, Klipper su Plasma) |

`--<nome>` lo include esplicitamente, `--no-<nome>` lo esclude. Le stesse scelte si possono
passare come variabili d'ambiente `WITH_<NOME>=0` (utile negli script); la riga di comando
ha la precedenza sull'ambiente.

I default stanno in [`common/options.sh`](common/options.sh). Il riepilogo finale e
`verify.sh` seguono gli stessi flag, quindi non segnalano come mancante ciò che hai escluso.

## Struttura

```
setup-dev-ubuntu.sh    # entrypoint Ubuntu (apt)
setup-dev-fedora.sh    # entrypoint Fedora (dnf)
common/                # logica condivisa tra le due distro
├── lib.sh             # helper: output colorato, backup, keepalive sudo, riepilogo
├── options.sh         # flag WITH_* — cosa installare
├── composer.sh        # Composer (con verifica checksum)
├── phpenv.sh          # phpenv + php-build
├── php-ini-dev.sh     # php.ini di sviluppo + Xdebug
├── php-tools.sh       # tool PHP globali
├── node.sh            # Node.js via nvm
├── mailpit.sh         # Mailpit + servizio systemd
├── mkcert.sh          # certificati HTTPS locali
├── lazygit.sh         # lazygit dall'ultima release
├── gitleaks.sh        # gitleaks + hook pre-commit globale anti-segreti
├── act.sh             # act (GitHub Actions in locale)
├── cloudflared.sh     # cloudflared (tunnel HTTPS verso i siti locali)
├── setup-terminal.sh  # Starship + Tmux + Nerd Font
├── vscode-extensions.sh
├── jetbrains-toolbox.sh # JetBrains Toolbox (checksum dall'API JetBrains)
├── git-config.sh      # identità e config git globale
├── cli-aliases.sh / dev-aliases.sh
├── java-home.sh / app-folders.sh
└── verify.sh          # verifica finale di comandi e servizi
```

Gli entrypoint richiamano le parti comuni con `bash common/<parte>.sh`, passando solo le
differenze specifiche della distro (nomi pacchetti, gestore, servizi).

## Note

- **Logging**: ogni esecuzione salva l'output completo in `setup-<distro>-<timestamp>.log`.
- **Verifica**: alla fine `verify.sh` controlla che i comandi principali rispondano e che i servizi siano attivi, segnalando in giallo ciò che manca. Se un controllo fallisce lo script esce con codice diverso da 0 e il riepilogo non dichiara successo.
- **Idempotenza**: pacchetti già presenti vengono saltati; i binari pinnati (mailpit, lazygit, gitleaks, act, starship, cloudflared) si reinstallano in `/usr/local/bin` solo se manca la versione pinnata, quindi alzare il pin aggiorna davvero. La configurazione della shell sta in file gestiti `~/.bashrc.d/<nome>.sh`, riscritti a ogni esecuzione e caricati da una riga in `~/.bashrc` (Fedora la ha già di default).
- **Rete**: Apache (porte `8008`/`8443`, su NixOS solo `8008`, così 80/443 restano ai Caddy dei progetti in Docker), phpMyAdmin, la UI di Mailpit e le porte pubblicate dai container ascoltano solo su `127.0.0.1`. L'unica eccezione è l'SMTP di Mailpit (`0.0.0.0:1025`), che i container raggiungono via host-gateway. Per mostrare un sito a un altro dispositivo usa `cloudflared`.
- **KDE Plasma**: dove Akonadi ha già installato MariaDB, il blocco `mysql` lo riusa invece di installare `mysql-server` (che sarebbe in conflitto), senza rimuovere il backend di KDE PIM.
- **Azioni post-setup** suggerite a fine run: `sudo mysql_secure_installation`, eventuali versioni PHP extra con `phpenv install <versione>`.

## Personalizzazione

L'identità git si passa da fuori, e viene scritta **solo se non è già configurata**
(un rilancio non sovrascrive nome ed email reali):

```bash
GIT_USER_NAME="Mario Rossi" GIT_USER_EMAIL="mario@example.com" bash setup-dev-fedora.sh
```

Cosa installare si sceglie con le opzioni descritte sopra.

## Licenza

[MIT](LICENSE)
