#!/usr/bin/env bash
# Исходящая сеть контейнера: по умолчанию всё закрыто, открыты DNS и домены из allowlist.txt.
# Идея — по образцу эталонного devcontainer Claude Code; упрощено. Запускается от root при старте.
set -euo pipefail
LIST="${1:?путь к allowlist.txt}"

iptables -F; iptables -X
ipset destroy allowed 2>/dev/null || true
ipset create allowed hash:net

# Диапазоны GitHub из официального API (web, api, git).
gh_meta="$(curl -fsS https://api.github.com/meta)"
for r in $(printf '%s' "$gh_meta" | jq -r '(.web + .api + .git)[]' | grep -v ':'); do
  ipset add allowed "$r" -exist
done

# Домены из белого списка.
while IFS= read -r d || [ -n "$d" ]; do
  d="${d%%#*}"; d="$(echo "$d" | tr -d '[:space:]')"; [ -z "$d" ] && continue
  for ip in $(dig +short A "$d" | grep -E '^[0-9.]+$'); do ipset add allowed "$ip" -exist; done
done < "$LIST"

iptables -A OUTPUT -o lo -j ACCEPT
iptables -A INPUT -i lo -j ACCEPT
iptables -A OUTPUT -p udp --dport 53 -j ACCEPT
iptables -A INPUT -p udp --sport 53 -j ACCEPT
iptables -A INPUT -m state --state ESTABLISHED,RELATED -j ACCEPT
iptables -A OUTPUT -m state --state ESTABLISHED,RELATED -j ACCEPT
# Сеть хоста docker (для dev-сервера в браузере хоста).
host_net="$(ip route | awk '/default/ {print $3}' | sed 's/\.[0-9]*$/.0\/24/')"
[ -n "$host_net" ] && iptables -A OUTPUT -d "$host_net" -j ACCEPT
iptables -A OUTPUT -m set --match-set allowed dst -j ACCEPT
iptables -P INPUT DROP; iptables -P FORWARD DROP; iptables -P OUTPUT DROP

# Самопроверка: чужой сайт закрыт, GitHub открыт. Иначе контейнер не считается изолированным.
if curl -fsS --max-time 5 https://example.com >/dev/null 2>&1; then
  echo "ОШИБКА: example.com доступен — firewall не работает" >&2; exit 1
fi
curl -fsS --max-time 10 https://api.github.com/zen >/dev/null || { echo "ОШИБКА: GitHub недоступен" >&2; exit 1; }
echo "firewall: ok"
