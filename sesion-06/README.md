# Sesión 6 · Git en vuestro puesto: del primer commit a GitLab

Curso *Control de Versiones con Git y GitLab Self-Managed* · Bloque 2 · Joan Cifo · Lunes 25 de enero de 2027, 15:00 a 18:00

**Dejad esta página abierta en una pestaña toda la tarde.** Los laboratorios se hacen en directo, todos a la vez. Aquí está cada comando, por si os perdéis uno.

## Qué necesitáis

- Git for Windows con las opciones por defecto (incluye Git Bash y Git Credential Manager).
- VS Code, con el comando `code` disponible en la terminal.
- Vuestro GitLab abierto en el navegador, con la sesión iniciada.
- Todos los comandos se escriben en **Git Bash**, dentro de la terminal de VS Code (`Ctrl + ñ`).

## Proyectos de la sesión

| Proyecto en GitLab | Carpeta en vuestro equipo | Qué es |
|---|---|---|
| `curso-b2/core` | `~/curso-b2/core` | Producto estándar de práctica |
| `curso-b2/custom` | `~/curso-b2/core/custom` | Personalizaciones de práctica, dentro de core |

`main` está protegida. Cada uno trabaja en su rama `practica/<usuario>`, con vuestro usuario de GitLab.

| Hora | Laboratorio |
|---|---|
| 15:07 | [0 · Vuestro puesto, listo](#laboratorio-0--vuestro-puesto-listo) |
| 15:31 | [1 · Las tres zonas y el interior de .git](#laboratorio-1--las-tres-zonas-y-el-interior-de-git) |
| 16:07 | [2 · Identidad y editor](#laboratorio-2--identidad-y-editor) |
| 16:17 | [3 · Token y primera conexión](#laboratorio-3--token-y-primera-conexión) |
| 16:24 | [4 · Finales de línea](#laboratorio-4--finales-de-línea) |
| 16:30 | Descanso hasta las 16:45 |
| 16:54 | [5 · Clonar Core y Custom](#laboratorio-5--clonar-core-y-custom) |
| 17:24 | [6 · El ciclo completo](#laboratorio-6--el-ciclo-completo) |
| 17:45 | [Test de conceptos en un commit](#test-de-conceptos-en-un-commit) |

Cada laboratorio tiene niveles. **Con el nivel 1 se sigue toda la sesión.**

## Glosario

| Palabra | Qué es |
|---|---|
| Directorio de trabajo | Los ficheros que veis y editáis |
| Staging area | Lo que entrará en el próximo commit (`git add`) |
| Commit | Foto del proyecto con autor, fecha, mensaje y commit anterior (parent) |
| Hash | Nombre de un commit: 40 caracteres, normalmente se usan 7 |
| Rama | Un puntero a un commit. Un fichero de 41 bytes |
| HEAD | Indica en qué rama estáis |
| origin | Nombre del repositorio remoto, vuestro GitLab |
| Push | Publicar vuestros commits en GitLab |
| Fetch | Descargar lo nuevo de GitLab sin tocar vuestros ficheros |
| Pull | Fetch y además integrar en vuestra rama |

## De SVN a Git

| Con SVN | Con Git | Diferencia que importa |
|---|---|---|
| `svn checkout URL` | `git clone URL` | Os traéis todo el histórico |
| `svn update` | `git fetch` / `git pull` | fetch solo descarga; pull descarga e integra |
| `svn add` | `git add` | También prepara ficheros modificados |
| `svn commit` | `git add` + `git commit` + `git push` | Preparar, guardar en local, publicar |
| `svn status` / `diff` / `log` | `git status` / `diff` / `log` | log funciona sin red |
| `svn blame` | `git blame` | Con hash en lugar de revisión |
| `svn revert fichero` | `git restore fichero` | Descarta el cambio. No hay papelera |
| `svn switch URL` | `git switch rama` | Sin descargar nada |
| trunk / branches / tags | main / ramas / etiquetas | Son referencias, no carpetas |
| Revisión r1874 | `git log --grep="@1874 "` | Solo en commits migrados con git svn |

## Laboratorio 0 · Vuestro puesto, listo

1. Abrid VS Code y la terminal con `Ctrl + ñ`. Si no es Git Bash: `Ctrl + Shift + P` › **Terminal: Select Default Profile** › **Git Bash**, y abrid una terminal nueva.
2. Comprobad las herramientas:

```bash
git --version
code --version
git credential-manager --version
git config --show-origin --get-all credential.helper
git config user.name
git config user.email
```

3. Si `user.name` o `user.email` no devuelven nada, configuradlos ya (el correo, el de vuestro GitLab):

```bash
git config --global user.name "Nombre Apellido"
git config --global user.email "correo@de.vuestro.gitlab"
```

4. En GitLab: **curso-b2/core** › **Plan** › **Work items** › `#1`. Reaccionad con el pulgar arriba.

| Si no sale | Qué hacer |
|---|---|
| `code: command not found` | `Ctrl + Shift + P` › **Shell Command: Install 'code' command in PATH**, o reinstalar VS Code marcando «Add to PATH». Terminal nueva |
| `'credential-manager' is not a git command` | Actualizar Git for Windows con las opciones por defecto |
| No veis `curso-b2` | Mensaje privado a Joan Cifo con vuestro usuario de GitLab |

## Laboratorio 1 · Las tres zonas y el interior de .git

### Parte 1

```bash
cd ~ && mkdir -p curso-b2 && cd curso-b2
git init -b main laboratorio
cd laboratorio
git status

echo "<?php echo 'hola';" > index.php
git status --short          # ?? index.php
git add index.php
git status --short          # A  index.php

echo "// segunda línea" >> index.php
git status --short          # AM index.php
git diff                    # solo la segunda línea: disco contra staging
git diff --staged           # solo la primera: staging contra último commit
```

El aviso `LF will be replaced by CRLF` es normal en Windows. Se explica en el Laboratorio 4.

### Parte 2

```bash
git commit -m "Primera versión"
git status --short          #  M index.php: el commit se llevó solo lo preparado

cat .git/HEAD               # ref: refs/heads/main
cat .git/refs/heads/main    # el hash de vuestro commit
git cat-file -p HEAD        # tree, author, committer y mensaje
git cat-file -p 'HEAD^{tree}'

git branch prueba
cat .git/refs/heads/prueba  # el mismo hash que main
git log --oneline --decorate
```

- **Nivel 2:** `git commit -am "Segunda línea"` y `git cat-file -p HEAD`: ahora tiene `parent`.
- **Nivel 3:** `git cat-file -p <hash del blob>` con el hash que aparece en el tree.

Debéis ver: `main` y `prueba` con el mismo hash, y `git log` con `(HEAD -> main, prueba)`.

En VS Code: `code .` y `Ctrl + Shift + G`. **Changes** es la segunda columna de `git status --short`; **Staged Changes**, la primera.

## Laboratorio 2 · Identidad y editor

```bash
git config --global user.name "Nombre Apellido"
git config --global user.email "correo@de.vuestro.gitlab"
git config --global init.defaultBranch main
git config --global core.editor "code --wait"
git config --global diff.tool vscode
git config --global difftool.vscode.cmd 'code --wait --diff "$LOCAL" "$REMOTE"'
```

Local gana a global:

```bash
cd ~/curso-b2/laboratorio
git config user.email prueba@local.invalid
git config --show-scope --show-origin --get-all user.email
git var GIT_AUTHOR_IDENT
git config --unset user.email
```

Debéis ver: dos líneas de `user.email` (global y local) y `git var` firmando con el correo local. Al final, `--unset`.

El correo de GitLab está en: avatar › **Edit profile** › **Commit email**.

## Laboratorio 3 · Token y primera conexión

En GitLab: avatar › **Edit profile** › **Access** › **Personal access tokens** › **Generate token** (si sale un desplegable: **Legacy token**).

| Campo | Valor |
|---|---|
| Nombre | `curso-sesion-06` |
| Caducidad | 31 de enero de 2027 |
| Scopes | `read_repository` y `write_repository`, ninguno más |

```bash
GL=https://<vuestro-gitlab>      # la dirección que os da Joan Cifo, sin barra final
git ls-remote "$GL/curso-b2/core.git"
# Git Credential Manager pregunta: opción token, y lo pegáis
git ls-remote "$GL/curso-b2/core.git"
# la segunda vez ya no pregunta
```

Debéis ver dos líneas que empiezan por `361ac41`: `HEAD` y `refs/heads/main`.

| Si no sale | Qué hacer |
|---|---|
| Ventana de usuario y contraseña | Usuario de GitLab, y el token como contraseña |
| Ofrece entrar con el navegador | No funciona sin aplicación OAuth en vuestro GitLab: elegid token |
| HTTP 401 | Token mal copiado o sin los scopes |
| HTTP 403 | Vuestro usuario no está en `curso-b2` |

El token queda en **Administrador de credenciales de Windows** › **Credenciales de Windows** › `git:https://<vuestro-gitlab>`. Nunca lo pongáis en la URL ni en el chat.

## Laboratorio 4 · Finales de línea

```bash
cd ~/curso-b2 && git init -b main finales && cd finales
git config core.autocrlf false        # solo en este repositorio
printf 'linea 1\r\nlinea 2\r\n' > windows.txt
printf 'linea 1\nlinea 2\n' > linux.txt
git add . && git commit -m "Dos finales de línea"
git ls-files --eol

printf '* text=auto\n' > .gitattributes
git add --renormalize .
git status --short
git diff --staged --stat
git ls-files --eol
```

Debéis ver: `windows.txt` pasa de `i/crlf` a `i/lf` y sale modificado (`2 insertions(+), 2 deletions(-)`) sin haber tocado su texto.

`i/` es lo que hay en el repositorio y `w/`, lo que hay en el disco. Con el puente SVN activo, renormalizar un repositorio real es una decisión planificada con quien administra el puente.

## Laboratorio 5 · Clonar Core y Custom

```bash
cd ~/curso-b2
GL=https://<vuestro-gitlab>
git clone "$GL/curso-b2/core.git"
cd core
git clone "$GL/curso-b2/custom.git" custom
git status --short                 # ?? custom/

git add custom                     # el error, a propósito: "adding embedded git repository"
git status --short                 # A  custom
git restore --staged custom        # deshecho

echo "custom/" >> .git/info/exclude
git status --short                 # vacío
git check-ignore -v custom         # .git/info/exclude:7:custom/  custom
git remote -v
git -C custom remote -v
```

- **Nivel 2:** `git -C custom log --oneline`
- **Nivel 3:** si tenéis PHP, `php tests/factura_test.php`: una prueba falla (`Tres unidades`).

`git rm --cached custom` da error en este caso: usad `git restore --staged custom`.

### En VS Code

1. Desde `core`: `code .`
2. `Ctrl + Shift + P` › **Source Control: Focus on Repositories View**: aparecen `core` y `custom`.
3. Añadid una línea a `custom/README.md` y guardad. El cambio aparece bajo `custom`.
4. Comprobadlo: `git status --short` (nada) y `git -C custom status --short` (` M README.md`).
5. Deshacedlo: `git -C custom restore README.md`

### De la revisión SVN al commit

```bash
git log --format='%h %an %ad %s' --date=short
git log --grep="@1874 " --oneline           # 99edf74 Factura admite varias líneas
git show -s --format=%B 99edf74             # al final, la línea git-svn-id
```

### Lo que no se versiona

```bash
cp config/config.ejemplo.php config/config.php
git status --short                          # vacío
git check-ignore -v config/config.php       # .gitignore:2:/config/config.php
```

`composer.json` y `composer.lock` se versionan; `vendor/` no. Tras clonar, y tras cada pull que cambie `composer.lock`: `composer install`.

## Laboratorio 6 · El ciclo completo

### Parte 1: dos cambios, dos commits

```bash
cd ~/curso-b2/core
git switch -c practica/<usuario>
code src/Factura.php
```

Dos cambios en `src/Factura.php`:

```php
// Línea 24 · el arreglo
            $base += $linea['importe'] * $linea['unidades'];
// Línea 37 · el formato
        return sprintf('Factura de %s: %d líneas', $this->cliente, count($this->lineas));
```

```bash
git status -sb && git diff
git add -p src/Factura.php     # y al primer bloque, n al segundo
git status --short             # MM src/Factura.php
git diff --staged
git commit -m "Factura: la base multiplica por unidades"

git add src/Factura.php
git commit                     # se abre VS Code: mensaje, guardar y cerrar la pestaña
```

| Tecla de `git add -p` | Qué hace |
|---|---|
| `y` | Prepara el bloque |
| `n` | Lo deja sin preparar |
| `s` | Lo divide en bloques más pequeños |
| `q` | Sale. Lo preparado se queda |

### Parte 2: revisar y publicar

```bash
git log --oneline --graph --decorate -4
git show --stat HEAD~1
git blame -L 21,26 src/Factura.php
git push -u origin practica/<usuario>
git status -sb
```

GitLab responde con un enlace para crear una Merge Request. **No la creéis hoy**: es el martes.

| Si no sale | Qué hacer |
|---|---|
| `You are not allowed to push code to protected branches` | Estáis en `main`. `git switch -c practica/<usuario>` y push de esa rama |
| `git commit` no abre VS Code | Falta `core.editor` (Laboratorio 2). Usad `git commit -m "..."` |
| El editor se queda esperando | Cerrad la pestaña `COMMIT_EDITMSG`, no basta con guardar |

### En VS Code

- **Source Control › Graph**: vuestros commits y `origin/main`.
- `Ctrl + Shift + P` › **Git: Toggle Git Blame Editor Decoration**: quién cambió cada línea.
- **Explorer › Timeline**: los commits que tocaron el fichero.
- En la comparación de un fichero: seleccionad líneas › clic derecho › **Stage Selected Ranges**.

### Las ramas de todos

```bash
git fetch
git branch -r
```

## Test de conceptos en un commit

1. Hacéis commit y no hacéis push. ¿Dónde está el commit? a) En GitLab b) Solo en vuestro .git c) En SVN, por el puente
2. `git status --short` muestra `AM index.php`. Significa: a) Preparado y modificado después b) Dos ficheros c) Conflicto
3. ¿Qué compara `git diff` sin opciones? a) Disco y último commit b) Staging y GitLab c) Disco y staging
4. ¿Qué contiene `.git/refs/heads/main`? a) El hash de un commit b) Copia de los ficheros c) La lista de commits
5. `user.email` distinto en global y en local. ¿Cuál firma? a) El global b) Da error c) El local
6. ¿Dónde guarda GCM el token en Windows? a) Administrador de credenciales b) `.git/config` c) `.gitconfig`
7. Que core no vea `custom/` sin cambiar nada compartido: a) `.gitignore` b) `.git/info/exclude` c) Un submódulo
8. Renormalizar finales de línea en crmv3 con el puente activo: a) Lo hace cada uno b) No afecta a SVN c) Se planifica con el responsable del puente

Se entrega con un commit, en `core`, en vuestra rama:

```bash
mkdir -p test && echo "1? 2? 3? 4? 5? 6? 7? 8?" > test/<usuario>.txt
git add test/<usuario>.txt && git commit -m "Test de la Sesión 6" && git push
```

## Ampliación A · fetch y pull

Joan Cifo publica un commit en `main`. Vosotros:

```bash
git fetch
git log --oneline main..origin/main
git switch main                  # "Your branch is behind 'origin/main' by 1 commit"
git pull --ff-only
git log --oneline -2
git switch practica/<usuario>
```

## Ampliación B · ¿Por qué se ignora?

```bash
git status --short --ignored
git check-ignore -v custom config/config.php
touch error.log && git check-ignore -v error.log && rm error.log
```

## Ampliación C · Buscar en el histórico

| Pregunta | Comando |
|---|---|
| ¿Qué commits tocaron este fichero? | `git log --oneline -- src/Factura.php` |
| ¿Quién añadió o quitó «unidades»? | `git log -S unidades --oneline` |
| ¿Qué hizo Luis Romero? | `git log --author="Luis" --oneline` |
| ¿Qué cambió en Factura entre dos commits? | `git diff 2aa9ff0 99edf74 -- src/Factura.php` |
| ¿Cómo era el fichero en 2023? | `git show 2aa9ff0:src/Factura.php` |
| ¿Qué hay en mi rama que no está en main? | `git log --oneline main..HEAD` |

## Configuración recomendada en un bloque

```bash
git config --global user.name "Nombre Apellido"
git config --global user.email "correo@empresa"
git config --global init.defaultBranch main
git config --global core.editor "code --wait"
git config --global diff.tool vscode
git config --global difftool.vscode.cmd 'code --wait --diff "$LOCAL" "$REMOTE"'
git config --global merge.tool vscode
git config --global mergetool.vscode.cmd 'code --wait --merge "$REMOTE" "$LOCAL" "$BASE" "$MERGED"'
git config --list --show-scope --show-origin
```

`credential.helper=manager` y `core.autocrlf=true` ya los deja el instalador de Git for Windows.

## Para el martes

- No borréis `~/curso-b2/core` ni vuestra rama `practica/<usuario>`.
- El token caduca el 31 de enero: sirve hasta el final del curso.
