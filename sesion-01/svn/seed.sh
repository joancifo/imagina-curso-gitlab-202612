#!/usr/bin/env bash
# Genera un repositorio SVN monolítico con un histórico realista para el laboratorio.
#
# Incluye a propósito las particularidades que hay que validar en una migración:
#   - Producto estándar (trunk/core) y personalizaciones (trunk/custom) en el mismo repositorio
#   - Varios autores, una revisión SIN autor y una cuenta técnica (svc-puente)
#   - Propiedades svn:ignore en varios niveles
#   - Directorios vacíos (cache/ y uploads/)
#   - Un fichero binario
#   - Una credencial filtrada en el histórico (r6) y retirada después (r7)
#   - Una revisión que toca core y custom a la vez (r9)
#   - Una etiqueta (tags/v1.0)
set -euo pipefail
export LANG=C.UTF-8 LC_ALL=C.UTF-8

REPO="${1:-/srv/svn/producto}"
URL="file://$REPO"
WC="$(mktemp -d)"

svnadmin create "$REPO"

ci() { # ci <usuario> <mensaje>
  svn commit -q --username "$1" -m "$2" "$WC"
  svn update -q "$WC"
}

# r1: estructura estándar trunk/branches/tags
svn mkdir -q --parents --username admin -m "Estructura inicial del monorepositorio" \
  "$URL/trunk/core" "$URL/trunk/custom" "$URL/branches" "$URL/tags"

svn checkout -q "$URL/trunk" "$WC"
cd "$WC"

# r2: primera versión del producto estándar
mkdir -p core/lib core/config core/cache core/uploads
cat > core/index.php <<'PHP'
<?php
// Producto estándar - punto de entrada
require __DIR__ . '/lib/db.php';

define('APP_VERSION', '1.0.0');

echo "Producto " . APP_VERSION . PHP_EOL;
PHP
cat > core/lib/db.php <<'PHP'
<?php
// Conexión a MariaDB. Las credenciales se leen de config/config.php (no versionado)
function db_connect(array $config): PDO
{
    $dsn = "mysql:host={$config['db_host']};dbname={$config['db_name']};charset=utf8mb4";
    return new PDO($dsn, $config['db_user'], $config['db_pass']);
}
PHP
cat > core/config/config.php.dist <<'PHP'
<?php
// Copiar como config.php y completar en cada entorno. config.php NO se versiona.
return [
    'db_host' => 'localhost',
    'db_name' => 'producto',
    'db_user' => 'producto',
    'db_pass' => 'CAMBIAR',
];
PHP
cat > core/composer.json <<'JSON'
{
    "name": "empresa/producto",
    "require": {
        "php": ">=8.1",
        "monolog/monolog": "^3.0"
    }
}
JSON
svn add -q core/index.php core/lib core/config core/composer.json core/cache core/uploads
ci jgarcia "Primera versión del producto estándar"

# r3: exclusiones (svn:ignore) en varios niveles
svn propset -q svn:ignore 'vendor' core
svn propset -q svn:ignore 'config.php' core/config
svn propset -q svn:ignore '*' core/cache
ci jgarcia "Ignorar vendor, config.php y la caché"

# r4: primera personalización (cliente A)
mkdir -p custom/cliente-a/modulos
cat > custom/cliente-a/modulos/factura.php <<'PHP'
<?php
// Personalización cliente A: formato de factura
function factura_numero(int $n): string
{
    return 'A-' . str_pad((string) $n, 6, '0', STR_PAD_LEFT);
}
PHP
svn add -q custom/cliente-a
ci mlopez "Cliente A: numeración de facturas"

# r5: recursos frontend y un binario
mkdir -p core/assets
echo 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==' \
  | base64 -d > core/assets/logo.png
cat > core/assets/app.js <<'JS'
$(function () {
    $('#version').text('1.0.0');
});
JS
svn add -q core/assets
ci psanchez "Recursos frontend: logo y script inicial"

# r6: ERROR HUMANO - credencial de producción en el código
cat > core/lib/db.php <<'PHP'
<?php
// Conexión a MariaDB. Las credenciales se leen de config/config.php (no versionado)
function db_connect(array $config): PDO
{
    $dsn = "mysql:host={$config['db_host']};dbname={$config['db_name']};charset=utf8mb4";
    // TODO quitar: prueba rápida contra producción
    $pass = 'Pr0duccion!2024';
    return new PDO($dsn, $config['db_user'], $pass);
}
PHP
ci mlopez "Ajuste rápido de la conexión a BD"

# r7: se retira la credencial (pero sigue en el histórico)
cat > core/lib/db.php <<'PHP'
<?php
// Conexión a MariaDB. Las credenciales se leen de config/config.php (no versionado)
function db_connect(array $config): PDO
{
    $dsn = "mysql:host={$config['db_host']};dbname={$config['db_name']};charset=utf8mb4";
    return new PDO($dsn, $config['db_user'], $config['db_pass']);
}
PHP
ci jgarcia "Revertir credencial: volver a leerla de config.php"

# r8: segunda personalización (cliente B)
mkdir -p custom/cliente-b/modulos
cat > custom/cliente-b/modulos/informe.php <<'PHP'
<?php
// Personalización cliente B: informe mensual
function informe_titulo(string $mes): string
{
    return "Informe de actividad - $mes";
}
PHP
svn add -q custom/cliente-b
ci psanchez "Cliente B: informe mensual"

# r9: una revisión que toca core y custom a la vez
cat >> core/lib/db.php <<'PHP'

function redondear_importe(float $importe): float
{
    return round($importe, 2);
}
PHP
cat >> custom/cliente-a/modulos/factura.php <<'PHP'

function factura_total(float $base, float $iva): float
{
    return redondear_importe($base * (1 + $iva));
}
PHP
ci mlopez "Redondeo de importes en core, usado por la factura del cliente A"

# r10: etiqueta de versión
svn copy -q --username jgarcia -m "Etiqueta versión 1.0" "$URL/trunk" "$URL/tags/v1.0"

# r11: el desarrollo continúa en trunk
svn update -q
sed -i "s/define('APP_VERSION', '1.0.0');/define('APP_VERSION', '1.1.0-dev');/" core/index.php
ci jgarcia "Inicio del desarrollo de la versión 1.1"

# r12: revisión SIN autor (proceso automático antiguo)
mkdir -p custom/cliente-b/lang
printf 'titulo = "Informe de actividad"\nmes = "Mes"\n' > custom/cliente-b/lang/es.ini
svn add -q custom/cliente-b/lang
ci importador "Importación automática de traducciones"

# r13: primera prueba de la cuenta técnica del puente
mkdir -p core/docs
printf 'Este repositorio se sincroniza con GitLab mediante git svn.\nNo reescribir el histórico de main.\n' > core/docs/PUENTE.txt
svn add -q core/docs
ci svc-puente "Prueba inicial de sincronización del puente SVN-GitLab"

cd /
rm -rf "$WC"

# Autores y fechas realistas (se fijan offline con svnadmin)
fechas=(
  "1:admin:2025-01-13T08:30:00.000000Z"
  "2:jgarcia:2025-01-13T10:05:00.000000Z"
  "3:jgarcia:2025-01-14T09:12:00.000000Z"
  "4:mlopez:2025-02-03T11:40:00.000000Z"
  "5:psanchez:2025-02-20T16:22:00.000000Z"
  "6:mlopez:2025-03-07T18:55:00.000000Z"
  "7:jgarcia:2025-03-10T08:47:00.000000Z"
  "8:psanchez:2025-04-15T12:31:00.000000Z"
  "9:mlopez:2025-05-22T10:18:00.000000Z"
  "10:jgarcia:2025-06-30T17:00:00.000000Z"
  "11:jgarcia:2025-07-01T09:03:00.000000Z"
  "12::2025-09-02T03:00:00.000000Z"
  "13:svc-puente:2025-11-18T07:45:00.000000Z"
)
tmp="$(mktemp)"
for entrada in "${fechas[@]}"; do
  IFS=: read -r rev autor resto <<<"$entrada"
  fecha="${entrada#*:*:}"
  printf '%s' "$fecha" > "$tmp"
  svnadmin setrevprop "$REPO" -r "$rev" svn:date "$tmp"
  if [ -n "$autor" ]; then
    printf '%s' "$autor" > "$tmp"
    svnadmin setrevprop "$REPO" -r "$rev" svn:author "$tmp"
  else
    svnadmin delrevprop "$REPO" -r "$rev" svn:author
  fi
done
rm -f "$tmp"
