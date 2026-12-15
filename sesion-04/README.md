# Sesión 4 · Runners y pipelines de calidad

Curso *Control de Versiones con Git y GitLab Self-Managed* · Joan Cifo · Miércoles 16 de diciembre de 2026

Laboratorio de 30 minutos, individual, en vuestro proyecto `s3-<usuario>`. Los textos de esta página son los mismos que salen en las diapositivas, listos para copiar.

## Qué necesitáis

- Vuestro GitLab abierto y vuestro proyecto personal `s3-<usuario>`.
- Git y Visual Studio Code. En Windows, usad el terminal **Git Bash** dentro de VS Code.
- Un token personal con `read_repository` y `write_repository`. Todo el acceso es por HTTPS.

No necesitáis Docker ni PHP en vuestro equipo: los jobs los ejecuta el runner con la etiqueta `curso`.

## Reglas

1. Solo se escribe en `s3-<usuario>`. Sobre `wolfcrm` no se toca nada.
2. Ningún token ni contraseña se pega en el chat.
3. Sustituid `<host>` y `<usuario>` por los vuestros. La URL correcta es la que muestra el botón **Code** del proyecto.

---

## Ejercicio 12 · Primer pipeline (15:54)

`s3-<usuario>` › **Build** › **Pipeline editor**. Borrad el ejemplo, escribid esto y confirmadlo en la rama `feature/primer-pipeline`, sin crear Merge Request.

```yaml
stages:
  - saludar
  - comprobar

default:
  image: php:8.4-cli
  tags:
    - curso

hola:
  stage: saludar
  script:
    - echo "Pipeline de $GITLAB_USER_LOGIN"

version-php:
  stage: comprobar
  script:
    - php -v
    - php -m
```

---

## Laboratorio (17:00 a 17:30)

### Paso 1 · Clonar y crear la rama (17:03)

```bash
# Solo si no lo tenéis clonado
git clone https://<host>/<usuario>/s3-<usuario>.git

cd s3-<usuario>
git switch main
git pull
git switch -c feature/pipeline-calidad
git status
code .
```

Si pide credenciales: usuario, el vuestro; contraseña, el token personal.

### Paso 2 · La aplicación de ejemplo (17:07)

```bash
mkdir -p src tests
```

Cread estos cinco ficheros en VS Code. Respetad las mayúsculas: el runner es Linux.

**`src/Factura.php`**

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

**`tests/factura_test.php`**

```php
<?php

declare(strict_types=1);

require __DIR__ . '/../vendor/autoload.php';

use Curso\Factura;

$casos = [
    'IVA general' => [(new Factura(100.0))->total(), 121.0],
    'IVA reducido' => [(new Factura(50.0, 10.0))->total(), 55.0],
    'Sin IVA' => [(new Factura(80.0, 0.0))->total(), 80.0],
];

$fallos = 0;
foreach ($casos as $nombre => [$obtenido, $esperado]) {
    $correcto = $obtenido === $esperado;
    $fallos += $correcto ? 0 : 1;
    echo ($correcto ? 'OK    ' : 'FALLO ') . "$nombre: esperado $esperado, obtenido $obtenido" . PHP_EOL;
}

exit($fallos === 0 ? 0 : 1);
```

**`composer.json`**

```json
{
    "name": "curso/s3-core",
    "description": "Proyecto de prácticas de la Sesión 4",
    "type": "project",
    "license": "proprietary",
    "require": {
        "php": ">=8.1"
    },
    "autoload": {
        "psr-4": {
            "Curso\\": "src/"
        }
    }
}
```

**`composer.lock`**

```json
{
    "_readme": [
        "This file locks the dependencies of your project to a known state",
        "Read more about it at https://getcomposer.org/doc/01-basic-usage.md#installing-dependencies",
        "This file is @generated automatically"
    ],
    "content-hash": "229296141b8e412f92c666a4194274f5",
    "packages": [],
    "packages-dev": [],
    "aliases": [],
    "minimum-stability": "stable",
    "stability-flags": {},
    "prefer-stable": false,
    "prefer-lowest": false,
    "platform": {
        "php": ">=8.1"
    },
    "platform-dev": {},
    "plugin-api-version": "2.6.0"
}
```

**`.gitignore`**

```gitignore
vendor/
dist/
```

### Paso 3 · El pipeline (17:12)

**`.gitlab-ci.yml`**, en la raíz del proyecto.

```yaml
# Pipeline de calidad de s3-<usuario>
stages: [validar, probar, empaquetar]

# Lo que heredan todos los jobs
default:
  image: php:8.4-cli
  tags: [curso]
  interruptible: true

# Cuándo se crea el pipeline: en una Merge Request o en main
workflow:
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH

# Plantilla: empieza por un punto, no se ejecuta, se usa con extends
.si-cambia-codigo:
  rules:
    - changes:
        - "**/*.php"
        - composer.json
        - composer.lock
        - .gitlab-ci.yml

# Se ejecuta siempre: garantiza que toda Merge Request tenga pipeline
contexto:
  stage: validar
  script:
    - echo "Origen $CI_PIPELINE_SOURCE"
    - echo "Commit $CI_COMMIT_SHORT_SHA"

sintaxis:
  stage: validar
  extends: .si-cambia-codigo
  script:
    - find src tests -name '*.php' -print0
      | xargs -0 -n1 php -l

dependencias:
  stage: validar
  extends: .si-cambia-codigo
  image: composer:2
  script:
    - composer validate --strict
    - composer install --no-interaction --prefer-dist
  artifacts:
    paths: [vendor/]
    expire_in: 1 hour

pruebas:
  stage: probar
  extends: .si-cambia-codigo
  needs: [sintaxis, dependencias]
  script:
    - php tests/factura_test.php

# Solo en main y solo si ha cambiado el código
paquete:
  stage: empaquetar
  needs: [dependencias, pruebas]
  rules:
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH
      changes:
        - "**/*.php"
        - composer.json
        - composer.lock
        - .gitlab-ci.yml
  script:
    - mkdir -p dist
    - echo "$CI_COMMIT_SHA" > dist/VERSION
    - tar -czf "dist/core-$CI_COMMIT_SHORT_SHA.tar.gz"
      src vendor composer.json composer.lock
  artifacts:
    name: core-$CI_COMMIT_SHORT_SHA
    paths: [dist/]
    expire_in: 1 week
```

### Paso 4 · Merge Request y bloqueo (17:17)

```bash
git add .
git status                  # seis ficheros nuevos, ninguno de vendor/
git commit -m "Pipeline de calidad"
git push -u origin feature/pipeline-calidad
```

1. Abrid el enlace que devuelve el push y cread la Merge Request hacia `main`.
2. **Settings** › **Merge requests** › **Merge checks** › marcad **Pipelines must succeed** y guardad.
3. En la Merge Request, pestaña **Pipelines**: cuatro jobs en verde.

### Paso 5 · Romperlo y arreglarlo (17:22)

En `src/Factura.php`, cambiad `return` por `retrun`.

```bash
git commit -am "Error a propósito"
git push
```

Mirad el log del job `sintaxis`, el estado de `pruebas` y qué dice la Merge Request. Después, corregid la línea.

```bash
git commit -am "Corrige la sintaxis"
git push
```

### Paso 6 · Integrar y descargar el paquete (17:27)

1. Pulsad **Merge**. Si aparece **Rebase**, pulsadlo antes.
2. **Build** › **Pipelines** › el pipeline de `main`: ahora hay cinco jobs.
3. Job `paquete` › **Job artifacts** › **Browse** › `dist/`.

---

## Si termináis antes

Cada reto, en una rama nueva creada desde `main` actualizada y con su Merge Request.

| Reto | Qué cambiar | Qué observar |
|---|---|---|
| 1 | Solo `README.md` | Cuántos jobs aparecen y cuál es |
| 2 | En `src/Factura.php`, `$this->iva / 100` por `$this->iva / 10` | `sintaxis` pasa y `pruebas` falla: son dos comprobaciones distintas |
| 3 | En `composer.json`, `">=8.1"` por `">=8.2"`, sin tocar `composer.lock` | `dependencias` falla en `composer validate` |

---

## Ejercicio 13 · Core lanza a Custom (ampliación)

Vuestro `s3-<usuario>` hace de Core y un proyecto nuevo hace de Custom.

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
    - composer install -d core --no-interaction
    - php core/tests/factura_test.php
```

3. En `s3-<usuario>` › **Settings** › **CI/CD** › **Job token permissions** › **Add** › **Group or project**, añadid `<usuario>/s4-custom-<usuario>`.
4. En `s3-<usuario>`, en una rama nueva, añadid este job al final de `.gitlab-ci.yml`. Cambiad las dos apariciones de `<usuario>`. Merge Request y Merge.

```yaml
compatibilidad-custom:
  stage: empaquetar
  needs: [pruebas]
  rules:
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH
      changes:
        - "**/*.php"
        - composer.json
        - composer.lock
        - .gitlab-ci.yml
  variables:
    CORE_SHA: $CI_COMMIT_SHA
    CORE_PATH: $CI_PROJECT_PATH
  trigger:
    project: <usuario>/s4-custom-<usuario>
    strategy: mirror
```

5. Abrid el pipeline de `main` en `s3-<usuario>`: a la derecha aparece el pipeline del otro proyecto.
6. Provocad el error: quitad `s4-custom-<usuario>` de la lista del paso 3 y lanzad el pipeline de `main` con **Build** › **Pipelines** › **New pipeline**. El job `contra-core` ya no puede clonar.

---

## Documentación oficial

- [Referencia de `.gitlab-ci.yml`](https://docs.gitlab.com/ci/yaml/)
- [Reglas de jobs](https://docs.gitlab.com/ci/jobs/job_rules/)
- [Gestión de runners](https://docs.gitlab.com/ci/runners/runners_scope/)
- [Pipelines de Merge Request](https://docs.gitlab.com/ci/pipelines/merge_request_pipelines/)
- [Pipelines multiproyecto](https://docs.gitlab.com/ci/pipelines/downstream_pipelines/)
- [Token de job](https://docs.gitlab.com/ci/jobs/ci_job_token/)
