# Uruchamia zadania z Linuksa w czystym Ubuntu.
#   docker build -t linux-zadania Część2_ZadanieDomowe/
#   docker run --rm linux-zadania
# Uwaga: w kontenerze krok z ufw jest pomijany (ufw potrzebuje iptables jądra hosta).
FROM ubuntu:24.04

WORKDIR /opt/zadanie
COPY scripts/ ./scripts/
RUN chmod +x scripts/*.sh

CMD ["bash", "scripts/run-all.sh"]
