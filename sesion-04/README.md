# Sesión 4 · Runners y pipelines de calidad

Curso *Control de Versiones con Git y GitLab Self-Managed* · Joan Cifo · Miércoles 16 de diciembre de 2026

**Dejad esta página abierta en una pestaña toda la tarde.** Aquí están todos los textos para copiar.

Hoy se trabaja solo en el navegador. No hace falta Visual Studio Code, terminal, token, Docker ni PHP.

## Cómo se usa

- Todo se hace en vuestro proyecto `s3-<usuario>`, en la rama `practica`. Sobre `wolfcrm` no se toca nada.
- Cada **punto de control** es el fichero `.gitlab-ci.yml` completo en ese momento. Si os habéis perdido algo, pegad el último punto de control y seguid con el grupo.
- Cada ejercicio tiene tres niveles. **El nivel 1 es suficiente para seguir la sesión.**

| Ejercicio | Punto de control |
|---|---|
| 1 · Vuestro proyecto y el runner | |
| 2 · Vuestro primer job | [2](#punto-de-control-2) |
| 3 · Dos fases y un fallo a propósito | [3](#punto-de-control-3) |
| 4 · El pipeline en la Merge Request | [4](#punto-de-control-4) |
| Laboratorio, nivel 1 · Sintaxis y bloqueo | [5](#punto-de-control-5) |
| Laboratorio, nivel 2 · Una prueba del cálculo | [6](#punto-de-control-6) |
| Laboratorio, nivel 3 · El paquete | [7](#punto-de-control-7) |
| Opcional, adelanto de la Sesión 5 · El botón de desplegar | [8](#punto-de-control-8) |

## Git mínimo para hoy

Vais a hacer commits desde la web. No hace falta instalar Git ni escribir comandos: eso se ve en el Bloque 2.

| Palabra | Qué es | En SVN |
|---|---|---|
| `main` | La rama con el código bueno. No la tocáis directamente | `trunk` |
| Rama `practica` | Una copia de trabajo aparte, en GitLab | Una rama de `branches/` |
| Commit | Un cambio guardado, con autor y mensaje | `svn commit` |
| Merge Request | La petición de llevar `practica` a `main` | No existe |
| Merge | Aceptar esa petición | `svn merge` y commit |

| Para | Pasos |
|---|---|
| Cambiar de rama | **Code** › **Repository** › selector de rama, arriba a la izquierda › `practica` |
| Crear un fichero | En la rama `practica`: **+** › **New file** › nombre y contenido › **Commit changes** |
| Cambiar un fichero | Abridlo en la rama `practica` › **Edit** › **Edit single file** › **Commit changes** |
| Cambiar `.gitlab-ci.yml` | **Build** › **Pipeline editor** › rama `practica` › **Commit changes**, abajo |
| Ver vuestros commits | **Code** › **Commits** › rama `practica` |

**Antes de guardar, comprobad siempre que la rama es `practica`.** Si un cambio sale mal, se corrige con otro commit: no se pierde nada.

## Ejercicio 1 · Vuestro proyecto y el runner

1. Abrid `s3-<usuario>`. Si no lo tenéis: **New project** › **Create blank project** › **Private** › con README.
2. **Settings** › **CI/CD** › **Runners**.
3. Buscad el runner de instancia con la etiqueta `curso`, en verde.

Si la lista está vacía, activad **Turn on instance runners for this project**.

## Ejercicio 2 · Vuestro primer job

1. **Build** › **Pipeline editor**. Si no hay fichero, pulsad el botón central para crearlo.
2. Borrad el ejemplo y pegad el punto de control 2.
3. Abajo, en **Branch**, escribid `practica`. **Commit changes**, sin marcar la creación de la Merge Request.
4. **Build** › **Pipelines** › vuestro pipeline › job `hola`.

### Punto de control 2

```yaml
hola:
  image: php:8.4-cli
  tags: [curso]
  script:
    - echo "Hola, $GITLAB_USER_LOGIN"
    - php -v
```

| Nivel | Qué hacer |
|---|---|
| 1 | El job `hola` está en verde y el log muestra la versión de PHP |
| 2 | Cambiad `curso` por `cursoo`. ¿Qué pasa con el job? Arregladlo |
| 3 | ¿Qué versión de runner ha ejecutado el job? Está en el log |

## Ejercicio 3 · Dos fases y un fallo a propósito

1. **Build** › **Pipeline editor**. Arriba, elegid la rama `practica`.
2. Sustituid todo por el punto de control 3.
3. Mirad la pestaña **Visualize** y después **Commit changes**.
4. Abrid el pipeline y buscad `pdo_mysql` en el log de `modulos`.

### Punto de control 3

```yaml
stages: [comprobar, probar]

default:
  image: php:8.4-cli
  tags: [curso]

version:
  stage: comprobar
  script:
    - php -v

modulos:
  stage: probar
  script:
    - php -m
```

| Nivel | Qué hacer |
|---|---|
| 1 | Dos jobs en verde, uno detrás de otro |
| 2 | Añadid la línea `- php -r 'exit(1);'` al `script` de `version`. ¿Qué le pasa a `modulos`? Quitadla |
| 3 | Añadid un tercer job en la fase `probar` que muestre el commit con `$CI_COMMIT_SHORT_SHA` |

Antes de seguir, dejad el pipeline en verde.

## Ejercicio 4 · El pipeline en la Merge Request

1. En el editor, rama `practica`, pegad el punto de control 4. **Commit changes**.
2. **Build** › **Pipelines**: no aparece ningún pipeline nuevo. Es lo esperado.
3. **Code** › **Merge requests** › **New merge request**: de `practica` a `main`. **Compare branches and continue** › **Create merge request**.
4. En la pestaña **Pipelines** de la Merge Request ya hay un pipeline.

No integréis la Merge Request: se usa en el laboratorio.

### Punto de control 4

```yaml
stages: [comprobar, probar]

default:
  image: php:8.4-cli
  tags: [curso]

workflow:
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH

version:
  stage: comprobar
  script:
    - php -v

modulos:
  stage: probar
  script:
    - php -m
```

| Nivel | Qué hacer |
|---|---|
| 1 | La Merge Request muestra un pipeline en verde |
| 2 | Haced que `modulos` se ejecute solo en `main`. ¿Qué cambia en la Merge Request? |
| 3 | Añadid `interruptible: true` dentro de `default` y haced dos commits seguidos. ¿Qué le pasa al primer pipeline? |

## Laboratorio · Que el código roto no llegue a main

La misma rama `practica` y la misma Merge Request.

### Nivel 1 · Sintaxis, bloqueo, romper y arreglar

1. **Code** › **Repository** › rama `practica` › **+** › **New file**. Nombre: `src/Factura.php`, con la F mayúscula. Pegad el contenido y **Commit changes** en `practica`.

```php
<?php
declare(strict_types=1);
namespace Curso;

final class Factura
{
    public function __construct(
        private float $base,
        private float $iva = 21.0
    ) {}

    public function total(): float
    {
        return round($this->base
            * (1 + $this->iva / 100), 2);
    }
}
```

2. En el editor, rama `practica`, pegad el punto de control 5.
3. **Settings** › **Merge requests** › **Merge checks** › marcad **Pipelines must succeed** › **Save changes**.
4. Abrid `src/Factura.php` en la rama `practica` › **Edit** › **Edit single file**. Cambiad `return` por `retrun` y guardad. Mirad el log del job y la Merge Request.
5. Arregladlo con otro commit.

#### Punto de control 5

```yaml
stages: [comprobar, probar, empaquetar]

default:
  image: php:8.4-cli
  tags: [curso]
  interruptible: true

workflow:
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH

sintaxis:
  stage: comprobar
  script:
    - find src -name '*.php' -print0
      | xargs -0 -n1 php -l
```

### Nivel 2 · Una prueba del cálculo

1. Cread `tests/factura_test.php` en la rama `practica`.

```php
<?php
declare(strict_types=1);

require __DIR__ . '/../src/Factura.php';

use Curso\Factura;

$casos = [
    'IVA general'  => [(new Factura(100.0))->total(), 121.0],
    'IVA reducido' => [(new Factura(50.0, 10.0))->total(), 55.0],
    'Sin IVA'      => [(new Factura(80.0, 0.0))->total(), 80.0],
];

$fallos = 0;
foreach ($casos as $nombre => [$obtenido, $esperado]) {
    $correcto = $obtenido === $esperado;
    $fallos += $correcto ? 0 : 1;
    echo ($correcto ? 'OK    ' : 'FALLO ') . "$nombre: esperado $esperado, obtenido $obtenido" . PHP_EOL;
}

exit($fallos === 0 ? 0 : 1);
```

2. En el editor, rama `practica`, pegad el punto de control 6.
3. En `src/Factura.php`, cambiad `$this->iva / 100` por `$this->iva / 10`. Es PHP válido, pero el total está mal.
4. Comparad los jobs `sintaxis` y `pruebas`. Después, corregidlo.

#### Punto de control 6

```yaml
stages: [comprobar, probar, empaquetar]

default:
  image: php:8.4-cli
  tags: [curso]
  interruptible: true

workflow:
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH

sintaxis:
  stage: comprobar
  script:
    - find src -name '*.php' -print0
      | xargs -0 -n1 php -l

pruebas:
  stage: probar
  needs: [sintaxis]
  script:
    - php tests/factura_test.php
```

### Nivel 3 · Integrar y descargar el paquete

1. En el editor, rama `practica`, pegad el punto de control 7.
2. Con la Merge Request en verde, pulsad **Merge**. Si aparece **Rebase**, pulsadlo antes.
3. **Build** › **Pipelines** › el pipeline de `main`: ahora está el job `paquete`.
4. Job `paquete` › **Job artifacts** › **Browse** › `dist`.

#### Punto de control 7

```yaml
stages: [comprobar, probar, empaquetar]

default:
  image: php:8.4-cli
  tags: [curso]
  interruptible: true

workflow:
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH

sintaxis:
  stage: comprobar
  script:
    - find src -name '*.php' -print0
      | xargs -0 -n1 php -l

pruebas:
  stage: probar
  needs: [sintaxis]
  script:
    - php tests/factura_test.php

paquete:
  stage: empaquetar
  needs: [pruebas]
  rules:
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH
  script:
    - mkdir -p dist
    - echo "$CI_COMMIT_SHA" > dist/VERSION
    - tar -czf dist/core.tar.gz src
  artifacts:
    paths: [dist/]
    expire_in: 1 week
```

### Opcional · El botón de desplegar

Para quien vaya sobrado. Es un adelanto de los despliegues de la Sesión 5. Es una simulación: no se copia nada a ningún servidor.

1. Antes de integrar, pegad el punto de control 8 en lugar del 7. Si ya habéis integrado, hacedlo en una rama nueva creada desde `main`, con otra Merge Request.
2. Integrad la Merge Request y abrid el pipeline de `main`. El job `desplegar-pruebas` espera a que alguien lo lance.
3. Pulsad el botón de ejecutar del job.
4. **Operate** › **Environments** › `pruebas`: qué commit está desplegado, cuándo y quién lo lanzó.

#### Punto de control 8

```yaml
stages: [comprobar, probar, empaquetar, desplegar]

default:
  image: php:8.4-cli
  tags: [curso]
  interruptible: true

workflow:
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH

sintaxis:
  stage: comprobar
  script:
    - find src -name '*.php' -print0
      | xargs -0 -n1 php -l

pruebas:
  stage: probar
  needs: [sintaxis]
  script:
    - php tests/factura_test.php

paquete:
  stage: empaquetar
  needs: [pruebas]
  rules:
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH
  script:
    - mkdir -p dist
    - echo "$CI_COMMIT_SHA" > dist/VERSION
    - tar -czf dist/core.tar.gz src
  artifacts:
    paths: [dist/]
    expire_in: 1 week

desplegar-pruebas:
  stage: desplegar
  needs: [paquete]
  rules:
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH
      when: manual
      allow_failure: true
  environment:
    name: pruebas
  script:
    - echo "Simulación, no se copia nada"
    - cat dist/VERSION
```

## Si algo no sale

| Lo que se ve | Qué hacer |
|---|---|
| Job en `pending` | Revisad que la etiqueta sea `curso` |
| `jobs config should contain at least one visible job` | Los nombres de los jobs van en la primera columna |
| `find: src: No such file or directory` | El fichero se creó en otra rama. Cread `src/Factura.php` en `practica` |
| La Merge Request no tiene pipeline | Revisad el bloque `workflow` |
| Se puede integrar en rojo | Falta pulsar **Save changes** en Merge checks |
| Sigue sin salir | Pegad el último punto de control, o mensaje privado a Joan Cifo |

## Para la Sesión 5 · Core lanza a Custom

Vuestro `s3-<usuario>` hace de Core y un proyecto nuevo hace de Custom. Hace falta haber terminado el punto de control 7.

1. Cread el proyecto `s4-custom-<usuario>`: privado, con README y en vuestro espacio personal.
2. En `s4-custom-<usuario>` › **Build** › **Pipeline editor**, pegad esto y confirmadlo en `main`. No se crea ningún pipeline: es lo esperado.

```yaml
# Pipeline de s4-custom-<usuario>: solo lo lanza otro proyecto
workflow:
  rules:
    - if: $CI_PIPELINE_SOURCE == "pipeline"

contra-core:
  image: composer:2
  tags: [curso]
  script:
    - echo "Comprobando contra Core $CORE_SHA"
    - ACCESO="gitlab-ci-token:$CI_JOB_TOKEN"
    - URL="$CI_SERVER_PROTOCOL://$ACCESO@$CI_SERVER_FQDN"
    - git clone --quiet "$URL/$CORE_PATH.git" core
    - git -C core checkout --quiet "$CORE_SHA"
    - php core/tests/factura_test.php
```

3. En `s3-<usuario>` › **Settings** › **CI/CD** › **Job token permissions** › **Add** › **Group or project**, añadid `<usuario>/s4-custom-<usuario>`.
4. En `s3-<usuario>`, en una rama nueva creada desde `main`, añadid este job al final de `.gitlab-ci.yml`. Cambiad las dos apariciones de `<usuario>`. Merge Request y Merge.

```yaml
compatibilidad-custom:
  stage: empaquetar
  needs: [pruebas]
  rules:
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH
  variables:
    CORE_SHA: $CI_COMMIT_SHA
    CORE_PATH: $CI_PROJECT_PATH
  trigger:
    project: <usuario>/s4-custom-<usuario>
    strategy: mirror
```

5. Abrid el pipeline de `main` en `s3-<usuario>`: a la derecha aparece el pipeline del otro proyecto.

## Documentación oficial

- [Referencia de `.gitlab-ci.yml`](https://docs.gitlab.com/ci/yaml/)
- [Reglas de jobs](https://docs.gitlab.com/ci/jobs/job_rules/)
- [Gestión de runners](https://docs.gitlab.com/ci/runners/runners_scope/)
- [Pipelines de Merge Request](https://docs.gitlab.com/ci/pipelines/merge_request_pipelines/)
- [Pipelines multiproyecto](https://docs.gitlab.com/ci/pipelines/downstream_pipelines/)
