# Plan de backup de vuestra instancia

Curso *Control de Versiones con Git y GitLab Self-Managed* · Sesión 2 · Joan Cifo

Equipo: ____________________  Fecha: 14/12/2026

Usad los datos del laboratorio: tamaño del repositorio (Pista A, paso 2: `repository_size`) y, si hicisteis la Pista B, tamaño de los backups existentes y disco libre.

| # | Dato | Cómo se calcula | Vuestro valor |
|---|---|---|---|
| 1 | Tamaño de un backup (S) | Tamaño del último `*_gitlab_backup.tar`. Si no hay, `repository_size` como cota inferior (la base de datos y las subidas lo aumentan) | |
| 2 | Días de retención local (N) | Cuántos días queréis poder volver atrás sin recurrir a la copia externa | |
| 3 | Espacio local necesario | S × N, más S si usáis `STRATEGY=copy` | |
| 4 | Espacio libre para restaurar | 3 × S en el directorio de backups | |
| 5 | `backup_keep_time` | N × 86400 segundos | |
| 6 | Línea de cron (datos) | `<min> <hora> * * * docker exec gitlab gitlab-backup create CRON=1` | |
| 7 | Línea de cron (configuración) | `<min> <hora> * * * docker exec gitlab gitlab-ctl backup-etc` | |
| 8 | Destino de la copia externa | Otro sistema, fuera del host de GitLab | |
| 9 | Destino de `gitlab-secrets.json` | Distinto del 8, con acceso restringido | |
| 10 | Frecuencia de la prueba de restauración | En un entorno aislado, nunca sobre la instancia en uso | |

## Preguntas de control

- ¿Cabe el espacio del punto 3 en el disco actual (Pista B, `df -h`)?
- ¿Quién recibe el aviso si el cron de backup falla?
- ¿Qué versión exacta de la imagen haría falta para restaurar el backup de hoy?
