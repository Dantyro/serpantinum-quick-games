# Quick Games

Four games for Serpantinum Quick Actions, created by Dantyro. The panel adapts to the edge where Quick Actions opens.

- **Minesweeper** — Easy 8 × 8 with 10 mines, Normal 16 × 16 with 40, and Hard 30 × 16 with 99. The first cell is safe. Right-click or use flag mode to mark mines. Drag to pan larger boards. When Quick Actions opens from the top or bottom, the panel uses the horizontal screen space and the larger boards rotate into a landscape layout.
- **Snake** — Use arrow keys, WASD, or the direction buttons. Each apple earns 4 points. Your best score is saved.
- **Tic-tac-toe** — Play as X against the CPU. Choose Easy, Normal, or Impossible. The CPU waits 1.2 seconds before moving.
- **Memory** — Choose 4, 8, or 12 pairs and press Start.

The plugin supports English, Spanish, German, French, Portuguese, Russian, and Polish. Unsupported languages fall back to English.

## Update 1.5.1

- When opened from the top or bottom edge, the panel expands to nearly the full screen width and height, like the built-in calculator.
- Minesweeper uses a landscape board on horizontal edges, with responsive cells for smaller screens.
- Minefield generation uses lookup masks to reduce repeated scans and allocations.

## Update 1.5.0

- Quick Actions uses a wide layout when opened from the top or bottom edge, with responsive sizing for the screen.
- Minesweeper boards use a landscape arrangement on horizontal edges.
- Minesweeper field generation uses lookup masks to reduce repeated scans and allocations, and horizontal layouts fit smaller screens better.

## Local development

Clone the repository and link the plugin from its directory.

```bash
git clone https://github.com/Dantyro/serpantinum-quick-games.git
cd serpantinum-quick-games
serpantinum plugin validate .
serpantinum plugin link .
```

To remove the development link, run `serpantinum plugin unlink dantyro.quick-games`. The source directory remains in place.

## Upgrading from a local link

Versions before 1.4.0 used `local.quick-games`. Unlink that ID before installing or linking 1.4.0. The new ID uses a separate settings directory, so previously saved scores may need to be copied manually.

## License

MIT. See LICENSE.
