#!/usr/bin/env bash
# Genera core.bundle y custom.bundle con histórico simulado (migrado desde SVN)
set -euo pipefail
OUT=${1:-./bundles}; rm -rf "$OUT" && mkdir -p "$OUT"; W=$(mktemp -d)
SVN=https://svn.ejemplo.local/crm; UUID=6f1c2a9e-3b7d-4e21-9c55-0d8a4b2e7f13
ANA="Ana Martín <ana.martin@ejemplo.local>"; LUIS="Luis Romero <luis.romero@ejemplo.local>"; MARTA="Marta Soler <marta.soler@ejemplo.local>"
c() { # c "autor" fecha "mensaje" [rev]
  local a="$1" d="$2" m="$3" r="${4:-}"
  [ -n "$r" ] && m="$m"$'\n\n'"git-svn-id: $SVN/trunk/$REPO@$r $UUID"
  git add -A
  GIT_AUTHOR_NAME="${a% <*}" GIT_AUTHOR_EMAIL="$(sed 's/.*<\(.*\)>/\1/' <<<"$a")" GIT_COMMITTER_NAME="${a% <*}" GIT_COMMITTER_EMAIL="$(sed 's/.*<\(.*\)>/\1/' <<<"$a")" \
  GIT_AUTHOR_DATE="$d" GIT_COMMITTER_DATE="$d" git -c core.autocrlf=false -c commit.gpgsign=false commit -q -m "$m"
}
# ---------------- CORE ----------------
REPO=core; mkdir "$W/core" && cd "$W/core" && git init -q -b main && git config core.autocrlf false && git config commit.gpgsign false
mkdir -p src public config
cat > README.md <<'R'
# CRM · Producto estándar (Core)

Repositorio de práctica del curso de Git y GitLab. No contiene código real.
R
cat > .gitignore <<'R'
/vendor/
/config/config.php
*.log
R
cat > composer.json <<'R'
{
    "name": "curso/crm-core",
    "description": "Producto estándar del CRM (práctica del curso)",
    "type": "project",
    "require": {
        "php": ">=8.1"
    },
    "autoload": {
        "psr-4": { "Curso\\": "src/" }
    }
}
R
cat > public/index.php <<'R'
<?php
declare(strict_types=1);

require __DIR__ . '/../src/Factura.php';

echo 'CRM en marcha' . PHP_EOL;
R
cat > src/Factura.php <<'R'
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
R
c "$ANA" "2023-03-14T10:12:00+01:00" "Estructura inicial del producto estándar" 1201
cat > config/config.ejemplo.php <<'R'
<?php
// Copiad este fichero como config.php y poned vuestros datos locales.
// config.php no se versiona: está en .gitignore.
return [
    'db_host' => '127.0.0.1',
    'db_nombre' => 'crm_local',
    'db_usuario' => 'crm',
    'db_clave' => 'cambiar',
];
R
c "$LUIS" "2023-06-02T17:40:00+02:00" "Configuración local de ejemplo" 1288
mkdir -p legacy; printf '<?php\r\n// Informe antiguo, editado siempre desde Windows\r\n$mes = date(\x27m\x27);\r\necho "Informe de facturacion del mes $mes";\r\n' > legacy/informe.php
c "$ANA" "2024-01-19T09:05:00+01:00" "Informe legado de facturación" 1530
cat > src/Factura.php <<'R'
<?php
declare(strict_types=1);
namespace Curso;

final class Factura
{
    /** @var list<array{concepto: string, importe: float, unidades: int}> */
    private array $lineas = [];

    public function __construct(
        private string $cliente,
        private float $iva = 21.0
    ) {}

    public function anadirLinea(string $concepto, float $importe, int $unidades = 1): void
    {
        $this->lineas[] = ['concepto' => $concepto, 'importe' => $importe, 'unidades' => $unidades];
    }

    public function base(): float
    {
        $base = 0.0;
        foreach ($this->lineas as $linea) {
            $base += $linea['importe'];
        }
        return $base;
    }

    public function total(): float
    {
        return round($this->base()
            * (1 + $this->iva / 100), 2);
    }

    public function resumen(): string
    {
        return 'Factura de '.$this->cliente.': '.count($this->lineas).' líneas';
    }
}
R
c "$LUIS" "2024-11-07T12:30:00+01:00" "Factura admite varias líneas" 1874
mkdir -p tests; cat > tests/factura_test.php <<'R'
<?php
declare(strict_types=1);

require __DIR__ . '/../src/Factura.php';

use Curso\Factura;

$una = new Factura('ACME');
$una->anadirLinea('Licencia', 100.0);

$tres = new Factura('ACME');
$tres->anadirLinea('Horas de soporte', 10.0, 3);

$reducido = new Factura('Beta', 10.0);
$reducido->anadirLinea('Libro', 50.0);

$casos = [
    'Una línea'    => [$una->total(), 121.0],
    'Tres unidades' => [$tres->total(), 36.3],
    'IVA reducido' => [$reducido->total(), 55.0],
];

$fallos = 0;
foreach ($casos as $nombre => [$obtenido, $esperado]) {
    $correcto = $obtenido === $esperado;
    $fallos += $correcto ? 0 : 1;
    echo ($correcto ? 'OK    ' : 'FALLO ') . "$nombre: esperado $esperado, obtenido $obtenido" . PHP_EOL;
}

exit($fallos === 0 ? 0 : 1);
R
c "$MARTA" "2026-12-17T16:20:00+01:00" "Añade pruebas de Factura"
cat >> README.md <<'R'

## Preparar el entorno

1. Clonad este repositorio por HTTPS.
2. Clonad `custom` dentro de esta carpeta, en `custom/`.
3. Añadid `custom/` a `.git/info/exclude`.
4. Copiad `config/config.ejemplo.php` como `config/config.php`.

## Probar

```bash
php tests/factura_test.php
```
R
c "$ANA" "2026-12-18T11:00:00+01:00" "README: cómo preparar el entorno"
git bundle create -q "$OUT/core.bundle" --all
# ---------------- CUSTOM ----------------
REPO=custom; mkdir "$W/custom" && cd "$W/custom" && git init -q -b main && git config core.autocrlf false && git config commit.gpgsign false
mkdir -p clientes/acme
cat > README.md <<'R'
# CRM · Personalizaciones (Custom)

Una carpeta por cliente en `clientes/`. Se clona dentro de `core/`, en `custom/`.
R
cat > clientes/acme/config.php <<'R'
<?php
return [
    'nombre' => 'ACME',
    'iva' => 21.0,
];
R
c "$LUIS" "2023-03-14T10:20:00+01:00" "Estructura inicial de personalizaciones" 1202
mkdir -p clientes/beta; cat > clientes/beta/config.php <<'R'
<?php
return [
    'nombre' => 'Beta Libros',
    'iva' => 4.0,
];
R
c "$MARTA" "2024-05-21T13:45:00+02:00" "Cliente Beta: IVA superreducido" 1702
cat > clientes/acme/informe.php <<'R'
<?php
declare(strict_types=1);

// Informe propio de ACME: usa la Factura del producto estándar.
require __DIR__ . '/../../../src/Factura.php';

$config = require __DIR__ . '/config.php';
$factura = new Curso\Factura($config['nombre'], $config['iva']);
$factura->anadirLinea('Cuota mensual', 250.0);
echo $factura->resumen() . ' · total ' . $factura->total() . PHP_EOL;
R
c "$LUIS" "2026-12-17T16:45:00+01:00" "ACME: informe propio con la Factura de Core"
git bundle create -q "$OUT/custom.bundle" --all
rm -rf "$W"; ls -la "$OUT"
