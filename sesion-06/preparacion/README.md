# Sesión 6 · Preparación del formador

Repositorios de práctica `core` y `custom` con histórico simulado: commits migrados desde SVN (con `git-svn-id`) y commits posteriores hechos ya en Git. No contienen código ni datos reales.

| Fichero | Qué es |
|---|---|
| `core.bundle` | Histórico de `curso-b2/core` (6 commits, último `361ac41`) |
| `custom.bundle` | Histórico de `curso-b2/custom` (3 commits, último `ed07686`) |
| `generar-bundles.sh` | Script que generó los dos bundles. No hace falta ejecutarlo |

## Antes de clase

1. Grupo `curso-b2`, privado, con los alumnos como **Developer**.
2. Dos proyectos vacíos en `curso-b2`, sin README: `core` y `custom`.
3. Subir el histórico (usuario con permiso y token con `write_repository`):

```bash
GL=https://<vuestro-gitlab>
git clone https://github.com/joancifo/imagina-curso-gitlab-202612.git curso-material
git clone curso-material/sesion-06/preparacion/core.bundle core
git -C core push "$GL/curso-b2/core.git" main
git clone curso-material/sesion-06/preparacion/custom.bundle custom
git -C custom push "$GL/curso-b2/custom.git" main
```

4. En los dos proyectos, **Settings › Repository › Protected branches**: `main` con **Allowed to push and merge: Maintainers**.
5. En `core`, issue «Puntos de control de la Sesión 6» (será la `#1`).

## Corregir el test

```bash
git clone "$GL/curso-b2/core.git" correccion && cd correccion
for r in $(git branch -r | grep practica/); do echo "$r: $(git show $r:test/${r#origin/practica/}.txt 2>/dev/null)"; done
```

Soluciones: `1b 2a 3c 4a 5c 6a 7b 8c`.
