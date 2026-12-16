# Sesión 5 · Pipelines por dentro, Work Items, Merge Requests y avisos

Curso *Control de Versiones con Git y GitLab Self-Managed* · Joan Cifo · Jueves 17 de diciembre de 2026

**Dejad esta página abierta en una pestaña toda la tarde.** Los ejercicios se hacen en directo, todos a la vez. Aquí está cada paso escrito, por si os perdéis uno.

**No hay que instalar nada.** Solo hace falta el navegador, con vuestra sesión de GitLab iniciada.

## Dos proyectos

| Proyecto | Para qué | Cuándo |
|---|---|---|
| `s3-<usuario>` | El vuestro, con el pipeline de ayer | Solo en el Ejercicio 2 |
| `curso-s5/taller` | Compartido por todo el grupo, sin pipeline | El resto de la tarde |

En `wolfcrm` no se toca nada.

| Hora | Ejercicio |
|---|---|
| 15:04 | [1 · Vuestro primer aviso](#ejercicio-1--vuestro-primer-aviso) |
| 15:18 | [2 · Importar un fragmento](#ejercicio-2--importar-un-fragmento) |
| 15:59 | [3 · Vuestra primera issue](#ejercicio-3--vuestra-primera-issue) |
| 16:14 | [4 · Tareas y tablero](#ejercicio-4--tareas-y-tablero) |
| 16:25 | Descanso hasta las 16:45 |
| 16:56 | [5 · De la issue a main](#ejercicio-5--de-la-issue-a-main) |
| 17:22 | [6 · Revisamos juntos](#ejercicio-6--revisamos-juntos) |
| 17:30 | [7 · Vuestro nivel de correo](#ejercicio-7--vuestro-nivel-de-correo) |
| 17:42 | [8 · Vuestro plan](#ejercicio-8--vuestro-plan) |

**¿Una duda de cualquiera de las cinco sesiones?** Escribidla como comentario en la issue `#1` del taller. Se contestan a las 17:48.

Cada ejercicio tiene niveles. **Con el nivel 1 se sigue toda la sesión.**

## Glosario

| Palabra | Qué es |
|---|---|
| Work Item | Nombre común de las unidades de trabajo de GitLab |
| Issue | El Work Item habitual: un error, una mejora o una petición |
| Task | Un paso pequeño dentro de una issue |
| Label | Etiqueta. En el tablero, cada columna es una |
| Milestone | Una entrega, con fecha |
| Assignee | La persona que lleva el trabajo hasta el final |
| Reviewer | La persona que revisa la Merge Request |
| To-do items | Vuestra lista de pendientes en GitLab |
| Draft | Merge Request en preparación. No se puede integrar |

## Ejercicio 1 · Vuestro primer aviso

1. Abrid vuestro GitLab, con la sesión iniciada.
2. Arriba a la derecha, **To-do items**. Si no veis ningún número, recargad la página.
3. Abrid el aviso. Os lleva a la issue «Bienvenida al taller».
4. Debajo de la descripción, añadid una reacción.

Debéis ver: al abrir otra vez **To-do items**, el aviso está en la pestaña **Done**.

| Si no sale | Qué hacer |
|---|---|
| No hay aviso | **Search or go to** › `taller` › **Plan** › **Work items** › `#1` |
| No encontráis el proyecto | Mensaje privado a Joan Cifo |

## Ejercicio 2 · Importar un fragmento

En `s3-<usuario>`. **No se guarda nada**: todo ocurre en el editor y no se gasta ningún pipeline.

1. **Build** › **Pipeline editor**. Da igual la rama.
2. Sustituid todo por este texto. No pulséis **Commit changes**.

```yaml
include:
  - project: curso-s5/taller
    ref: main
    file: /ci/calidad.yml

stages: [comprobar, probar]

sintaxis:
  extends: .php-sintaxis
```

3. Pestaña **Full configuration**: es el fichero completo, ya mezclado.
4. Buscad el job `sintaxis`.
5. Salid del editor sin guardar. Vuestro pipeline de ayer queda igual.

Debéis ver: `sintaxis` tiene `image`, `tags`, `variables` y `script`, y no los habéis escrito vosotros.

| Nivel | Qué hacer |
|---|---|
| 1 | Encontrad el `script` de `sintaxis` en **Full configuration** |
| 2 | Debajo de `extends`, añadid `  variables: { CARPETA: app }`. ¿Qué cambia y qué se conserva? |
| 3 | Añadid también `  script: ["echo hola"]`. ¿Qué ha pasado con el script original? |

| Si no sale | Qué hacer |
|---|---|
| `not found or access denied` | Revisad la ruta del proyecto y del fichero. Si está bien, falta permiso en `curso-s5`: mensaje privado a Joan Cifo |
| No hay pestañas | Pulsad antes el botón central para crear el pipeline |
| Habéis guardado sin querer | **Code** › **Commits** › ese commit › **Options** › **Revert** |

<details>
<summary>Solución</summary>

- Nivel 2: `CARPETA` pasa a valer `app`. Se conservan `image`, `tags`, `stage` y `script`.
- Nivel 3: el script original desaparece entero. Los grupos de claves, como `variables`, se combinan. Las listas, como `script`, `rules` o `needs`, se sustituyen.

</details>

### Chuleta de fragmentos

| `include` | De dónde viene |
|---|---|
| `local` | Otro fichero del mismo repositorio y la misma rama |
| `project` | Otro proyecto de vuestro GitLab. Hace falta Reporter en él |
| `template` | Las plantillas que trae GitLab |
| `remote` | Una dirección pública de Internet |
| `component` | Una pieza versionada y con parámetros |

- Orden de mezcla: los `include`, en el orden en que están escritos, y al final vuestro fichero. El último gana.
- `extends` hereda un job entero. `!reference [.job, script]` coge solo una parte.
- Las anclas de YAML, `&` y `*`, no funcionan entre ficheros distintos.
- Para añadir comandos a un script importado sin perderlo:

```yaml
pruebas:
  script:
    - !reference [.preparar, script]
    - php tests/factura_test.php
```

## Ejercicio 3 · Vuestra primera issue

En `curso-s5/taller`.

1. **Plan** › **Work items** › **New item**. En **Type**, **Issue**.
2. **Title**: `Ficha de <usuario>`.
3. La descripción ya viene rellena. Completad las tres líneas y no borréis la última, `/label ~pendiente`.
4. A la derecha: **Assignee** › **assign yourself**. **Milestone** › `Sesión 5`.
5. **Create issue**. Apuntad el número.

Debéis ver: vuestra issue en la lista, con vuestro nombre y la etiqueta `pendiente`.

| Nivel | Qué hacer |
|---|---|
| 1 | Issue creada y asignada |
| 2 | Escribid un comentario que solo diga `/due in 2 days`. ¿Qué ha cambiado? |
| 3 | Filtrad la lista para ver solo las vuestras |

| Si no sale | Qué hacer |
|---|---|
| La descripción está vacía | **Choose a template** › **Default** |
| Falta la etiqueta | **Labels** › **Edit** › `pendiente` |

## Ejercicio 4 · Tareas y tablero

1. Abrid vuestra issue, `Ficha de <usuario>`.
2. **Child items** › **Add** › **New task**. Título: `Crear el fichero`. Repetid con `Abrir la Merge Request`.
3. **Plan** › **Issue boards**. Buscad vuestra tarjeta en `pendiente`.
4. Arrastradla a `en curso`.
5. Abrid la tarjeta y mirad **Labels**.

Debéis ver: la etiqueta `pendiente` ha desaparecido y está `en curso`.

| Nivel | Qué hacer |
|---|---|
| 1 | Tarjeta en la columna `en curso` |
| 2 | Asignaos las dos tareas |
| 3 | **Linked items** › **Add** › **relates to** › `#1` |

Si la tarjeta no se deja arrastrar, cambiad la etiqueta desde la issue: es lo mismo.

## Ejercicio 5 · De la issue a main

1. En vuestra issue, **Create merge request**. Dejad el nombre de rama que propone y pulsad **Create merge request**.
2. Se abre el formulario. Comprobad que la descripción lleva `Closes` y vuestro número. **Assignee**: vosotros. **Reviewer**: Joan Cifo. **Create merge request**.
3. **Code** › **Repository**. En el selector de ramas, elegid la vuestra, la que empieza por vuestro número. Entrad en `equipo` › **+** › **New file**. Nombre: `<usuario>.md`. Contenido: una línea con vuestro nombre. **Commit changes**.
4. **Code** › **Merge requests** › la vuestra › pestaña **Changes**. Ahí está vuestro fichero.
5. **Mark as ready** › **Merge**.
6. Abrid vuestra issue.

Debéis ver: la Merge Request en **Merged** y la issue en **Closed**, sin haberla cerrado vosotros.

| Nivel | Qué hacer |
|---|---|
| 1 | La issue se ha cerrado sola |
| 2 | En la Merge Request, columna derecha, **Work items** › **+** › **Relates to** › `#1`. ¿Se ha cerrado la `#1`? |
| 3 | Las tareas siguen abiertas. Cerradlas con un comentario: `/close` |

| Si no sale | Qué hacer |
|---|---|
| **Merge** en gris | La Merge Request sigue en Draft, o la rama no tiene cambios |
| No deja guardar el fichero | Estáis en `main`. Cambiad a vuestra rama |
| La issue no se cierra | Falta `Closes #N` en la descripción |

## Ejercicio 6 · Revisamos juntos

1. **To-do items**: abrid el aviso de la Merge Request «Normas del equipo».
2. Pestaña **Changes**. Son siete normas y tres están mal.
3. Pasad el ratón por el número de línea de una incorrecta, pulsad el icono de comentario, escribid qué cambiaríais y **Add comment now**.
4. Leed los hilos de los demás y reaccionad al que os parezca más claro.

| Nivel | Qué hacer |
|---|---|
| 1 | Un comentario en una norma incorrecta |
| 2 | Con **Insert suggestion**, escribid la norma corregida |

## Ejercicio 7 · Vuestro nivel de correo

1. Abrid la página principal de `taller`.
2. Junto al icono de la campana, abrid el desplegable y elegid **On mention**.

Desde ahora, de ese proyecto solo os llega correo si os mencionan. La lista **To-do items** sigue igual.

El nivel general está en vuestro avatar › **Preferences** › **Notifications**.

## Ejercicio 8 · Vuestro plan

Lo que queda por hacer para pasar a GitLab, en diez issues.

1. `taller` › **Plan** › **Work items**. Filtro: **Label** › **is** › `plan`.
2. Abrid las dos que haríais primero.
3. Añadid una reacción en cada una.

Debéis ver: las más votadas, en la pantalla de Joan Cifo.

**Para llevarlo a vuestro proyecto:**

1. Descargad [`plan-implantacion.csv`](para-crmv3/plan-implantacion.csv), con el botón de descarga de esa página.
2. En vuestro proyecto, **Manage** › **Labels** › **New label**: `plan`. Tiene que existir antes de importar.
3. **Plan** › **Work items** › **Actions**, los tres puntos junto a **Bulk edit** › **Import CSV** › elegid el fichero › **Import issues**. Si el proyecto no tiene ninguna issue, **Import CSV** aparece en el centro de la página.
4. Poned un responsable a cada una.

Importadlo una sola vez: si se repite, se duplican las issues.

## Ampliación · Un fallo que avisa

Opcional, solo si Joan Cifo lo propone. Necesita que el runner del curso esté encendido.

En `s3-<usuario>`.

1. **Code** › **Repository**. Si ayer no integrasteis, elegid la rama `practica`. Si integrasteis, quedaos en `main`. Abrid `src/Factura.php`.
2. **Edit** › **Edit single file**. Cambiad `return` por `retrun`. **Commit changes**. Desde `main`: **Commit to a new branch**, nombre `fallo-aviso`, con la creación de la Merge Request marcada.
3. Solo si habéis creado la rama: **Create merge request**.
4. Esperad a que el pipeline quede en rojo y mirad **To-do items**.
5. En la misma rama, volved a poner `return`. **Commit changes**.

Debéis ver: un aviso del pipeline fallido, que pasa a **Done** al subir la corrección.

Al terminar, cerrad la Merge Request de `fallo-aviso` sin integrarla: **Merge request actions** › **Close merge request**.

| Nivel | Qué hacer |
|---|---|
| 1 | Veis el aviso del fallo |
| 2 | Cambiad `/ 100` por `/ 10`. ¿Qué job falla ahora? Volved a dejarlo en `/ 100` |
| 3 | ¿Os ha llegado también un correo? |

Si no hay pipeline, en vuestro `main` falta `.gitlab-ci.yml`. Seguidlo en la pantalla: el resto de la tarde no depende de este ejercicio.

<details>
<summary>Solución</summary>

- Nivel 2: falla `pruebas`, si tenéis ese job del [punto de control 5 de ayer](../sesion-04/README.md#punto-de-control-5). El fichero es PHP válido, así que `sintaxis` pasa.
- Nivel 3: con el nivel Participate, GitLab envía también un correo a quien lanzó el pipeline, si la instancia tiene el correo configurado.

</details>

## Acciones rápidas

Se escriben en un comentario, cada una sola en su línea.

```text
/assign me
/label ~"en curso"
/milestone %"Sesión 5"
/due in 2 days
/estimate 2h
/spend 30m
/relate #1
/close
```

En una Merge Request, además: `/request_review @usuario`, `/draft`, `/ready` y `/merge`.

## Para llevar a vuestro proyecto

En la carpeta [`para-crmv3/`](para-crmv3) hay cuatro ficheros. El CSV se importa, como se explica en el Ejercicio 8. Los otros tres se suben con una Merge Request, como cualquier cambio.

| Fichero | Para qué |
|---|---|
| [`plan-implantacion.csv`](para-crmv3/plan-implantacion.csv) | Las diez issues del plan de implantación |
| [`CONTRIBUTING.md`](para-crmv3/CONTRIBUTING.md) | El acuerdo de equipo |
| [`.gitlab/issue_templates/Error.md`](para-crmv3/.gitlab/issue_templates/Error.md) | Plantilla para errores. Necesita la etiqueta `pendiente` |
| [`.gitlab/merge_request_templates/Default.md`](para-crmv3/.gitlab/merge_request_templates/Default.md) | Plantilla de Merge Request. La última línea pone el `Closes` si la rama empieza por el número de la issue |

### Mientras siga activo el puente con SVN

**Precisión sobre la Sesión 3.** `main` con **Allowed to push and merge** en **No one** es la configuración final. El puente publica con `git push` a `main`, así que con **No one** GitLab lo rechaza. Mientras exista el puente, poned **Maintainers** y dad ese rol a la cuenta del puente. Al retirarlo, cambiadlo a **No one**.

**Cierre automático.** Un mensaje de commit como `fix #20` cierra la issue 20 de GitLab al llegar a `main`. Se desactiva en **Settings** › **Repository** › **Branch defaults** › **Auto-close referenced issues on default branch**.

## Documentación oficial

- [Importar fragmentos con `include`](https://docs.gitlab.com/ci/yaml/includes/)
- [`extends`, anclas y `!reference`](https://docs.gitlab.com/ci/yaml/yaml_optimization/)
- [Work items](https://docs.gitlab.com/user/work_items/)
- [Tableros](https://docs.gitlab.com/user/project/issue_board/)
- [Cierre automático de issues](https://docs.gitlab.com/user/project/issues/managing_issues/)
- [Plantillas de descripción](https://docs.gitlab.com/user/project/description_templates/)
- [Revisiones de Merge Requests](https://docs.gitlab.com/user/project/merge_requests/reviews/)
- [To-Do List](https://docs.gitlab.com/user/todos/)
- [Notificaciones por correo](https://docs.gitlab.com/user/profile/notifications/)
- [Importar issues desde CSV](https://docs.gitlab.com/user/project/issues/csv_import/)
- [Despliegues y vuelta atrás](https://docs.gitlab.com/ci/environments/deployments/)
- [Acciones rápidas](https://docs.gitlab.com/user/project/quick_actions/)
