# Закрепить образ по digest после первой сборки: FROM node:22-bookworm@sha256:<...>
FROM node:22-bookworm

RUN apt-get update && apt-get install -y --no-install-recommends \
      git gh jq python3 iptables ipset dnsutils iproute2 sudo ca-certificates curl \
    && rm -rf /var/lib/apt/lists/*

# Claude Code. Версию закрепить, обновлять осознанно.
RUN npm install -g @anthropic-ai/claude-code

COPY init-firewall.sh /usr/local/bin/init-firewall.sh
RUN chmod 0755 /usr/local/bin/init-firewall.sh \
 && echo "node ALL=(root) NOPASSWD: /usr/local/bin/init-firewall.sh" > /etc/sudoers.d/firewall \
 && chmod 0440 /etc/sudoers.d/firewall

# Стек проекта (пример для .NET):
# RUN curl -fsSL https://dot.net/v1/dotnet-install.sh -o /tmp/di.sh && bash /tmp/di.sh --channel 9.0 --install-dir /usr/share/dotnet

USER node
WORKDIR /workspace
