# Larpeiras!

Puzzle de hormigas larpeiras: te comes el pixel art color a color.
12 colecciones × 100 niveles. En gallego, catalán, euskera y castellano. *by ancho*

## Archivos

| Archivo | Para qué sirve |
|---|---|
| `index.html` | El juego entero (un único archivo). |
| `ranking.html` | Ranking para incrustar en cagando. Parámetros: `lang` (gl, ca, eu, es), `n` (cuántos, 1-50) y `p` (colección). |
| `larpeiras.png` | Icono cuadrado 512×512 (para cagando y para compartir). |
| `icon-192.png`, `icon-512.png`, `apple-touch-icon.png`, `manifest.webmanifest`, `sw.js` | Para que se pueda instalar en el móvil y funcione sin conexión. |
| `vercel.json` | Evita que se quede cacheada una versión vieja. |

## Supabase (proyecto `xogos`)

Ya está configurado:

- tabla `larp_ranking` (prefijo `larp_`): nombre, puntos, niveles y niveles por colección;
- función `larp_gardar`: es lo único que puede escribir y valida los datos;
- la lectura es pública, pero no se ve el identificador interno de cada jugador.

Puntos: Fácil = 1, Normal = 2, Difícil = 3 (máximo 2.700).

Ids de colección para `p`: pratos, galicia, museo, bandeiras, mapas, paisaxes, mar, cidades, azulexos, cosmos, monstros, vidreiras.

## Larpeiros (comedores)

Además de la hormiga, cada colección desbloquea un comedor al completar 25 niveles: Larpán, lamprea, goma de borrar, grapadora, peto porquiño, hámster, piraña, gancho de feria, castañuelas, robot aspirador, dientes de cuerda y planta carnívora. Son solo estéticos (no cambian las reglas).
