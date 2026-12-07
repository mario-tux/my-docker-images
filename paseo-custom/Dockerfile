ARG PASEO_BASE_IMAGE=ghcr.io/getpaseo/paseo:latest
FROM ${PASEO_BASE_IMAGE}

ARG USERNAME=paseo
ARG BASE_DEFAULT_CMD

# Resta root: l'entrypoint gestisce sudoers e poi passa a $USERNAME.
# Per una shell interattiva come utente paseo: docker exec -u paseo ...
USER root

RUN apt-get update && apt-get install -y \
    sudo \
    && rm -rf /var/lib/apt/lists/*

RUN id "$USERNAME" > /dev/null

COPY gen-default-cmd.js /tmp/gen-default-cmd.js
RUN node /tmp/gen-default-cmd.js /usr/local/share/paseo-custom/default-cmd.sh \
    && rm /tmp/gen-default-cmd.js

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN sed -i "s/@USERNAME@/$USERNAME/" /usr/local/bin/entrypoint.sh \
    && chmod 0755 /usr/local/bin/entrypoint.sh

# Hash delle versioni rilevate dalla CI: cambiando valore invalida la cache
# dei layer sottostanti, così gli agenti vengono reinstallati anche quando
# l'immagine base non è cambiata.
ARG DEPS_HASH=

ARG CLAUDE_VER=latest
ARG CODEX_VER=latest
ARG OPENCODE_VER=latest
ARG PI_VER=latest

RUN npm install -g "@anthropic-ai/claude-code@$CLAUDE_VER" \
    && npm install -g "@openai/codex@$CODEX_VER" \
    && npm install -g "@opencode/cli@$OPENCODE_VER" \
    && npm install -g --ignore-scripts "@earendil-works/pi-coding-agent@$PI_VER"

# Antigravity CLI (agy): non è su npm, si installa come binario nativo con lo
# script ufficiale. L'auto-aggiornamento è disattivato perché /usr/local/bin
# non è scrivibile da $USERNAME: gli aggiornamenti arrivano con le rebuild.
# HOME=/root evita che lo script lasci file di root nella home di $USERNAME.
ENV AGY_CLI_DISABLE_AUTO_UPDATE=true
RUN curl -fsSL https://antigravity.google/cli/install.sh -o /tmp/agy-install.sh \
    && HOME=/root bash /tmp/agy-install.sh --dir /usr/local/bin \
    && rm -rf /tmp/agy-install.sh /root/.cache/antigravity \
    && HOME=/root agy --version

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
