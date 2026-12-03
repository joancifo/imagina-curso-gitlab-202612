# Laboratorio Sesión 1: de SVN a dos repositorios Git con puente bidireccional

Curso: Control de Versiones con Git y GitLab Self-Managed. Formador: Joan Cifo.

**Duración: 30 minutos** (incluye el descanso). El laboratorio cabe en unos 20 minutos si se copian los comandos.

## Qué vas a hacer

Partes de un repositorio SVN monolítico (`producto`) con el producto estándar y las personalizaciones juntos:

```
svn://svn/producto
├── trunk/
│   ├── core/       -> producto estándar      -> repositorio Git "core"
│   └── custom/     -> personalizaciones      -> repositorio Git "custom"
├── branches/
└── tags/v1.0
```

1. Explorar el SVN de origen.
2. Construir el mapa de autores SVN -> Git.
3. Migrar `trunk/core` y `trunk/custom` a dos repositorios Git con `git svn`.
4. Validar la migración: commits, autores, contenido, credenciales en el histórico.
5. Publicar ambos repositorios en GitLab (simulado con repositorios bare en `/remoto`).
6. Hacer funcionar el puente en los dos sentidos: SVN -> Git y Git -> SVN.
7. Autocorregir con `verificar`.

Tu laboratorio es una copia aislada: nadie más ve tus cambios y puedes reiniciarlo cuando quieras.

## Paso 0. Arrancar y entrar (2 min)

Desde la carpeta `sesion-01` del repositorio, con tu alias (minúsculas, sin espacios):

```bash
./lab.sh arrancar ana
./lab.sh entrar ana
```

Terminas dentro de la estación, en `~/lab`, con el prompt `alumno@estacion:~/lab$`.

Si algo se rompe: sal con `exit` y ejecuta `./lab.sh reiniciar ana`.

## Paso 1. Explorar el SVN de origen (3 min)

```bash
svn ls svn://svn/producto
svn ls -R svn://svn/producto/trunk
svn log -q svn://svn/producto
svn propget svn:ignore -R svn://svn/producto/trunk/core
```

Fíjate en: quién ha hecho cada revisión, la revisión **sin autor**, la cuenta técnica `svc-puente` y las propiedades `svn:ignore`.

## Paso 2. Mapa de autores (3 min)

Generamos una línea `usuario_svn = Nombre <correo>` por cada autor:

```bash
svn log -q svn://svn/producto \
  | awk -F'|' '/^r/ {gsub(/^ +| +$/,"",$2); print $2" = "$2" <"$2"@empresa.local>"}' \
  | sort -u > authors.txt
cat authors.txt
```

La línea de `(no author)` genera un correo no válido. Corrígela:

```bash
sed -i 's/^(no author) = .*/(no author) = Proceso automatico <sistema@empresa.local>/' authors.txt
cat authors.txt
```

> Si falta un autor en este fichero, `git svn` se detiene con `Author: xxx not defined in authors.txt file`.

## Paso 3. Migrar Core y Custom (3 min)

```bash
git svn clone svn://svn/producto/trunk/core   core   --authors-file=$HOME/lab/authors.txt
git svn clone svn://svn/producto/trunk/custom custom --authors-file=$HOME/lab/authors.txt
```

Observa los mensajes `creating empty directory`: volverán a aparecer en la validación.

## Paso 4. Validar la migración (6 min)

**4.1 Mismo número de revisiones y commits**

```bash
svn log -q svn://svn/producto/trunk/core | grep -c '^r'
git -C core rev-list --count HEAD

svn log -q svn://svn/producto/trunk/custom | grep -c '^r'
git -C custom rev-list --count HEAD
```

**4.2 Autores bien mapeados**

```bash
git -C core log --format='%an <%ae>' | sort | uniq -c
git -C custom log --format='%an <%ae>' | sort | uniq -c
```

**4.3 Trazabilidad commit <-> revisión**

```bash
cd core
git log -1 --format=%B          # la línea git-svn-id enlaza con la revisión SVN
git svn find-rev r9             # de revisión SVN a commit Git
cd ..
```

**4.4 Contenido idéntico** (lo que recibirá quien clone desde GitLab)

```bash
mkdir -p /tmp/val/git-core
svn export -q svn://svn/producto/trunk/core /tmp/val/svn-core
git -C core archive HEAD | tar -x -C /tmp/val/git-core
diff -r /tmp/val/svn-core /tmp/val/git-core
```

**4.5 Credenciales en el histórico**

```bash
cd core
git log --oneline -G "pass = '"
git svn find-rev <hash>         # repite con cada hash que aparezca
cd ..
```

**4.6 Anota tus hallazgos** (sustituye los valores por los que hayas encontrado):

```bash
cat > hallazgos.txt <<'EOF'
REVISION_SECRETO=rX
DIRECTORIOS_VACIOS=dir1,dir2
EOF
```

`REVISION_SECRETO`: la revisión SVN que **introdujo** la credencial. `DIRECTORIOS_VACIOS`: los directorios que aparecen en el `diff` del punto 4.4.

## Paso 5. Publicar en GitLab simulado (2 min)

Los proyectos vacíos ya existen en `/remoto/producto/` (como si el administrador los hubiera creado en GitLab).

```bash
git -C core   remote add gitlab /remoto/producto/core.git
git -C custom remote add gitlab /remoto/producto/custom.git
git -C core   push gitlab HEAD:main
git -C custom push gitlab HEAD:main
```

## Paso 6. Puente bidireccional (5 min)

**6.1 SVN -> Git.** Otro desarrollador sigue trabajando en SVN:

```bash
cd ~/lab/core
simular-commit-svn
git svn fetch                    # descarga la revisión nueva
git log --oneline -1 git-svn     # está en remotes/git-svn, aún no en main
git svn rebase                   # la incorpora a main con histórico lineal
git log --oneline -3
```

**6.2 Git -> SVN.** Traducimos `svn:ignore` a `.gitignore` y lo enviamos a SVN:

```bash
git config svn.addAuthorFrom true    # añade "From: <autor Git>" al mensaje en SVN
git config svn.useLogAuthor true     # al volver a Git, usa ese From: como autor
git svn show-ignore > .gitignore
cat .gitignore
git add .gitignore
git commit -m "Añadir .gitignore traducido desde svn:ignore"
git svn dcommit --username svc-puente
```

Comprueba el resultado en los dos lados y publica en GitLab:

```bash
svn log -l 2 -v svn://svn/producto/trunk/core
git log -3 --format='%h %an | %s'
git push gitlab HEAD:main
```

> La contraseña de `svc-puente` la entrega un helper de laboratorio (`GIT_ASKPASS`). En un entorno real vive en un gestor de secretos.

## Paso 7. Autocorrección (1 min)

```bash
verificar
```

Objetivo: `Resultado: 15/15`. Cada `[FALTA]` indica qué paso revisar.

## Si te sobra tiempo

- Repite el paso 6 en `custom` (con un cambio propio en `cliente-a`).
- Clona `custom` sin `--authors-file` en `/tmp/sin-mapa` y mira qué correos genera `git svn`.
- Busca la etiqueta `v1.0`: ¿por qué no aparece en tus repositorios Git?

## Comandos de gestión

| Comando | Para qué |
|---|---|
| `./lab.sh arrancar <alias>` | Levanta tu laboratorio |
| `./lab.sh entrar <alias>` | Terminal en tu estación |
| `./lab.sh verificar <alias>` | Autocorrección desde fuera de la estación |
| `./lab.sh reiniciar <alias>` | Vuelve a empezar desde cero |
| `./lab.sh parar <alias>` | Elimina tu laboratorio al terminar |
