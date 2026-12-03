#!/usr/bin/env bash
# Crea el repositorio la primera vez y arranca svnserve en primer plano.
set -euo pipefail

REPO=/srv/svn/producto

if [ ! -f "$REPO/format" ]; then
  echo "[svn] Repositorio no encontrado: generando histórico de laboratorio..."
  /usr/local/bin/seed.sh "$REPO"
  echo "[svn] Histórico generado."
fi

# La configuración de acceso se copia siempre, para poder corregirla sin regenerar el histórico
cp /etc/svn-lab/svnserve.conf /etc/svn-lab/passwd /etc/svn-lab/authz "$REPO/conf/"

echo "[svn] svnserve escuchando en svn://svn/producto"
exec svnserve --daemon --foreground --root /srv/svn --listen-host 0.0.0.0 --log-file /dev/stdout
