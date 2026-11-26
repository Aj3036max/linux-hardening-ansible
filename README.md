# 🐧 Linux Hardening with Ansible

![Ansible](https://github.com/Aj3036max/linux-hardening-ansible/actions/workflows/ansible.yml/badge.svg)
![Ansible](https://img.shields.io/badge/ansible-role-EE0000?logo=ansible&logoColor=white)
![CIS](https://img.shields.io/badge/CIS-benchmark-blue)

Rôle **Ansible** qui durcit automatiquement un serveur **Ubuntu / Debian** selon les recommandations
du **CIS Benchmark** et de l'**ANSSI**. Idempotent, entièrement paramétrable, testé en CI sur une vraie machine.

## 🛡️ Ce que fait le rôle

| Domaine | Mesures |
|---|---|
| **SSH** | root interdit, clés uniquement, algorithmes modernes (curve25519, chacha20, AES-GCM), MaxAuthTries 3, pas de forwarding, bannière légale, config validée par `sshd -t` avant application (pas de lock-out) |
| **Pare-feu** | UFW : tout refusé en entrée sauf SSH avec rate-limiting (`limit`) |
| **Anti brute force** | fail2ban sur SSH, bannissement progressif des récidivistes |
| **Noyau** | 24 paramètres sysctl : anti-spoofing, anti-redirections ICMP, SYN cookies, ASLR, kptr/dmesg restrict, ptrace limité |
| **Modules** | désactivation de cramfs, hfs, udf, dccp, sctp, usb-storage… |
| **Audit** | auditd : surveillance de passwd/shadow, sudoers, SSH, cron, chargement de modules, commandes root ; règles **immuables** |
| **Comptes** | mots de passe ≥ 14 caractères (pwquality), journalisation complète de sudo, permissions des fichiers sensibles, umask 027, pas de core dumps |
| **Paquets** | suppression de telnet / rsh / nis, **mises à jour de sécurité automatiques** |

## 🚀 Utilisation

```bash
ansible-galaxy collection install -r requirements.yml

# Simulation : affiche ce qui changerait, sans rien modifier
ansible-playbook -i inventory/hosts.ini site.yml --check --diff

# Application
ansible-playbook -i inventory/hosts.ini site.yml

# Seulement une partie
ansible-playbook site.yml --tags ssh,firewall
```

Personnalisation (dans l'inventaire ou `group_vars/`) :

```yaml
hardening_ssh_port: 2222
hardening_ssh_allow_users: ["admin", "deploy"]
hardening_firewall_allowed_tcp_ports: [2222, 80, 443]
```

Toutes les variables : [`roles/hardening/defaults/main.yml`](roles/hardening/defaults/main.yml)

> ⚠️ Vérifiez que votre clé SSH fonctionne **avant** d'appliquer : l'authentification par mot de passe est désactivée.

## 🧪 Tester en local

```bash
vagrant up                            # VM Ubuntu 24.04
./scripts/audit-lynis.sh              # score Lynis AVANT
ansible-playbook site.yml
./scripts/audit-lynis.sh              # score Lynis APRÈS
```

## ✅ CI

1. **yamllint** + `--syntax-check` + **ansible-lint** (profil `production`, le plus strict)
2. **Application réelle** du rôle sur un runner Ubuntu 24.04
3. **Test d'idempotence** : le 2e passage doit afficher `changed=0`
4. **Vérifications** : `sshd -T`, UFW actif, jail fail2ban, ASLR

## 📁 Structure

```
site.yml                         playbook principal
roles/hardening/
├── defaults/main.yml            variables personnalisables
├── vars/main.yml                valeurs sysctl
├── tasks/                       packages, ssh, kernel, firewall, fail2ban, auditd, accounts
├── templates/                   sshd_hardening.conf.j2, jail.local.j2
├── files/hardening.rules        règles auditd
└── handlers/main.yml
```

## 📚 Ce que j'ai appris

- Écrire un rôle Ansible propre, idempotent et paramétrable
- Les recommandations CIS / ANSSI pour Linux et la raison de chaque réglage
- Éviter de se bloquer hors d'un serveur (validation `sshd -t`, ordre des règles pare-feu)
- Tester de l'infrastructure en CI (idempotence, vérifications post-déploiement)
