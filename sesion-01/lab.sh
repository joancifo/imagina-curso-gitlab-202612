#!/usr/bin/env bash
# Gestión del laboratorio de la Sesión 1 (una copia aislada por alumno).
#
#   ./lab.sh construir                 Construye las imágenes (una vez por servidor)
#   ./lab.sh arrancar  <alias>         Levanta tu laboratorio
#   ./lab.sh entrar    <alias>         Abre una terminal en tu estación de trabajo
#   ./lab.sh verificar <alias>         Autocorrección del laboratorio
#   ./lab.sh estado    <alias>         Estado de tus contenedores
#   ./lab.sh reiniciar <alias>         Borra tu laboratorio y lo crea de nuevo desde cero
#   ./lab.sh parar     <alias>         Detiene y elimina tu laboratorio (contenedores y volúmenes)
#   ./lab.sh listar                    Laboratorios activos en este servidor
#   ./lab.sh solucion  <alias>         (Formador) Ejecuta la solución completa
set -euo pipefail
cd "$(dirname "$0")"

uso() { sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'; exit 1; }

cmd="${1:-}"
alias_="${2:-${ALUMNO:-}}"

necesita_alias() {
  if [[ ! "$alias_" =~ ^[a-z0-9][a-z0-9-]{1,19}$ ]]; then
    echo "Indica tu alias: minúsculas, números o guiones (2-20 caracteres). Ejemplo: ./lab.sh $cmd ana" >&2
    exit 1
  fi
  export ALUMNO="$alias_"
  PROYECTO="s1-$alias_"
}

dc() { docker compose -p "$PROYECTO" "$@"; }

case "$cmd" in
  construir)
    docker compose build
    ;;
  arrancar)
    necesita_alias
    dc up -d --wait
    echo
    echo "Laboratorio '$PROYECTO' listo. Entra con: ./lab.sh entrar $alias_"
    ;;
  entrar)
    necesita_alias
    dc exec -u alumno -w /home/alumno/lab estacion bash -l
    ;;
  verificar)
    necesita_alias
    dc exec -u alumno estacion verificar
    ;;
  estado)
    necesita_alias
    dc ps
    ;;
  reiniciar)
    necesita_alias
    dc down -v
    dc up -d --wait
    echo "Laboratorio '$PROYECTO' recreado desde cero."
    ;;
  parar)
    necesita_alias
    dc down -v
    ;;
  listar)
    docker ps --filter "label=com.docker.compose.service=estacion" \
      --format 'table {{.Label "com.docker.compose.project"}}\t{{.Status}}'
    ;;
  solucion)
    necesita_alias
    dc exec -T -u alumno estacion bash -s < formador/solucion.sh
    ;;
  *)
    uso
    ;;
esac
