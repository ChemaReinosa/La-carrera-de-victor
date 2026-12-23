# Rosana, mi amor, voy a por ti

Juego HTML de ChemaJuveGames: salir de La Cerve y llegar a Rosana esquivando obstáculos, con modos IDA y VUELTA y minijuego de evacuación.

## Jugar

Abre `index.html` en el navegador o entra en la página de GitHub Pages del repositorio: https://chemareinosa.github.io/La-carrera-de-victor/

## Récords

El ranking online ya está activo con Supabase: al guardar una partida (IDA, VUELTA o Evacuación) el récord se envía a la tabla `records` y la pantalla de récords muestra la clasificación de todos los jugadores. Los récords también se siguen guardando en el navegador (localStorage), y si no hay conexión el juego muestra el ranking local. El esquema de la tabla y sus reglas de seguridad (lectura e inserción públicas, sin modificar ni borrar) están en `supabase/schema.sql`.
