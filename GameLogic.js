function shuffled(items) {
    var a = items.slice();
    for (var i = a.length - 1; i > 0; --i) {
        var j = Math.floor(Math.random() * (i + 1));
        var t = a[i]; a[i] = a[j]; a[j] = t;
    }
    return a;
}
function neighbors(i, w, h) {
    var out = [], x = i % w, y = Math.floor(i / w);
    for (var dy = -1; dy <= 1; ++dy)
        for (var dx = -1; dx <= 1; ++dx)
            if ((dx || dy) && x + dx >= 0 && x + dx < w && y + dy >= 0 && y + dy < h)
                out.push((y + dy) * w + x + dx);
    return out;
}
function mineField(w, h, count, first) {
    var safe = [first].concat(neighbors(first, w, h));
    var candidates = [];
    for (var i = 0; i < w * h; ++i) if (safe.indexOf(i) < 0) candidates.push(i);
    var mines = shuffled(candidates).slice(0, count);
    var cells = [];
    for (var k = 0; k < w * h; ++k) {
        var near = neighbors(k, w, h).filter(function(n) { return mines.indexOf(n) >= 0; }).length;
        cells.push({ mine: mines.indexOf(k) >= 0, near: near, open: false, flag: false });
    }
    return cells;
}
function reveal(cells, start, w, h) {
    var queue = [start];
    while (queue.length) {
        var i = queue.pop(), c = cells[i];
        if (c.open || c.flag || c.mine) continue;
        c.open = true;
        if (c.near === 0) queue = queue.concat(neighbors(i, w, h));
    }
}
function winner(board) {
    var lines = [[0,1,2],[3,4,5],[6,7,8],[0,3,6],[1,4,7],[2,5,8],[0,4,8],[2,4,6]];
    for (var i = 0; i < lines.length; ++i) {
        var l = lines[i];
        if (board[l[0]] && board[l[0]] === board[l[1]] && board[l[1]] === board[l[2]]) return board[l[0]];
    }
    return board.indexOf("") < 0 ? "draw" : "";
}
function botMove(board) {
    var free = [];
    for (var i = 0; i < 9; ++i) if (!board[i]) free.push(i);
    for (var p = 0; p < 2; ++p) {
        for (var j = 0; j < free.length; ++j) {
            var b = board.slice(); b[free[j]] = p === 0 ? "O" : "X";
            if (winner(b) === b[free[j]]) return free[j];
        }
    }
    if (free.indexOf(4) >= 0) return 4;
    return free.length ? shuffled(free)[0] : -1;
}
function foodAt(body, w, h) {
    var free = [];
    for (var i = 0; i < w * h; ++i) if (body.indexOf(i) < 0) free.push(i);
    return free.length ? free[Math.floor(Math.random() * free.length)] : -1;
}

// English fallback for languages or keys without a translation.
var english = {
  "games": "Games",
  "mines": "Minesweeper",
  "snake": "Snake",
  "tic": "Tic-tac-toe",
  "memory": "Memory",
  "easy": "Easy",
  "normal": "Normal",
  "hard": "Hard",
  "openFirst": "Open a cell to start",
  "startSnake": "Press Start to play",
  "paused": "Paused",
  "snakeKeys": "Use arrows or WASD",
  "gameOver": "Game over",
  "fullBoard": "Board completed!",
  "yourTurn": "Your turn · X",
  "cpuTurn": "CPU's turn · O",
  "draw": "Draw",
  "youWin": "You win!",
  "cpuWin": "CPU wins",
  "chooseMemory": "Choose a difficulty and press Start",
  "pairs": "Pairs: 0/%1",
  "progress": "Pairs: %1/%2 · Turns: %3",
  "complete": "Completed in %1 turns!",
  "points": "Score %1",
  "best": "Best %1",
  "flagOn": "Flag mode: on",
  "flagOff": "Flag mode: off",
  "start": "Start",
  "resume": "Start / continue",
  "pause": "Pause",
  "restart": "Restart",
  "dragFlag": "Drag to pan · Right-click to flag",
  "rightFlag": "Right-click to flag mines",
  "mineCount": "Mines remaining: %1"
};
