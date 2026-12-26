# Quick Games

Four games for Serpantinum Quick Actions, created by Dantyro.

- **Minesweeper** — Easy 8 × 8 with 10 mines, Normal 16 × 16 with 40, and Hard 30 × 16 with 99. The first cell is safe. Right-click or use flag mode to mark mines. Drag to pan larger boards.
- **Snake** — Use arrow keys, WASD, or the direction buttons. Each apple earns 4 points. Your best score is saved.
- **Tic-tac-toe** — Play as X against the CPU. Choose Easy, Normal, or Impossible. The CPU waits 1.2 seconds before moving.
- **Memory** — Choose 4, 8, or 12 pairs and press Start.

The plugin supports English, Spanish, German, French, Portuguese, Russian, and Polish. Unsupported languages fall back to English.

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
