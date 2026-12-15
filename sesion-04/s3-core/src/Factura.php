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
