# Quick Games

Plugin para Quick Actions de Serpantinum (SDK 1).

- **Buscaminas** — Fácil 8 × 8 con 10 minas, Normal 16 × 16 con 40 y Difícil 30 × 16 con 99. La primera casilla es segura. Usa el clic derecho o el modo bandera para marcar minas. En los tableros grandes puedes arrastrar para recorrerlos.
- **Snake** — Flechas, WASD y botones de dirección. Cada manzana suma 4 puntos. Guarda el récord.
- **Tres en raya** — Tú juegas con X y la CPU con O. La CPU espera 1,2 segundos antes de jugar. El panel indica a quién le toca. La X es roja y la O azul. Elige Fácil (jugadas al azar), Normal (intenta ganar o bloquear) o Imposible (estrategia óptima).
- **Memoria** — Elige Fácil (4 parejas), Normal (8) o Difícil (12) y pulsa Iniciar.

Idiomas disponibles según el idioma de Serpantinum: español, inglés, alemán, francés, portugués, ruso y polaco. Si el idioma no está disponible, se usa inglés automáticamente.

Buscaminas amplía el panel en Normal y Difícil. Si la pantalla es pequeña, puedes arrastrar el tablero.

Autor: Dantyro.

## Desarrollo local

Clona el repositorio y entra en su carpeta antes de ejecutar los comandos.

```bash
git clone https://github.com/Dantyro/serpantinum-quick-games.git
cd serpantinum-quick-games
serpantinum plugin validate .
serpantinum plugin link .
```

Si ya tienes el repositorio descargado, entra en su carpeta y ejecuta los dos comandos de Serpantinum.

Para desvincularlo usa `serpantinum plugin unlink local.quick-games`.
El enlace carga los archivos desde esta carpeta. No la muevas mientras esté enlazada.
