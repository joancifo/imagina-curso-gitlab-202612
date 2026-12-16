# Sesión 4 · Runners y pipelines de calidad

Curso *Control de Versiones con Git y GitLab Self-Managed* · Joan Cifo · Miércoles 16 de diciembre de 2026

**Dejad esta página abierta en una pestaña toda la tarde.** Aquí están todos los textos para copiar.

**No hay que instalar nada.** Hoy solo hace falta el navegador, con vuestra sesión de GitLab iniciada. Ni Git, ni Visual Studio Code, ni terminal, ni token, ni Docker, ni PHP.

## Cómo se usa

- Todo se hace en vuestro proyecto `s3-<usuario>`, en la rama `practica`. Sobre `wolfcrm` no se toca nada.
- Cada **punto de control** es el fichero `.gitlab-ci.yml` completo en ese momento. Si os habéis perdido algo, pegad el último punto de control y seguid con el grupo.
- Cada ejercicio tiene tres niveles. **El nivel 1 es suficiente para seguir la sesión.**

| Ejercicio | Punto de control |
|---|---|
| 1 · Vuestro proyecto y el runner | |
| 2 · Vuestro primer job | [2](#punto-de-control-2) |
| 3 · Dos fases y una Merge Request | [3](#punto-de-control-3) |
| [Laboratorio](#laboratorio--que-el-código-roto-no-llegue-a-main), nivel 1 · Sintaxis y bloqueo | [4](#punto-de-control-4) |
| Laboratorio, nivel 2 · Una prueba del cálculo | [5](#punto-de-control-5) |
| Laboratorio, nivel 3 · El paquete | [6](#punto-de-control-6) |
| Opcional, adelanto de la Sesión 5 · El botón de desplegar | [7](#punto-de-control-7) |

Para administradores: [cómo montar vuestro propio runner](#anexo--montar-vuestro-propio-runner), paso a paso.

## Glosario

| Palabra | Qué es |
|---|---|
| Pipeline | Todas las comprobaciones que GitLab lanza para un cambio |
| Stage | Una fase del pipeline. Van en orden: si una falla, la siguiente no empieza |
| Job | Una tarea dentro de una fase |
| Script | Los comandos que ejecuta un job. Si uno falla, el job queda en rojo |
| Runner | El programa que recoge los jobs y los ejecuta en otra máquina |
| Imagen | El entorno donde se ejecuta el job. `php:8.4-cli` trae PHP 8.4 |
| Log | Lo que el job ha escrito en pantalla. Se lee de abajo arriba cuando falla |
| Artifact | Un fichero que produce un job y que GitLab guarda |
| `.gitlab-ci.yml` | El fichero donde se escribe todo lo anterior |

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

## Ejercicio 3 · Dos fases y una Merge Request

1. **Build** › **Pipeline editor**. Arriba, elegid la rama `practica`.
2. Sustituid todo por el punto de control 3. Mirad la pestaña **Visualize** y pulsad **Commit changes**.
3. **Build** › **Pipelines**: no aparece ningún pipeline nuevo. Es lo esperado.
4. **Code** › **Merge requests** › **New merge request**: de `practica` a `main`. **Compare branches and continue** › **Create merge request**.
5. En la pestaña **Pipelines** de la Merge Request ya hay un pipeline. Abrid el job `modulos` y buscad `pdo_mysql` en el log.

No integréis la Merge Request: se usa en el laboratorio.

### Punto de control 3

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
| 1 | La Merge Request está abierta y sus dos jobs, en verde |
| 2 | Añadid la línea `- php -r 'exit(1);'` al `script` de `version`. ¿Qué le pasa a `modulos`? Quitadla |
| 3 | Haced que `modulos` se ejecute solo en `main`. ¿Qué cambia en la Merge Request? |

Antes de seguir, dejad el pipeline en verde.

<details>
<summary>Solución</summary>

- Nivel 1: `pdo_mysql` no aparece. La imagen oficial de PHP no lo trae.
- Nivel 2: `version` queda en rojo y `modulos` no se ejecuta, porque su fase va después.
- Nivel 3: añadid esto a `modulos`. El job deja de aparecer en la Merge Request.

```yaml
  rules:
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH
```

</details>

## Laboratorio · Que el código roto no llegue a main

La misma rama `practica` y la misma Merge Request. Trabajáis a vuestro ritmo, de 16:15 a 16:45. A las 17:00 se corrige entero, paso a paso.

**Si os falta la Merge Request**, haced primero el Ejercicio 3: son cinco pasos.

**Si algo no sale**, en este orden: la tabla «Si no sale» de ese nivel, la solución desplegable, y el punto de control. Si en cinco minutos no avanzáis, copiad el punto de control y seguid. Las dudas, por mensaje privado a Joan Cifo: se resuelven al empezar la corrección.

### Nivel 1 · Sintaxis, bloqueo, romper y arreglar

**Paso 1. Crear el fichero PHP.** **Code** › **Repository** › rama `practica` › **+** › **New file**. En el nombre escribid `src/Factura.php`, con la F mayúscula. Pegad el contenido y pulsad **Commit changes**, en la rama `practica`.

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

Debéis ver: la carpeta `src` en la rama `practica`.

**Paso 2. Añadir la comprobación.** **Build** › **Pipeline editor** › rama `practica`. Sustituid todo por el punto de control 4 y pulsad **Commit changes**.

Debéis ver: en la Merge Request, pestaña **Pipelines**, un pipeline con el job `sintaxis` en verde.

**Paso 3. Activar el bloqueo.** **Settings** › **Merge requests** › **Merge checks** › marcad **Pipelines must succeed** › **Save changes**.

Debéis ver: la casilla sigue marcada al recargar la página.

**Paso 4. Romperlo a propósito.** Abrid `src/Factura.php` en la rama `practica` › **Edit** › **Edit single file**. Cambiad `return` por `retrun` y pulsad **Commit changes**.

Debéis ver: `sintaxis` en rojo, con esta línea en el log, y la Merge Request sin poder integrarse.

```text
PHP Parse error:  syntax error, unexpected identifier "round" in src/Factura.php on line 14
```

**Paso 5. Arreglarlo.** Volved a poner `return` con otro commit.

Debéis ver: `sintaxis` en verde y la Merge Request lista para integrar. **Nivel 1 terminado.**

| Si no sale | Qué hacer |
|---|---|
| `find: src: No such file or directory` | El fichero está en otra rama. Repetid el paso 1 en `practica` |
| Con el error, el job sigue en verde | Aún estáis viendo el pipeline anterior. Abrid el más reciente |
| Se puede integrar en rojo | Falta **Save changes** en el paso 3 |
| No aparece ningún pipeline | No hay Merge Request abierta de `practica` a `main` |

#### Punto de control 4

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

**Paso 1. Crear la prueba.** Igual que antes, en la rama `practica`: **+** › **New file**, con el nombre `tests/factura_test.php`. Si estáis dentro de la carpeta `src`, volved antes a la raíz del repositorio.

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

**Paso 2. Añadir el job.** Pipeline editor, rama `practica`, punto de control 5.

Debéis ver: `sintaxis` y `pruebas` en verde. En el log de `pruebas`, tres líneas que empiezan por `OK`.

**Paso 3. Estropear el cálculo.** En `src/Factura.php`, cambiad `$this->iva / 100` por `$this->iva / 10`. Es PHP válido, pero el total está mal.

Debéis ver: `sintaxis` en verde y `pruebas` en rojo, con estas líneas.

```text
FALLO IVA general: esperado 121, obtenido 310
FALLO IVA reducido: esperado 55, obtenido 100
OK    Sin IVA: esperado 80, obtenido 80
```

**Paso 4. Corregirlo** con otro commit. **Nivel 2 terminado.**

<details>
<summary>Solución</summary>

`sintaxis` solo comprueba que el PHP se puede interpretar, y `iva / 10` se interpreta sin problema. `pruebas` ejecuta el código y compara el resultado, así que es la que detecta el error. Hacen falta las dos.

</details>

| Si no sale | Qué hacer |
|---|---|
| `Failed opening required` | `src/Factura.php` no existe en `practica` o tiene la f minúscula |
| `Could not open input file` | La prueba no está en `tests/factura_test.php`. Revisad que no esté en `src/tests/` |
| `Class "Curso\Factura" not found` | Copiad de nuevo `src/Factura.php` de esta página |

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

pruebas:
  stage: probar
  needs: [sintaxis]
  script:
    - php tests/factura_test.php
```

### Nivel 3 · Integrar y descargar el paquete

1. En el editor, rama `practica`, pegad el punto de control 6.
2. Con la Merge Request en verde, pulsad **Merge**. Si aparece **Rebase**, pulsadlo antes.
3. **Build** › **Pipelines** › el pipeline de `main`: ahora está el job `paquete`.
4. Job `paquete` › **Job artifacts** › **Browse** › `dist`. Descargad `core.tar.gz`.

Debéis ver: `paquete` en el pipeline de `main`. En el de la Merge Request no aparece, y es correcto. **Nivel 3 terminado.**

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

1. Antes de integrar, pegad el punto de control 7 en lugar del 6. Si ya habéis integrado, hacedlo en una rama nueva creada desde `main`, con otra Merge Request.
2. Integrad la Merge Request y abrid el pipeline de `main`. El job `desplegar-pruebas` espera a que alguien lo lance.
3. Pulsad el botón de ejecutar del job.
4. **Operate** › **Environments** › `pruebas`: qué commit está desplegado, cuándo y quién lo lanzó.

#### Punto de control 7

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

## Si algo no sale, en cualquier ejercicio

| Lo que se ve | Qué hacer |
|---|---|
| Job en `pending` | Revisad que la etiqueta sea `curso` |
| Job en `pending` con la etiqueta correcta | Hay cola: esperad. Si pasan cinco minutos, seguid escribiendo los pasos siguientes y comprobad el fichero en **Pipeline editor** › **Validate** › **Validate pipeline** |
| `jobs config should contain at least one visible job` | Los nombres de los jobs van en la primera columna |
| La Merge Request no tiene pipeline | Revisad el bloque `workflow` |
| Sigue sin salir | Pegad el último punto de control, o mensaje privado a Joan Cifo |

## Para la Sesión 5 · Core lanza a Custom

Vuestro `s3-<usuario>` hace de Core y un proyecto nuevo hace de Custom. Hace falta haber terminado el punto de control 6.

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

## Anexo · Montar vuestro propio runner

No hace falta para la sesión. Es para quien administre la plataforma: el runner que se usa en clase es temporal, y estos son los mismos pasos para tener el vuestro.

**Qué necesitáis:** ser administrador de GitLab y una máquina Linux con Docker que llegue por red a vuestro GitLab. Mejor que no sea el mismo servidor donde está GitLab.

**Paso 1. En GitLab.** **Admin** › **CI/CD** › **Runners** › **Create instance runner**. Sistema: Linux. Etiqueta: la que vayáis a usar en `tags`, por ejemplo `curso`. **Run untagged** y **Protected**, desmarcados. Tiempo máximo: `900`. Al crearlo aparece un token que empieza por `glrt-`: copiadlo, porque solo se muestra durante un tiempo limitado.

**Paso 2. En la máquina, arrancar el runner.** El volumen guarda su configuración. La versión debe coincidir con la de vuestro GitLab en los dos primeros números.

```bash
docker volume create gitlab-runner-config

docker run -d --name gitlab-runner --restart always \
  -v gitlab-runner-config:/etc/gitlab-runner \
  -v /var/run/docker.sock:/var/run/docker.sock \
  gitlab/gitlab-runner:v19.6.2
```

**Paso 3. Guardar el token sin que quede en el historial.** Ejecutad la línea, pegad el token y pulsad Enter. No se ve al pegarlo.

```bash
read -rs CI_SERVER_TOKEN && export CI_SERVER_TOKEN
```

**Paso 4. Conectarlo con vuestro GitLab.** Cambiad la dirección por la vuestra, con el puerto si lo tiene.

```bash
docker exec -e CI_SERVER_TOKEN gitlab-runner gitlab-runner register --non-interactive \
  --url "https://<vuestro-gitlab>" --executor docker \
  --docker-image php:8.4-cli --docker-pull-policy if-not-present

unset CI_SERVER_TOKEN
```

**Paso 5. Permitir varios jobs a la vez.** Por defecto ejecuta uno. El runner relee el fichero solo, no hay que reiniciar.

```bash
docker exec gitlab-runner sed -i 's/^concurrent = .*/concurrent = 4/' /etc/gitlab-runner/config.toml
```

**Paso 6. Comprobarlo.**

```bash
docker exec gitlab-runner gitlab-runner verify
```

Debéis ver `is alive` en la terminal y el runner **Online** en **Admin** › **CI/CD** › **Runners**. La prueba real es el Ejercicio 2 de esta página.

| Si no sale | Qué hacer |
|---|---|
| `x509: certificate signed by unknown authority` | Vuestro GitLab usa una CA interna. Cread la carpeta con `docker exec gitlab-runner mkdir -p /etc/gitlab-runner/certs`, copiadla con `docker cp ca.crt gitlab-runner:/etc/gitlab-runner/certs/ca.crt` y ejecutad `docker restart gitlab-runner` |
| El runner no llega a estar Online | Desde esa máquina no se llega a GitLab: red, VPN o cortafuegos |
| Online, pero los jobs siguen en `pending` | La etiqueta del job no coincide con la del runner, o **Protected** está marcado |

Antes de usarlo en proyectos reales, revisad la seguridad: los jobs sin `privileged`, el socket de Docker solo en el runner y un runner distinto para desplegar.

## Documentación oficial

- [Referencia de `.gitlab-ci.yml`](https://docs.gitlab.com/ci/yaml/)
- [Reglas de jobs](https://docs.gitlab.com/ci/jobs/job_rules/)
- [Gestión de runners](https://docs.gitlab.com/ci/runners/runners_scope/)
- [Pipelines de Merge Request](https://docs.gitlab.com/ci/pipelines/merge_request_pipelines/)
- [Pipelines multiproyecto](https://docs.gitlab.com/ci/pipelines/downstream_pipelines/)
