# System_monitoring# SysMonitor — Outil Bash de supervision système

Un script Bash léger et coloré pour surveiller les performances système : CPU, mémoire, disque, swap et uptime.  
Compatible Linux (Arch, Debian, Ubuntu…).

## Fonctionnalités

- Détection automatique de l’hôte et de la session
- Indicateurs colorés selon les seuils
- Options :
  - `--once` → exécution unique (par défaut)
  - `--loop <sec>` → rafraîchit toutes les X secondes
  - `--log <fichier>` → sauvegarde la sortie dans un fichier log

## Installation

```bash
git clone https://github.com/<ton_user>/SysMonitor.git
cd SysMonitor
chmod +x system_monitor.sh


## Utilisations

./system_monitor.sh --once
./system_monitor.sh --loop 5
./system_monitor.sh --loop 10 --log ~/sysmonitor.log

## Exemples de sortie (sans couleur)

======================= SysMonitor =======================

Hôte : arch-romain
Bonjour romain
On est le 2025-11-03 15:47
Cette session dure depuis up 7 hours, 27 minutes

Mémoire utilisée : 5,4Gi/15Gi
Aucun swap détecté
Espace libre (/) : 843G (utilisation 4%)
CPU utilisé : 3%

==========================================================



