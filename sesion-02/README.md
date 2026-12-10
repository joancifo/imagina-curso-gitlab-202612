# Sesión 2 · Laboratorio: auditoría de vuestra instancia GitLab

Curso *Control de Versiones con Git y GitLab Self-Managed* · Joan Cifo

En esta sesión no hace falta Docker en vuestro equipo. Trabajamos contra **vuestra instancia GitLab real**, siempre en **modo solo lectura**: miramos, medimos y anotamos. No se cambia ninguna configuración, no se crea ningún proyecto y no se reinicia ningún servicio.

Duración: **30 minutos** (16:30 a 17:00). Corrección en común: 17:00 a 17:15.

## Reglas del laboratorio

1. Solo lectura. Si un comando o una pantalla os pide confirmar un cambio, cancelad.
2. No compartáis en el chat tokens, contraseñas ni el contenido de `gitlab-secrets.json`.
3. La ficha de la Pista B contiene rutas internas del servidor: se queda en vuestro equipo.
4. En el chat solo se pega la línea **RESUMEN PARA PEGAR EN EL CHAT**.

## Preparación (todos, 3 minutos)

1. Entrad en vuestro GitLab con vuestro usuario.
2. Avatar (arriba a la derecha) > **Edit profile** > **Access** > **Personal access tokens**.
3. Cread un token con nombre `curso-sesion-02`, caducidad de **1 día** y solo estos scopes:
   - `read_api`
   - `read_repository`
4. Copiad el token. Al terminar la sesión lo revocáis desde la misma pantalla.
5. Descargad este repositorio o solo el script:

```bash
git clone https://github.com/TU_USUARIO_GITHUB/imagina-curso-gitlab-202612.git
cd imagina-curso-gitlab-202612/sesion-02
```

En Windows usad **Git Bash** (viene con Git for Windows) o el terminal de VS Code con perfil Git Bash.

## Pista A · Desde vuestro equipo (todos, por equipos)

Durante toda la sesión tenéis vuestro GitLab abierto en el navegador. En el laboratorio, cada equipo audita un proyecto:

| Equipo | Quién | Proyecto |
|---|---|---|
| Core | Nombre de la A a la L | `wolfcrm/crmv3` |
| Custom | Nombre de la M a la Z | `wolfcrm/crmv3-custom` |

### A.1 Script de inspección (5 minutos)

```bash
PROYECTOS="wolfcrm/crmv3"        ./inspeccion.sh cliente <alias>   # Equipo Core
PROYECTOS="wolfcrm/crmv3-custom" ./inspeccion.sh cliente <alias>   # Equipo Custom
```

El script pide la URL de GitLab y el token (no se muestra al escribirlo). Sin `PROYECTOS`, revisa los dos proyectos.

Qué hace, todo en solo lectura:

| Bloque | Qué comprueba | Cómo |
|---|---|---|
| A1 | HTTPS y certificado | `curl` a `/users/sign_in` y `openssl s_client` |
| A2 | Sondas de salud desde fuera | `GET /-/health`, `/-/readiness`, `/-/liveness` |
| A3 | Versión e identidad | `GET /api/v4/metadata` y `/api/v4/user` |
| A4 | Proyecto | `GET /api/v4/projects/:id`, ramas, etiquetas, ramas protegidas |
| A5 | Histórico | clon parcial (`--filter=blob:none`) en carpeta temporal y `git log` |

Los mismos datos a mano, por si queréis repetir alguno:

```bash
# Versión de la instancia
curl --header "PRIVATE-TOKEN: <token>" "https://<gitlab>/api/v4/metadata"

# Sondas de salud (desde fuera suelen dar 404: la IP no está en la allowlist)
curl -i "https://<gitlab>/-/readiness"

# Histórico, sobre un clon
git rev-list --count HEAD                    # commits
git rev-list --count --merges HEAD           # merge commits (con el puente: 0)
git log --grep='^git-svn-id:' --oneline | wc -l
git log -1 --format=%B --grep='^git-svn-id:' # última revisión SVN sincronizada
git shortlog -sne HEAD | head                # autores
```

### A.2 Recorrido por la interfaz (10 minutos)

Abrid cada pantalla y anotad la respuesta en la ficha.

| # | Dónde | Qué buscar |
|---|---|---|
| 1 | `https://<gitlab>/help` | Versión y edición que muestra la página de ayuda |
| 2 | Vuestro proyecto > **Code** > **Repository graph** | ¿Una sola línea o ramas que se unen? |
| 3 | Vuestro proyecto > **Code** > **Commits** | Abrid el commit más reciente con `git-svn-id` y localizad la revisión SVN |
| 4 | Vuestro proyecto > **Code** > **Branches** y **Tags** | Cuántas hay y cuáles aparecen como protegidas |
| 5 | Vuestro proyecto > **Manage** > **Members** | Vuestro rol en el proyecto y en el grupo `wolfcrm` |
| 6 | El proyecto del otro equipo > **Code** > **Repository graph** | Comparad con el punto 2 |

## Pista B · En el servidor Docker (solo quien tenga acceso SSH al host de GitLab)

```bash
./inspeccion.sh servidor <alias>
# si vuestro usuario no está en el grupo docker:
DOCKER="sudo docker" ./inspeccion.sh servidor <alias>
# si el contenedor no se detecta solo:
CONTENEDOR=gitlab ./inspeccion.sh servidor <alias>
# añade gitlab-rake gitlab:check SANITIZE=true (tarda varios minutos):
./inspeccion.sh servidor <alias> --completo
```

| Bloque | Qué comprueba | Comando base |
|---|---|---|
| B1 | Imagen, estado, reinicio, shm, puertos | `docker inspect`, `docker port` |
| B2 | Volúmenes persistentes | `docker inspect -f '{{range .Mounts}}...'` |
| B3 | Servicios internos | `docker exec <c> gitlab-ctl status` |
| B4 | Sondas desde localhost | `curl http://localhost/-/readiness?all=1` dentro del contenedor |
| B5 | Versión y entorno | `docker exec <c> gitlab-rake gitlab:env:info` |
| B6 | Ajustes activos de `gitlab.rb` | `grep -Ev '^\s*(#|$)'`, con valores sensibles ocultos |
| B7 | Certificados y caducidad | `/etc/gitlab/ssl`, `/etc/gitlab/trusted-certs` |
| B8 | Capacidad | `docker stats`, `df -h`, `du -sh` |
| B9 | Backups existentes | `ls` de `backup_path` y `/etc/gitlab/config_backup`, cron |
| B10 | Logs | última reconfiguración, errores 5xx, `nginx/gitlab_error.log` |

## Ficha: preguntas que debéis poder responder

1. Versión y edición exactas de la instancia. ¿Cuál es la siguiente parada obligatoria de actualización?
2. ¿Vuestro equipo confía en el certificado? ¿Quién lo emite y cuándo caduca?
3. ¿Qué devuelven las sondas de salud desde vuestro equipo? ¿Por qué?
4. En vuestro proyecto: ¿el histórico es lineal? ¿Qué método de merge tiene?
5. ¿Cuántos commits llevan `git-svn-id`? ¿Cuál es la última revisión SVN sincronizada? ¿Hay commits posteriores?
6. ¿Hay autores sin mapear (emails con formato `usuario@UUID`)?
7. (Pista B) ¿Persisten `/etc/gitlab`, `/var/log/gitlab` y `/var/opt/gitlab`? ¿Hay ajustes en `GITLAB_OMNIBUS_CONFIG`?
8. (Pista B) ¿Existe backup de aplicación, backup de configuración y una copia de `gitlab-secrets.json` fuera del servidor? ¿Podríais restaurar hoy?

## Ejercicio del Tema 4 · Verificad la configuración desde fuera (16:05 a 16:15)

Todos, solo lectura, en Git Bash:

```bash
read -r  URL     # https://<vuestro-gitlab>
read -rs T       # vuestro token (no se ve ni queda en el historial)

# 1. external_url: ¿la URL de clonado coincide en esquema y host con la vuestra?
curl -s -H "PRIVATE-TOKEN: $T" "$URL/api/v4/projects/wolfcrm%2Fcrmv3" | grep -o '"http_url_to_repo":"[^"]*"'

# 2. Clonado por HTTPS (usuario: cualquiera · contraseña: el token)
git ls-remote "$URL/wolfcrm/crmv3.git" HEAD

# 3. Certificado: emisor y caducidad
H=${URL#https://}
echo | openssl s_client -connect "$H:443" -servername "$H" 2>/dev/null \
  | openssl x509 -noout -issuer -enddate

# 4. ¿HTTP redirige a HTTPS?
curl -sI "http://$H/" | grep -iE '^(HTTP|location)'
```

En el chat: `1 sí/no · 2 <hash de 7 caracteres> · 3 <emisor> <fecha> · 4 sí/no`.

## Ejercicio del Tema 5 · Plan de backup de vuestra instancia (17:32 a 17:40)

Por equipos, con los datos de vuestra ficha. Rellenad `plan-backup.md` y pegad en el chat los valores 3, 4 y 5.

## Al terminar

- Pegad en el chat la línea **RESUMEN PARA PEGAR EN EL CHAT**.
- Revocad el token `curso-sesion-02`.

## Referencias

- Instalación en Docker: https://docs.gitlab.com/install/docker/installation/
- Sondas de salud: https://docs.gitlab.com/administration/monitoring/health_check/
- API de metadatos: https://docs.gitlab.com/api/metadata/
- Logs: https://docs.gitlab.com/administration/logs/
- Backups: https://docs.gitlab.com/administration/backup_restore/backup_gitlab/
- git svn: https://git-scm.com/docs/git-svn
