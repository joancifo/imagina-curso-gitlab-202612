# Sesión 2 · GitLab Self-Managed en marcha

Curso *Control de Versiones con Git y GitLab Self-Managed* · Joan Cifo · Lunes 14 de diciembre de 2026

En esta sesión no hace falta Docker ni instalar nada. Joan Cifo hace las demostraciones en su instancia local y vosotros comprobáis cada cosa en **vuestro GitLab real**, siempre en **solo lectura**: miramos, medimos y anotamos.

Necesitáis:

- Vuestro GitLab abierto en el navegador durante toda la sesión.
- Git Bash (viene con Git for Windows) o cualquier terminal con `git`, `curl` y `openssl`.

## Reglas

1. Solo lectura. Si una pantalla o un comando pide confirmar un cambio, se cancela.
2. Ningún token ni contraseña se pega en el chat.
3. Las salidas de la Pista B contienen rutas internas del servidor: no se comparten en pantalla.

## 15:05 · Token de solo lectura

Vuestro GitLab › avatar › **Edit profile** › **Access** › **Personal access tokens**.

| Campo | Valor |
|---|---|
| Nombre | `curso-sesion-02` |
| Caducidad | Mañana |
| Scopes | `read_api` y `read_repository`, ninguno más |

`read_api` permite consultar la API y `read_repository` permite clonar. Ninguno de los dos permite escribir.

## 16:05 · Ejercicio del Tema 4: verificad la configuración desde fuera

```bash
URL='https://<vuestro-gitlab>'   # con el puerto si lo tiene, sin barra final
read -rs T                       # pegad el token y pulsad Enter (no se ve)

# 1. ¿La URL de clonado coincide en esquema y host con la vuestra? (external_url)
curl -s -H "PRIVATE-TOKEN: $T" "$URL/api/v4/projects/wolfcrm%2Fcrmv3" | grep -o '"http_url_to_repo":"[^"]*"'

# 2. Clonado por HTTPS (usuario: el vuestro · contraseña: el token)
git ls-remote "$URL/wolfcrm/crmv3.git" HEAD

# 3. Certificado: emisor y caducidad
HP=${URL#https://}; HOST=${HP%%:*}; PORT=${HP##*:}; [ "$PORT" = "$HP" ] && PORT=443
echo | openssl s_client -connect "$HOST:$PORT" -servername "$HOST" 2>/dev/null \
  | openssl x509 -noout -issuer -enddate

# 4. ¿HTTP redirige a HTTPS?
curl -sI --max-time 5 "http://$HOST/" | grep -iE '^(HTTP|location)'   # sin respuesta: no hay HTTP publicado
```

En el chat: `1 sí/no · 2 hash de HEAD (7 caracteres) · 3 emisor y fecha · 4 sí/no`.

## 16:19 · Sonda de salud desde vuestro equipo

```bash
curl -s -o /dev/null -w '%{http_code}\n' "$URL/-/readiness"
```

Lo esperado es `404`: la sonda existe, pero vuestra IP no está en `monitoring_whitelist`.

## 16:30 a 17:00 · Laboratorio: auditoría de vuestra instancia

| Equipo | Quién | Proyecto |
|---|---|---|
| Core | Nombre de la A a la L | `wolfcrm/crmv3` |
| Custom | Nombre de la M a la Z | `wolfcrm/crmv3-custom` |

### Pista A (todos, en Git Bash)

```bash
# 0. Preparación
URL='https://<vuestro-gitlab>'   # con el puerto si lo tiene, sin barra final
read -rs T                       # pegad el token y pulsad Enter (no se ve)
P=wolfcrm/crmv3           # Equipo Custom: P=wolfcrm/crmv3-custom
E=${P//\//%2F}            # el mismo nombre codificado para la API: wolfcrm%2Fcrmv3

# 1. Versión de la instancia  ->  "version":"19.x.y"
curl -s -H "PRIVATE-TOKEN: $T" "$URL/api/v4/metadata"

# 2. Rama por defecto, método de merge y tamaño (bytes)
curl -s -H "PRIVATE-TOKEN: $T" "$URL/api/v4/projects/$E?statistics=true" \
  | grep -oE '"(default_branch|merge_method|repository_size)":"?[^",}]*'

# 3. Clon solo del histórico, sin ficheros (usuario: el vuestro · contraseña: el token)
git clone --filter=blob:none --no-checkout "$URL/$P.git" lab-s2
cd lab-s2

# 4. ¿Histórico lineal?
git rev-list --count HEAD                   # total de commits
git rev-list --count --merges HEAD          # merge commits (con el puente: 0)
git log --oneline --graph -15               # dibujo de los últimos 15

# 5. Puente SVN
git log --grep='^git-svn-id:' --oneline | wc -l    # commits con git-svn-id
git log -1 --format=%B --grep='^git-svn-id:'       # última revisión SVN sincronizada

# 6. Autores
git shortlog -sne HEAD | head                      # autores con más commits
git log --format=%ae | grep -Ec '@[0-9a-f]{8}-[0-9a-f]{4}-'   # emails usuario@UUID: sin mapear

# 7. Limpieza
cd .. && rm -rf lab-s2
```

8. En el navegador: vuestro proyecto › **Code** › **Repository graph** y **Commits**; el proyecto del otro equipo › **Code** › **Repository graph**, para comparar.

### Pista B (solo con acceso SSH al host Docker de GitLab)

Si el contenedor tiene otro nombre, sustituid `gitlab`. Si vuestro usuario no está en el grupo `docker`, anteponed `sudo`.

```bash
docker ps --format '{{.Names}}  {{.Image}}  {{.Status}}'                  # nombre, versión y estado
docker inspect gitlab --format '{{json .Mounts}}'                          # ¿/etc/gitlab, /var/log/gitlab, /var/opt/gitlab?
docker inspect gitlab --format '{{range .Config.Env}}{{println .}}{{end}}' | grep -c OMNIBUS   # 1: hay GITLAB_OMNIBUS_CONFIG
docker exec gitlab gitlab-ctl status                                       # servicios run / down
docker exec gitlab df -h /var/opt/gitlab                                   # disco del volumen de datos
docker exec gitlab du -sh /var/opt/gitlab/backups /var/log/gitlab          # backups y logs
docker exec gitlab ls -lh /var/opt/gitlab/backups /etc/gitlab/config_backup   # backups existentes
```

### Preguntas

1. Versión exacta y siguiente parada de actualización (paso 1).
2. Rama por defecto y método de merge (paso 2).
3. ¿Histórico lineal? Commits y merge commits (paso 4).
4. Commits con `git-svn-id` y última revisión SVN (paso 5).
5. ¿Autores sin mapear, emails `usuario@UUID`? (paso 6).
6. Tamaño del repositorio en MB, para el Tema 5 (paso 2: bytes ÷ 1.048.576).
7. Pista B: ¿persisten `/etc/gitlab`, `/var/log/gitlab` y `/var/opt/gitlab`? ¿Hay `GITLAB_OMNIBUS_CONFIG`?
8. Pista B: ¿qué backups existen? ¿Podríais restaurar hoy?

### Línea para el chat

Una por persona, sin tokens ni rutas internas:

```
Core · v19.x.y · 1520 commits · 0 merges · svn-id 1520 · r4321 · 0 sin mapear · ff · 350 MB
```

## 17:32 · Ejercicio del Tema 5: plan de backup

Por equipos, con la plantilla [`plan-backup.md`](plan-backup.md). En el chat: `equipo · espacio local · espacio para restaurar · backup_keep_time`.

## Al terminar

Revocad el token `curso-sesion-02`: avatar › **Edit profile** › **Access** › **Personal access tokens** › **Revoke**.

## Documentación oficial

- Instalación en Docker: https://docs.gitlab.com/install/docker/installation/
- Configuración en Docker: https://docs.gitlab.com/install/docker/configuration/
- Sondas de salud: https://docs.gitlab.com/administration/monitoring/health_check/
- API de metadatos: https://docs.gitlab.com/api/metadata/
- Logs: https://docs.gitlab.com/administration/logs/
- Backup: https://docs.gitlab.com/administration/backup_restore/backup_gitlab/
- Restauración: https://docs.gitlab.com/administration/backup_restore/restore_gitlab/
- Rutas de actualización: https://docs.gitlab.com/update/upgrade_paths/
- git svn: https://git-scm.com/docs/git-svn
