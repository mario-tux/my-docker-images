#!/bin/sh
set -eu

# Sostituito in fase di build con il valore dell'ARG USERNAME.
PASEO_USER="@USERNAME@"
SUDOERS_FILE=/etc/sudoers.d/paseo-relay
DEFAULT_CMD_FILE=/usr/local/share/paseo-custom/default-cmd.sh

if [ "$(id -u)" -eq 0 ]; then
    if [ "${PASEO_SUDO_ENABLED:-}" = "true" ]; then
        # Scrittura atomica: sudo ignora i file in sudoers.d che contengono
        # un punto, quindi il file temporaneo non viene mai letto a metà.
        tmp=$(mktemp /etc/sudoers.d/.paseo-relay.XXXXXX)
        printf '%s ALL=(ALL) NOPASSWD:ALL\n' "$PASEO_USER" > "$tmp"
        chmod 0440 "$tmp"
        if ! visudo -cqf "$tmp"; then
            rm -f "$tmp"
            echo "Errore: regola sudoers non valida per l'utente $PASEO_USER" >&2
            exit 1
        fi
        mv -f "$tmp" "$SUDOERS_FILE"
        echo "Sudo abilitato senza password per l'utente $PASEO_USER (PASEO_SUDO_ENABLED=true)"
    else
        rm -f "$SUDOERS_FILE"
        echo "Sudo non abilitato (PASEO_SUDO_ENABLED non è true)"
    fi
elif [ "${PASEO_SUDO_ENABLED:-}" = "true" ]; then
    echo "Errore: PASEO_SUDO_ENABLED=true richiede che il container parta come root (rimuovi 'user:' o '--user')" >&2
    exit 1
fi

# Antepone a "$@" l'ENTRYPOINT originale di Paseo (e usa il suo CMD se non
# sono stati passati argomenti); imposta BASE_HAS_ENTRYPOINT.
. "$DEFAULT_CMD_FILE"

if [ $# -eq 0 ]; then
    echo "Errore: nessun comando da eseguire" >&2
    exit 1
fi

# L'entrypoint originale di Paseo va avviato come root: sistema i permessi
# delle directory e scende da solo all'utente paseo tramite gosu. Senza di
# esso (build locali con un comando semplice) il cambio utente avviene qui.
if [ "$(id -u)" -eq 0 ] && [ "$BASE_HAS_ENTRYPOINT" -eq 0 ]; then
    exec runuser -u "$PASEO_USER" -- "$@"
fi
exec "$@"
