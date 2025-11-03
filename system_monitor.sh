#!/usr/bin/env bash
set -euo pipefail

# ---------- Aide ----------
usage() {
  cat <<EOF
Usage: $0 [--once] [--loop SECONDES] [--log FICHIER]

  --once           Exécute une seule fois (comportement par défaut)
  --loop SECONDES  Rafraîchit toutes les SECONDES
  --log FICHIER    Ajoute la sortie dans FICHIER (en plus de l'écran)
  -h, --help       Affiche cette aide

Exemples :
  $0 --once
  $0 --loop 5
  $0 --loop 10 --log /tmp/sysmon.log
EOF
}

# ---------- Parsing des options ----------
INTERVAL=0     # 0 = une seule exécution
LOG_FILE=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --once)
      INTERVAL=0
      shift
      ;;
    --loop)
      if [[ $# -lt 2 ]]; then
        echo "Erreur: --loop nécessite une valeur en secondes" >&2
        exit 1
      fi
      INTERVAL="$2"
      shift 2
      ;;
    --log)
      if [[ $# -lt 2 ]]; then
        echo "Erreur: --log nécessite un chemin de fichier" >&2
        exit 1
      fi
      LOG_FILE="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Option inconnue: $1" >&2
      usage
      exit 1
      ;;
  esac
done

# ---------- Couleurs ----------
if command -v tput >/dev/null 2>&1 && [ -n "${TERM-}" ]; then
  green="$(tput setaf 2)"
  yellow="$(tput setaf 3)"
  blue="$(tput setaf 4)"
  red="$(tput setaf 1)"
  reset="$(tput sgr0)"
else
  green=""; yellow=""; blue=""; red=""; reset=""
fi

# ---------- Fonction principale ----------
monitor_once() {
  date_now="$(date '+%Y-%m-%d %H:%M')"
  user="$(whoami)"
  session="$(uptime -p)"

  # Mémoire
  memoire="$(free -h | awk '/Mem:/ {print $3 "/" $2}')"
  swap_total="$(free -b | awk '/Swap:/ {print $2}')"
  swap="$(free -h | awk '/Swap:/ {print $3 "/" $2}')"

  # Disque racine
  espace_disque_perso="$(df -h / | awk 'NR==2 {print $4}')"
  espace_disque_pct_raw="$(df -P / | awk 'NR==2 {print $5}')"   # ex: 42%
  espace_disque_pct="${espace_disque_pct_raw%\%}"               # -> 42 sans %

  # CPU utilisé = 100 - idle
  cpu_used="$(
    top -bn1 | awk -F'[, ]+' '/Cpu\(s\)/ {
      for(i=1;i<=NF;i++) if($i ~ /id/){printf("%.0f", 100-$(i-1)); exit}
    }'
  )"

  # Hostname
  if command -v hostname >/dev/null 2>&1; then
    host="$(hostname)"
  else
    host="$(cat /etc/hostname 2>/dev/null || echo 'unknown')"
  fi

  # Seuils disque
  if   (( espace_disque_pct < 35 )); then dcolor="$green"
  elif (( espace_disque_pct < 75 )); then dcolor="$yellow"
  else                                  dcolor="$red"
  fi

  # Seuils CPU
  if   (( cpu_used < 35 )); then ccolor="$green"
  elif (( cpu_used < 75 )); then ccolor="$yellow"
  else                           ccolor="$red"
  fi

  # ---------- Affichage ----------
  echo "${yellow}======================= SysMonitor =======================${reset}"
  echo
  echo "${yellow}Hôte :${reset} ${blue}${host}${reset}"
  echo
  echo "${blue}Bonjour ${green}${user}${reset}"
  echo "On est le ${green}${date_now}${reset}"
  echo "Cette session dure depuis ${green}${session}${reset}"
  echo
  echo "${blue}Mémoire utilisée :${reset} ${memoire}"

  if (( swap_total > 0 )); then
    echo "${blue}Swap :${reset} ${swap}"
  else
    echo "${yellow}Aucun swap détecté${reset}"
  fi

  echo "${blue}Espace libre (/) :${reset} ${espace_disque_perso} (utilisation ${dcolor}${espace_disque_pct_raw}${reset})"
  echo "${blue}CPU utilisé :${reset} ${ccolor}${cpu_used}%${reset}"
  echo
  echo "${yellow}==========================================================${reset}"
}

# ---------- Gestion du logging ----------
if [[ -n "$LOG_FILE" ]]; then
  # Duplique toute la sortie (stdout+stderr) vers le fichier
  mkdir -p "$(dirname "$LOG_FILE")"
  exec > >(tee -a "$LOG_FILE") 2>&1
fi

# ---------- Boucle principale ----------
if (( INTERVAL == 0 )); then
  # Mode --once (par défaut)
  monitor_once
else
  # Mode --loop N secondes
  while true; do
    clear
    monitor_once
    sleep "$INTERVAL"
  done
fi
