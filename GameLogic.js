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
    var total = w * h;
    var safe = Array(total).fill(false);
    safe[first] = true;
    neighbors(first, w, h).forEach(function(i) { safe[i] = true; });
    var candidates = [];
    for (var i = 0; i < total; ++i) if (!safe[i]) candidates.push(i);
    var mineMask = Array(total).fill(false);
    shuffled(candidates).slice(0, count).forEach(function(i) { mineMask[i] = true; });
    var cells = [];
    for (var k = 0; k < total; ++k) {
        var around = neighbors(k, w, h), near = 0;
        for (var j = 0; j < around.length; ++j) if (mineMask[around[j]]) near++;
        cells.push({ mine: mineMask[k], near: near, open: false, flag: false });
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
function availableMoves(board) {
    var free = [];
    for (var i = 0; i < 9; ++i) if (!board[i]) free.push(i);
    return free;
}
function minimax(board, maximizing, depth, alpha, beta) {
    if (alpha === undefined) alpha = -Infinity;
    if (beta === undefined) beta = Infinity;
    var result = winner(board);
    if (result === "O") return 10 - depth;
    if (result === "X") return depth - 10;
    if (result === "draw") return 0;
    var free = availableMoves(board), best = maximizing ? -Infinity : Infinity;
    for (var i = 0; i < free.length; ++i) {
        var next = board.slice();
        next[free[i]] = maximizing ? "O" : "X";
        var value = minimax(next, !maximizing, depth + 1, alpha, beta);
        best = maximizing ? Math.max(best, value) : Math.min(best, value);
        if (maximizing) alpha = Math.max(alpha, best);
        else beta = Math.min(beta, best);
        if (beta <= alpha) break;
    }
    return best;
}
function botMove(board, difficulty) {
    var free = availableMoves(board);
    if (!free.length) return -1;
    if (difficulty === 0) return shuffled(free)[0];
    if (difficulty === 2) {
        // The centre or a corner is optimal on the CPU's first reply.
        if (free.length === 8 && board.indexOf("X") >= 0 && board.indexOf("O") < 0) {
            if (!board[4]) return 4;
            return shuffled([0, 2, 6, 8])[0];
        }
        var best = -Infinity, choices = [];
        for (var n = 0; n < free.length; ++n) {
            var next = board.slice(); next[free[n]] = "O";
            var score = minimax(next, false, 0);
            if (score > best) { best = score; choices = [free[n]]; }
            else if (score === best) choices.push(free[n]);
        }
        return shuffled(choices)[0];
    }
    for (var p = 0; p < 2; ++p) {
        for (var j = 0; j < free.length; ++j) {
            var b = board.slice(); b[free[j]] = p === 0 ? "O" : "X";
            if (winner(b) === b[free[j]]) return free[j];
        }
    }
    if (free.indexOf(4) >= 0) return 4;
    return shuffled(free)[0];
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
  "mineCount": "Mines remaining: %1",
  "mineUnits": "mines",
  "impossible": "Impossible"
};
