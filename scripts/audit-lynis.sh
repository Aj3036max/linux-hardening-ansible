#!/usr/bin/env bash
# Mesure le score de durcissement avec Lynis (outil d'audit open source de CISOfy).
# À lancer sur la machine AVANT puis APRÈS le playbook pour comparer.
set -euo pipefail

if ! command -v lynis >/dev/null; then
  sudo apt-get update -qq && sudo apt-get install -y -qq lynis
fi

sudo lynis audit system --quick --no-colors > /tmp/lynis.txt 2>&1 || true
score=$(grep -oP "Hardening index : \K[0-9]+" /tmp/lynis.txt || echo "?")
echo "Score de durcissement Lynis : ${score}/100"
echo "Rapport complet : /tmp/lynis.txt  |  Suggestions : grep Suggestion /var/log/lynis-report.dat"
