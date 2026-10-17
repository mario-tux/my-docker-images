FROM ghcr.io/getpaseo/paseo:latest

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

RUN npm install -g @anthropic-ai/claude-code \
    && npm install -g @openai/codex \
    && npm install -g @opencode/cli \
    && npm install -g --ignore-scripts @earendil-works/pi-coding-agent

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
