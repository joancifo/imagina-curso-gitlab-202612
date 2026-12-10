#!/usr/bin/env bash
# =============================================================================
#  Sesión 2 · Laboratorio "Auditoría de vuestra instancia GitLab"
#  Curso: Control de Versiones con Git y GitLab Self-Managed · Joan Cifo
#
#  SOLO LECTURA. Este script no modifica nada:
#    - Hacia GitLab solo hace peticiones GET y un clon parcial en una carpeta
#      temporal de tu equipo, que se borra al terminar.
#    - En el servidor solo ejecuta consultas (docker inspect, gitlab-ctl status,
#      gitlab-rake gitlab:env:info, ls, du, df, tail).
#
#  Uso:
#    ./inspeccion.sh cliente  [alias]     desde tu equipo (Git Bash, WSL, Linux, macOS)
#    ./inspeccion.sh servidor [alias]     en el host Docker donde corre GitLab
#    ./inspeccion.sh servidor [alias] --completo   añade gitlab-rake gitlab:check
#
#  Variables opcionales:
#    GITLAB_URL     https://gitlab.tuempresa.local   (si falta, se pregunta)
#    GITLAB_TOKEN   token personal read_api + read_repository (si falta, se pregunta sin eco)
#    PROYECTOS      "wolfcrm/crmv3 wolfcrm/crmv3-custom"
#    CONTENEDOR     nombre del contenedor GitLab (si falta, se detecta)
#    DOCKER         "docker" o "sudo docker"
# =============================================================================
set -u

MODO="${1:-ayuda}"
ALIAS="${2:-${USER:-${USERNAME:-alumno}}}"
COMPLETO="${3:-}"
ALIAS="$(printf '%s' "$ALIAS" | tr -c 'A-Za-z0-9_.-' '_' )"
FICHA="ficha-${ALIAS}-${MODO}.md"
PROYECTOS="${PROYECTOS:-wolfcrm/crmv3 wolfcrm/crmv3-custom}"
DOCKER="${DOCKER:-docker}"

if [ -t 1 ]; then V=$'\e[32m'; A=$'\e[33m'; R=$'\e[31m'; N=$'\e[1m'; X=$'\e[0m'; else V=; A=; R=; N=; X=; fi
titulo() { printf '\n%s== %s ==%s\n' "$N" "$1" "$X"; printf '\n## %s\n\n' "$1" >> "$FICHA"; }
ok()     { printf '  %s[OK]%s %s\n' "$V" "$X" "$1"; printf -- '- [OK] %s\n' "$1" >> "$FICHA"; }
aviso()  { printf '  %s[!!]%s %s\n' "$A" "$X" "$1"; printf -- '- [!!] %s\n' "$1" >> "$FICHA"; }
dato()   { local pad=$(( 36 - ${#1} )); [ "$pad" -lt 1 ] && pad=1; printf '  %s%*s%s\n' "$1" "$pad" '' "$2"; printf -- '- **%s** %s\n' "$1" "$2" >> "$FICHA"; }
bloque() { sed 's/^/      /'; }
bloque_ficha() { { printf '```\n'; cat; printf '```\n'; } >> "$FICHA"; }

# Extrae el primer valor de una clave en un JSON de una línea (sin depender de jq)
json_get() {
  printf '%s' "$1" | tr -d '\n' | sed -n "s/.*\"$2\":[[:space:]]*\(\"[^\"]*\"\|[^,}]*\).*/\1/p" | head -1 | tr -d '"'
}
json_first() {
  # primera aparición (la de nivel superior en objetos de proyecto)
  printf '%s' "$1" | tr -d '\n' | grep -o "\"$2\":[[:space:]]*\(\"[^\"]*\"\|[^,}]*\)" | head -1 | sed "s/\"$2\":[[:space:]]*//; s/\"//g"
}
urlenc() { printf '%s' "$1" | sed 's|/|%2F|g'; }

ayuda() {
  sed -n '2,24p' "$0" | sed 's/^# \{0,1\}//'
}

# -----------------------------------------------------------------------------
#  PISTA A · DESDE TU EQUIPO
# -----------------------------------------------------------------------------
cliente() {
  for c in curl git sed grep; do
    command -v "$c" >/dev/null 2>&1 || { echo "${R}Falta '$c'. En Windows usa Git Bash.${X}"; exit 1; }
  done

  if [ -z "${GITLAB_URL:-}" ]; then read -r -p "URL de vuestro GitLab (ej. https://gitlab.empresa.local): " GITLAB_URL; fi
  GITLAB_URL="${GITLAB_URL%/}"
  case "$GITLAB_URL" in http://*|https://*) ;; *) GITLAB_URL="https://$GITLAB_URL" ;; esac
  if [ -z "${GITLAB_TOKEN:-}" ]; then read -r -s -p "Token personal (no se muestra): " GITLAB_TOKEN; echo; fi
  [ -n "$GITLAB_TOKEN" ] || { echo "${R}Sin token no se puede consultar la API.${X}"; exit 1; }

  TMP="$(mktemp -d 2>/dev/null || mktemp -d -t inspeccion)"
  trap 'rm -rf "$TMP"' EXIT
  HDR="$TMP/cabecera"; printf 'PRIVATE-TOKEN: %s\n' "$GITLAB_TOKEN" > "$HDR"; chmod 600 "$HDR"
  CURL=(curl -sS --connect-timeout 10 --max-time 60)
  if curl -V 2>/dev/null | grep -qi schannel; then CURL+=(--ssl-no-revoke); fi

  : > "$FICHA"
  printf '# Ficha de inspección · Pista A (cliente)\n\n- Alias: %s\n- Fecha: %s\n- Instancia: %s\n' \
    "$ALIAS" "$(date '+%Y-%m-%d %H:%M')" "$GITLAB_URL" >> "$FICHA"
  echo "${N}Inspección de solo lectura de ${GITLAB_URL}${X}"

  # ---- A1. Conectividad y certificado ---------------------------------------
  titulo "A1. Conectividad HTTPS y certificado"
  local code err
  code="$("${CURL[@]}" -o /dev/null -w '%{http_code}' "$GITLAB_URL/users/sign_in" 2>"$TMP/err")"; err="$(cat "$TMP/err")"
  if [ "$code" = "200" ]; then ok "La página de acceso responde (HTTP 200) y tu equipo confía en el certificado"
  elif printf '%s' "$err" | grep -qiE 'certificate|SSL|schannel'; then
    aviso "Tu equipo NO confía en el certificado: $(printf '%s' "$err" | head -1)"
    aviso "Suele indicar CA corporativa no instalada en el equipo. Lo vemos en el Tema 4 (cadenas de confianza)."
    CURL+=(-k); code="$("${CURL[@]}" -o /dev/null -w '%{http_code}' "$GITLAB_URL/users/sign_in" 2>/dev/null)"
    dato "HTTP (ignorando el certificado):" "$code"
  else aviso "Respuesta HTTP $code. $err"; fi

  local host port
  host="$(printf '%s' "$GITLAB_URL" | sed -E 's|^https?://||; s|/.*||')"; port=443
  case "$host" in *:*) port="${host##*:}"; host="${host%%:*}" ;; esac
  if [[ "$GITLAB_URL" == https://* ]] && command -v openssl >/dev/null 2>&1; then
    local cert
    cert="$(echo | openssl s_client -connect "$host:$port" -servername "$host" 2>/dev/null | openssl x509 -noout -subject -issuer -enddate 2>/dev/null)"
    if [ -n "$cert" ]; then
      dato "Certificado, sujeto:" "$(printf '%s\n' "$cert" | sed -n 's/^subject=//p')"
      dato "Certificado, emisor:" "$(printf '%s\n' "$cert" | sed -n 's/^issuer=//p')"
      dato "Certificado, caduca:" "$(printf '%s\n' "$cert" | sed -n 's/^notAfter=//p')"
    else aviso "No se pudo leer el certificado con openssl"; fi
  fi

  # ---- A2. Sondas de salud desde fuera --------------------------------------
  titulo "A2. Sondas de salud vistas desde tu equipo"
  local p
  for p in /-/health /-/readiness /-/liveness; do
    code="$("${CURL[@]}" -o /dev/null -w '%{http_code}' "$GITLAB_URL$p" 2>/dev/null)"
    dato "$p" "HTTP $code"
  done
  echo "      200: tu IP está en monitoring_whitelist. 404: la sonda existe pero tu IP no está permitida."

  # ---- A3. Versión e identidad vía API --------------------------------------
  titulo "A3. Versión de la instancia e identidad (API)"
  local meta yo
  meta="$("${CURL[@]}" -H @"$HDR" "$GITLAB_URL/api/v4/metadata" 2>/dev/null)"
  if [ -z "$(json_get "$meta" version)" ]; then meta="$("${CURL[@]}" -H @"$HDR" "$GITLAB_URL/api/v4/version" 2>/dev/null)"; fi
  if [ -n "$(json_get "$meta" version)" ]; then
    dato "Versión:" "$(json_get "$meta" version)"
    dato "Revisión:" "$(json_get "$meta" revision)"
    local ent; ent="$(json_get "$meta" enterprise)"
    [ -n "$ent" ] && dato "Enterprise Edition:" "$ent"
  else aviso "La API no devolvió la versión. Respuesta: $(printf '%s' "$meta" | head -c 160)"; fi
  yo="$("${CURL[@]}" -H @"$HDR" "$GITLAB_URL/api/v4/user" 2>/dev/null)"
  if [ -n "$(json_first "$yo" username)" ]; then
    dato "Conectado como:" "$(json_first "$yo" username)"
    [ "$(json_first "$yo" is_admin)" = "true" ] && aviso "Tu usuario es administrador de la instancia: trabaja con cuidado"
  else aviso "El token no es válido o no tiene el scope read_api"; fi

  # ---- A4/A5. Proyectos ------------------------------------------------------
  local proj
  for proj in $PROYECTOS; do
    titulo "A4. Proyecto $proj (API)"
    local pj id rama vis mm url
    pj="$("${CURL[@]}" -H @"$HDR" "$GITLAB_URL/api/v4/projects/$(urlenc "$proj")?statistics=true" 2>/dev/null)"
    id="$(json_first "$pj" id)"
    if [ -z "$id" ] || printf '%s' "$pj" | grep -q '"message"'; then
      aviso "Sin acceso a $proj: $(printf '%s' "$pj" | head -c 120)"; continue
    fi
    rama="$(json_first "$pj" default_branch)"; vis="$(json_first "$pj" visibility)"
    mm="$(json_first "$pj" merge_method)"; url="$(json_first "$pj" http_url_to_repo)"
    dato "ID / visibilidad:" "$id / $vis"
    dato "Rama por defecto:" "$rama"
    if [ -n "$mm" ]; then
      dato "Método de merge:" "$mm"
      [ "$mm" = "ff" ] && ok "Fast-forward: compatible con el puente git svn" || aviso "Método '$mm': permite merge commits. Con el puente activo debe ser 'ff'"
    else dato "Método de merge:" "no visible con tu rol (lo enseña Joan en Settings > Merge requests)"; fi
    local tam; tam="$(json_get "$pj" repository_size)"
    [ -n "$tam" ] && dato "Tamaño del repositorio:" "$(awk -v b="$tam" 'BEGIN{printf "%.1f MB", b/1048576}')"
    local nb nt prot
    nb="$("${CURL[@]}" -H @"$HDR" "$GITLAB_URL/api/v4/projects/$id/repository/branches?per_page=100" 2>/dev/null | grep -o '"name":' | wc -l | tr -d ' ')"
    nt="$("${CURL[@]}" -H @"$HDR" "$GITLAB_URL/api/v4/projects/$id/repository/tags?per_page=100" 2>/dev/null | grep -o '"name":' | wc -l | tr -d ' ')"
    dato "Ramas / etiquetas (máx. 100):" "$nb / $nt"
    prot="$("${CURL[@]}" -H @"$HDR" -w '\n%{http_code}' "$GITLAB_URL/api/v4/projects/$id/protected_branches" 2>/dev/null)"
    if [ "$(printf '%s' "$prot" | tail -1)" = "200" ]; then
      dato "Ramas protegidas:" "$(printf '%s' "$prot" | sed '$d' | grep -o '"name":[[:space:]]*"[^"]*"' | sed 's/"name":[[:space:]]*"//; s/"$//' | tr '\n' ' ')"
    else dato "Ramas protegidas:" "no visible con tu rol (HTTP $(printf '%s' "$prot" | tail -1))"; fi

    titulo "A5. Histórico de $proj (clon parcial temporal)"
    [ -n "$url" ] || { aviso "Sin URL de clonado"; continue; }
    local askpass="$TMP/askpass.sh" dest="$TMP/repo-$id.git"
    printf '#!/bin/sh\ncase "$1" in Username*) echo oauth2 ;; *) cat "%s" | sed "s/^PRIVATE-TOKEN: //" ;; esac\n' "$HDR" > "$askpass"
    chmod 700 "$askpass"
    if ! GIT_ASKPASS="$askpass" GIT_TERMINAL_PROMPT=0 git -c credential.helper= -c http.sslVerify="$( [[ " ${CURL[*]} " == *" -k "* ]] && echo false || echo true )" \
         clone --quiet --bare --filter=blob:none "$url" "$dest" 2>"$TMP/clon.err"; then
      aviso "No se pudo clonar: $(head -2 "$TMP/clon.err" | tr '\n' ' ')"; continue
    fi
    local g=(git --git-dir="$dest")
    local total merges svn ultimo uuid primero fin
    total="$("${g[@]}" rev-list --count HEAD)"
    merges="$("${g[@]}" rev-list --count --merges HEAD)"
    svn="$("${g[@]}" log --format=%H --grep='^git-svn-id:' HEAD | wc -l | tr -d ' ')"
    dato "Commits en $rama:" "$total"
    dato "Merge commits:" "$merges"
    [ "$merges" = "0" ] && ok "Histórico lineal (0 merge commits)" || aviso "Hay merge commits: revisad si llegaron a SVN (git svn dcommit no los representa)"
    dato "Commits con línea git-svn-id:" "$svn de $total"
    if [ "$svn" -gt 0 ]; then
      ultimo="$("${g[@]}" log -1 --format=%B --grep='^git-svn-id:' HEAD | grep '^git-svn-id:' | head -1)"
      dato "Última revisión SVN sincronizada:" "${ultimo#git-svn-id: }"
      local despues; despues="$("${g[@]}" rev-list --count "$("${g[@]}" log -1 --format=%H --grep='^git-svn-id:' HEAD)..HEAD")"
      dato "Commits posteriores sin git-svn-id:" "$despues"
    else aviso "Ningún commit tiene git-svn-id: migración one-shot (--no-metadata) o puente con otro mecanismo"; fi
    primero="$("${g[@]}" log --reverse --format='%ad' --date=short HEAD | head -1)"; fin="$("${g[@]}" log -1 --format='%ad' --date=short HEAD)"
    dato "Primer / último commit:" "$primero / $fin"
    dato "Autores distintos (email):" "$("${g[@]}" log --format='%ae' HEAD | sort -u | wc -l | tr -d ' ')"
    uuid="$("${g[@]}" log --format='%ae' HEAD | grep -Eci '@[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-' )"
    [ "${uuid:-0}" -eq 0 ] && ok "Ningún autor con email UUID de SVN (mapeo de autores aplicado)" \
                            || aviso "$uuid commits con email tipo usuario@UUID: autores sin mapear"
    echo "      Top 5 autores:"
    "${g[@]}" shortlog -sne HEAD | head -5 | tee "$TMP/top" | bloque
    bloque_ficha < "$TMP/top"
    printf '%s|%s|%s|%s|%s\n' "$proj" "$total" "$merges" "$svn" "${mm:-?}" >> "$TMP/resumen"
  done

  # ---- Resumen para el chat ---------------------------------------------------
  titulo "RESUMEN PARA PEGAR EN EL CHAT"
  local ver; ver="$(json_get "$meta" version)"; local linea="$ALIAS · v${ver:-?}"
  if [ -f "$TMP/resumen" ]; then
    while IFS='|' read -r p t m s mm; do linea="$linea · ${p##*/}: ${t} commits, ${m} merges, svn-id ${s}/${t}, merge=${mm}"; done < "$TMP/resumen"
  fi
  echo "  $linea"; printf '%s\n' "$linea" >> "$FICHA"
  echo; echo "Ficha guardada en: $(pwd)/$FICHA"
}

# -----------------------------------------------------------------------------
#  PISTA B · EN EL SERVIDOR DOCKER (solo lectura)
# -----------------------------------------------------------------------------
servidor() {
  command -v ${DOCKER%% *} >/dev/null 2>&1 || { echo "${R}No encuentro docker en este equipo. La Pista B se hace en el host de GitLab.${X}"; exit 1; }
  $DOCKER info >/dev/null 2>&1 || { echo "${R}Sin permiso sobre Docker. Prueba: DOCKER=\"sudo docker\" $0 servidor $ALIAS${X}"; exit 1; }

  local c="${CONTENEDOR:-}"
  if [ -z "$c" ]; then c="$($DOCKER ps --format '{{.Names}} {{.Image}}' | awk 'tolower($2) ~ /gitlab\/gitlab-(ce|ee)/ {print $1; exit}')"; fi
  [ -n "$c" ] || { echo "${R}No encuentro un contenedor gitlab/gitlab-ce|ee en marcha. Indícalo con CONTENEDOR=nombre${X}"; exit 1; }
  local ex=($DOCKER exec "$c")

  : > "$FICHA"
  printf '# Ficha de inspección · Pista B (servidor)\n\n- Alias: %s\n- Fecha: %s\n- Host: %s\n- Contenedor: %s\n' \
    "$ALIAS" "$(date '+%Y-%m-%d %H:%M')" "$(hostname)" "$c" >> "$FICHA"
  echo "${N}Inspección de solo lectura del contenedor ${c}${X}"

  titulo "B1. Contenedor"
  dato "Imagen:" "$($DOCKER inspect -f '{{.Config.Image}}' "$c")"
  dato "Estado / salud:" "$($DOCKER inspect -f '{{.State.Status}} / {{if .State.Health}}{{.State.Health.Status}}{{else}}sin healthcheck{{end}}' "$c")"
  dato "En marcha desde:" "$($DOCKER inspect -f '{{.State.StartedAt}}' "$c")"
  dato "Política de reinicio:" "$($DOCKER inspect -f '{{.HostConfig.RestartPolicy.Name}}' "$c")"
  local shm; shm="$($DOCKER inspect -f '{{.HostConfig.ShmSize}}' "$c")"
  dato "shm_size:" "$((shm / 1048576)) MB"
  [ "$shm" -ge 268435456 ] && ok "shm_size >= 256 MB (valor recomendado en la documentación)" || aviso "shm_size por debajo de 256 MB recomendados"
  dato "Puertos publicados:" "$($DOCKER port "$c" | tr '\n' ' ')"
  local proj; proj="$($DOCKER inspect -f '{{index .Config.Labels "com.docker.compose.project"}}' "$c" 2>/dev/null)"
  [ -n "$proj" ] && [ "$proj" != "<no value>" ] && dato "Docker Compose (proyecto / fichero):" "$proj / $($DOCKER inspect -f '{{index .Config.Labels "com.docker.compose.project.config_files"}}' "$c")"

  titulo "B2. Persistencia: volúmenes"
  $DOCKER inspect -f '{{range .Mounts}}{{.Type}}  {{.Source}} -> {{.Destination}}{{println}}{{end}}' "$c" | sed '/^$/d' | tee "$TMP_B/mounts" | bloque
  bloque_ficha < "$TMP_B/mounts"
  local d
  for d in /etc/gitlab /var/log/gitlab /var/opt/gitlab; do
    grep -q -- "-> $d\$" "$TMP_B/mounts" && ok "$d persistido" || aviso "$d NO está montado: se perdería al recrear el contenedor"
  done

  titulo "B3. Servicios internos (gitlab-ctl status)"
  "${ex[@]}" gitlab-ctl status > "$TMP_B/status" 2>&1
  bloque < "$TMP_B/status"; bloque_ficha < "$TMP_B/status"
  local nrun ndown; nrun="$(grep -c '^run:' "$TMP_B/status")"; ndown="$(grep -c '^down:' "$TMP_B/status")"
  [ "$ndown" -eq 0 ] && ok "$nrun servicios en run, 0 en down" || aviso "$ndown servicios en down"

  titulo "B4. Sondas de salud desde dentro (localhost)"
  local p code
  for p in /-/health /-/readiness /-/liveness; do
    code="$("${ex[@]}" sh -c "\$(command -v curl || echo /opt/gitlab/embedded/bin/curl) -sk -o /dev/null -w '%{http_code}' http://localhost$p; true" 2>/dev/null)"
    if [ "$code" != "200" ]; then code="$("${ex[@]}" sh -c "\$(command -v curl || echo /opt/gitlab/embedded/bin/curl) -sk -o /dev/null -w '%{http_code}' https://localhost$p; true" 2>/dev/null)"; fi
    dato "$p" "HTTP $code"
  done
  "${ex[@]}" sh -c '$(command -v curl || echo /opt/gitlab/embedded/bin/curl) -sk "http://localhost/-/readiness?all=1" || true' 2>/dev/null | head -c 600 > "$TMP_B/ready"
  if [ -s "$TMP_B/ready" ]; then echo "      readiness?all=1:"; bloque < "$TMP_B/ready"; echo; bloque_ficha < "$TMP_B/ready"; fi

  titulo "B5. Versión y entorno (gitlab-rake gitlab:env:info)"
  "${ex[@]}" gitlab-rake gitlab:env:info > "$TMP_B/env" 2>&1
  grep -E '^(Version|Revision|DB Adapter|DB Version|URL|HTTP Clone URL|SSH Clone URL|Using LDAP|Using Omniauth|Ruby Version|Redis Version|Git Version|default Version|default Git Version)' "$TMP_B/env" | tee "$TMP_B/env2" | bloque
  bloque_ficha < "$TMP_B/env2"

  titulo "B6. gitlab.rb: ajustes activos (valores sensibles ocultos)"
  "${ex[@]}" sh -c "grep -Ev '^[[:space:]]*(#|$)' /etc/gitlab/gitlab.rb" 2>/dev/null \
    | sed -E "s/((password|secret|token|key|private)[^=]*=).*/\1 '***'/I" > "$TMP_B/rb"
  if [ -s "$TMP_B/rb" ]; then bloque < "$TMP_B/rb"; bloque_ficha < "$TMP_B/rb"; else dato "Ajustes activos:" "ninguno (todo por defecto o vía GITLAB_OMNIBUS_CONFIG)"; fi
  if $DOCKER inspect -f '{{range .Config.Env}}{{println .}}{{end}}' "$c" | grep -q '^GITLAB_OMNIBUS_CONFIG='; then
    aviso "Hay ajustes en GITLAB_OMNIBUS_CONFIG: no están en gitlab.rb y no persisten si se recrea el contenedor sin ellos"
    $DOCKER inspect -f '{{range .Config.Env}}{{println .}}{{end}}' "$c" | sed -n 's/^GITLAB_OMNIBUS_CONFIG=//p' \
      | tr ';' '\n' | sed -E "s/((password|secret|token|key)[^=]*=).*/\1 '***'/I; /^[[:space:]]*$/d" | bloque
  fi

  titulo "B7. Certificados"
  "${ex[@]}" sh -c 'O=/opt/gitlab/embedded/bin/openssl; [ -x "$O" ] || O=openssl; for f in /etc/gitlab/ssl/*.crt /etc/gitlab/trusted-certs/*.crt /etc/gitlab/trusted-certs/*.pem; do [ -f "$f" ] && echo "$f  $($O x509 -noout -enddate -in "$f" 2>/dev/null)"; done; true' > "$TMP_B/certs" 2>/dev/null
  if [ -s "$TMP_B/certs" ]; then bloque < "$TMP_B/certs"; bloque_ficha < "$TMP_B/certs"; else dato "Certificados propios:" "ninguno en /etc/gitlab/ssl ni trusted-certs (HTTP, Let's Encrypt o TLS terminado fuera)"; fi

  titulo "B8. Capacidad"
  $DOCKER stats --no-stream --format 'CPU {{.CPUPerc}} · Memoria {{.MemUsage}} ({{.MemPerc}})' "$c" | tee "$TMP_B/stats" | bloque
  bloque_ficha < "$TMP_B/stats"
  "${ex[@]}" df -h /etc/gitlab /var/log/gitlab /var/opt/gitlab 2>/dev/null | tee "$TMP_B/df" | bloque
  bloque_ficha < "$TMP_B/df"
  "${ex[@]}" sh -c 'du -sh /var/log/gitlab /var/opt/gitlab/backups /var/opt/gitlab/gitlab-rails/shared/artifacts 2>/dev/null; true' | tee "$TMP_B/du" | bloque
  bloque_ficha < "$TMP_B/du"

  titulo "B9. Copias de seguridad existentes"
  local bp; bp="$(grep -E "backup_path" "$TMP_B/rb" | sed -E "s/.*=[[:space:]]*['\"]([^'\"]+)['\"].*/\1/" | head -1)"; bp="${bp:-/var/opt/gitlab/backups}"
  dato "backup_path:" "$bp"
  "${ex[@]}" sh -c "ls -lt '$bp' 2>/dev/null | head -6; true" | tee "$TMP_B/bk" | bloque
  bloque_ficha < "$TMP_B/bk"
  grep -q '_gitlab_backup.tar' "$TMP_B/bk" && ok "Hay al menos un backup de aplicación" || aviso "No hay backups de aplicación en $bp"
  "${ex[@]}" sh -c 'ls -lt /etc/gitlab/config_backup 2>/dev/null | head -4; true' | tee "$TMP_B/cfg" | bloque
  grep -q 'gitlab_config_' "$TMP_B/cfg" && ok "Hay backup de configuración (gitlab-ctl backup-etc)" || aviso "No hay backups de configuración en /etc/gitlab/config_backup"
  grep -q 'backup_keep_time' "$TMP_B/rb" && ok "backup_keep_time configurado" || aviso "backup_keep_time sin configurar (por defecto 0: no se purga nada)"
  { crontab -l 2>/dev/null; cat /etc/crontab /etc/cron.d/* 2>/dev/null; } | grep -E 'gitlab-backup|backup-etc' > "$TMP_B/cron" || true
  if [ -s "$TMP_B/cron" ]; then ok "Tarea programada de backup encontrada"; bloque < "$TMP_B/cron"; bloque_ficha < "$TMP_B/cron"
  else aviso "No veo tareas cron de backup visibles para tu usuario (pueden estar en root u otra herramienta)"; fi
  "${ex[@]}" test -f /etc/gitlab/gitlab-secrets.json && ok "Existe /etc/gitlab/gitlab-secrets.json: ¿hay copia fuera del servidor?" || aviso "No encuentro gitlab-secrets.json"

  titulo "B10. Logs y última reconfiguración"
  dato "Última reconfiguración:" "$("${ex[@]}" sh -c 'ls -t /var/log/gitlab/reconfigure 2>/dev/null | head -1' | sed -E 's/\.log$//' | { read -r ts; [ -n "$ts" ] && date -d "@$ts" '+%Y-%m-%d %H:%M' 2>/dev/null || echo "${ts:-sin registros}"; })"
  dato "Errores 5xx (últimas 2000 peticiones):" "$("${ex[@]}" sh -c 'tail -n 2000 /var/log/gitlab/gitlab-rails/production_json.log 2>/dev/null | grep -c "\"status\":5"; true')"
  echo "      Últimas 5 líneas de nginx/gitlab_error.log:"
  "${ex[@]}" sh -c 'tail -n 5 /var/log/gitlab/nginx/gitlab_error.log 2>/dev/null; true' | cut -c1-160 | tee "$TMP_B/nginx" | bloque
  bloque_ficha < "$TMP_B/nginx"

  if [ "$COMPLETO" = "--completo" ]; then
    titulo "B11. gitlab-rake gitlab:check SANITIZE=true (tarda unos minutos)"
    "${ex[@]}" gitlab-rake gitlab:check SANITIZE=true > "$TMP_B/check" 2>&1
    grep -E 'Checking|\.\.\. (yes|no|OK|FAIL)|Try fixing|fail' "$TMP_B/check" | tee "$TMP_B/check2" | bloque
    bloque_ficha < "$TMP_B/check2"
  fi

  titulo "RESUMEN PARA PEGAR EN EL CHAT"
  local v; v="$(sed -n 's/^Version:[[:space:]]*//p' "$TMP_B/env" | head -1)"
  local linea="$ALIAS · servidor · v${v:-?} · servicios run $nrun / down $ndown · backups app: $(grep -c '_gitlab_backup.tar' "$TMP_B/bk") · backup config: $(grep -c 'gitlab_config_' "$TMP_B/cfg")"
  echo "  $linea"; printf '%s\n' "$linea" >> "$FICHA"
  echo; echo "Ficha guardada en: $(pwd)/$FICHA (contiene rutas internas: no la publiques)"
}

case "$MODO" in
  cliente)  cliente ;;
  servidor) TMP_B="$(mktemp -d)"; trap 'rm -rf "$TMP_B"' EXIT; servidor ;;
  *) ayuda ;;
esac
