#!/usr/bin/env bash
# SOLUCIÓN COMPLETA del laboratorio de la Sesión 1 (uso del formador).
# Se ejecuta dentro de la estación como usuario alumno:
#   ./lab.sh solucion <alias>
# Parte de un laboratorio recién creado (./lab.sh reiniciar <alias>).
set -euo pipefail
export LANG=C.UTF-8
SVN=svn://svn/producto
cd ~/lab

paso() { printf '\n\033[1;34m== %s ==\033[0m\n' "$*"; }

paso "1. Explorar el repositorio SVN"
svn ls "$SVN"
svn ls "$SVN/trunk"
svn log -q "$SVN" | head -8
svn propget svn:ignore -R "$SVN/trunk/core"

paso "2. Mapa de autores SVN -> Git"
svn log -q "$SVN" \
  | awk -F'|' '/^r/ {gsub(/^ +| +$/,"",$2); print $2" = "$2" <"$2"@empresa.local>"}' \
  | sort -u > authors.txt
sed -i 's/^(no author) = .*/(no author) = Proceso automatico <sistema@empresa.local>/' authors.txt
cat authors.txt

paso "3. Migrar Core y Custom a dos repositorios Git"
git svn clone "$SVN/trunk/core"   core   --authors-file="$HOME/lab/authors.txt" -q
git svn clone "$SVN/trunk/custom" custom --authors-file="$HOME/lab/authors.txt" -q

paso "4. Validar la migración"
for repo in core custom; do
  echo "$repo: SVN=$(svn log -q "$SVN/trunk/$repo" | grep -c '^r')  Git=$(git -C "$repo" rev-list --count HEAD)"
done
git -C core log --format='%an <%ae>' | sort | uniq -c

rm -rf /tmp/val && mkdir -p /tmp/val/git-core
svn export -q "$SVN/trunk/core" /tmp/val/svn-core
git -C core archive HEAD | tar -x -C /tmp/val/git-core
diff -r /tmp/val/svn-core /tmp/val/git-core || true

git -C core log --oneline -G "pass = '"
for h in $(git -C core log --format=%h -G "pass = '"); do
  echo "$h -> r$(git -C core svn find-rev "$h")"
done

cat > hallazgos.txt <<'EOF'
REVISION_SECRETO=r6
DIRECTORIOS_VACIOS=cache,uploads
EOF
cat hallazgos.txt

paso "5. Publicar en GitLab (simulado)"
git -C core   remote add gitlab /remoto/producto/core.git
git -C custom remote add gitlab /remoto/producto/custom.git
git -C core   push -q gitlab HEAD:main
git -C custom push -q gitlab HEAD:main
git ls-remote /remoto/producto/core.git

paso "6. Puente bidireccional"
simular-commit-svn
cd core
git svn rebase
git config svn.addAuthorFrom true
git config svn.useLogAuthor true
git svn show-ignore > .gitignore
git add .gitignore
git commit -q -m "Añadir .gitignore traducido desde svn:ignore"
git svn dcommit --username svc-puente
svn log -l 2 -v "$SVN/trunk/core"
git log -3 --format='%h %an <%ae> | %s'
git push -q gitlab HEAD:main

paso "7. Verificación"
verificar
