<?php

use Illuminate\Support\Facades\Route;

/*
 * Comprobación de salud. Además de "status", devuelve qué instancia respondió:
 * - instancia: valor de APP_INSTANCIA, distinto en cada contenedor.
 * - host: nombre del equipo; dentro de Docker es el id corto del contenedor.
 */
Route::get('/health', function () {
    return response()->json([
        'status' => 'ok',
        'instancia' => config('app.instancia'),
        'host' => gethostname(),
        'php' => PHP_VERSION,
        'hora' => now()->toIso8601String(),
    ]);
});
