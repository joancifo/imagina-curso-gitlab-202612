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
