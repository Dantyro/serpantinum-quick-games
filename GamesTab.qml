import QtQuick
import qs.sdk
import "GameLogic.js" as Logic

QuickActionTab {
    id: root
    property real preferredWidth: plugin.s(370)
    property real preferredExtraLength: plugin.s(480)
    property var interceptedShortcuts: game === 1 && running ? ["Up", "Down", "Left", "Right"] : []
    property int game: 0
    readonly property var names: ["Buscaminas", "Snake", "Tres en raya", "Memoria"]
    readonly property color ink: plugin.theme.text
    readonly property color surface: plugin.theme.surface0
    readonly property color accent: plugin.theme.mauve
    property string message: ""
    property int mineMode: 0
    readonly property var mineModes: [
        {label: "Fácil", w: 8, h: 8, count: 10},
        {label: "Normal", w: 16, h: 16, count: 40},
        {label: "Difícil", w: 30, h: 16, count: 99}
    ]
    readonly property int mineW: mineModes[mineMode].w
    readonly property int mineH: mineModes[mineMode].h
    readonly property int mineCount: mineModes[mineMode].count
    property int memoryMode: 0
    readonly property var memoryPairs: [4, 8, 12]
    property bool memoryStarted: false
    property bool cpuPending: false
    property bool flagMode: false
    property var mines: []
    property bool planted: false
    property bool ended: false
    property var snake: []
    property int direction: 1
    property int nextDirection: 1
    property bool queued: false
    property int food: -1
    property int score: 0
    property int best: 0
    property bool running: false
    property var tic: []
    property var cards: []
    property var matched: []
    property var flipped: []
    property int pairs: 0
    property int turns: 0

    function reset() {
        running = false;
        flipTimer.stop();
        cpuTimer.stop();
        cpuPending = false;
        memoryStarted = false;
        ended = false;
        message = "";
        flagMode = false;
        if (game === 0) {
            planted = false;
            mineView.contentX = 0; mineView.contentY = 0;
            mines = Array.from({length: mineW * mineH}, function() { return {mine:false, near:0, open:false, flag:false}; });
            message = "Abre una casilla para empezar";
        } else if (game === 1) {
            snake = [101, 100, 99];
            direction = 1; nextDirection = 1; queued = false;
            food = Logic.foodAt(snake, 16, 12);
            score = 0;
            message = "Pulsa Iniciar para jugar";
        } else if (game === 2) {
            tic = Array(9).fill("");
            message = "Tu turno · X";
        } else {
            cards = [];
            matched = []; flipped = []; pairs = 0; turns = 0;
            message = "Elige la dificultad y pulsa Iniciar";
        }
    }
    function startMemory() {
        var symbols = ["●", "◆", "★", "▲", "■", "♥", "☀", "☾", "✿", "✚", "⬟", "♫"];
        var deck = [];
        for (var i = 0; i < memoryPairs[memoryMode]; ++i) deck.push(symbols[i], symbols[i]);
        cards = Logic.shuffled(deck);
        matched = []; flipped = []; pairs = 0; turns = 0;
        memoryStarted = true;
        message = "Parejas: 0/" + memoryPairs[memoryMode];
    }
    function selectMode(n) {
        if (game === 0 && mineMode !== n) {
            mineMode = n; reset(); mineView.contentX = 0; mineView.contentY = 0;
        } else if (game === 3 && memoryMode !== n) {
            memoryMode = n; reset();
        }
    }
    function selectGame(n) {
        if (game === n) return;
        game = n;
        reset();
    }
    function mineClick(i, right) {
        if (ended) return;
        var a = mines.map(function(c) { return {mine:c.mine, near:c.near, open:c.open, flag:c.flag}; });
        if (right || flagMode) {
            if (!a[i].open) a[i].flag = !a[i].flag;
        } else {
            if (a[i].flag || a[i].open) return;
            if (!planted) {
                var previous = a;
                a = Logic.mineField(mineW, mineH, mineCount, i);
                for (var f = 0; f < a.length; ++f) a[f].flag = previous[f].flag;
                planted = true;
            }
            if (a[i].mine) {
                ended = true;
                for (var k = 0; k < a.length; ++k) if (a[k].mine) a[k].open = true;
                message = "¡Mina! Fin de la partida";
            } else {
                Logic.reveal(a, i, mineW, mineH);
                if (a.filter(function(c) { return !c.mine && c.open; }).length === mineW * mineH - mineCount) {
                    ended = true; message = "¡Tablero completado!";
                } else message = "Minas restantes: " + (mineCount - a.filter(function(c) { return c.flag; }).length);
            }
        }
        mines = a;
    }
    function steer(d) {
        if (queued || (d + 2) % 4 === direction) return;
        nextDirection = d; queued = true;
    }
    function stepSnake() {
        direction = nextDirection; queued = false;
        var head = snake[0], x = head % 16, y = Math.floor(head / 16);
        if (direction === 0) y--;
        if (direction === 1) x++;
        if (direction === 2) y++;
        if (direction === 3) x--;
        var n = y * 16 + x, eating = n === food;
        var body = eating ? snake.slice() : snake.slice(0, -1);
        if (x < 0 || x >= 16 || y < 0 || y >= 12 || body.indexOf(n) >= 0) {
            running = false; ended = true; message = "Fin de partida"; return;
        }
        body.unshift(n); snake = body;
        if (eating) {
            score++;
            if (score > best) {
                best = score;
                plugin.setSetting("snakeBest", best);
            }
            food = Logic.foodAt(snake, 16, 12);
            if (food < 0) { running = false; ended = true; message = "¡Tablero completo!"; }
        }
    }
    function toggleSnake() {
        if (ended) reset();
        running = !running;
        message = running ? "Usa flechas o WASD" : "En pausa";
        forceActiveFocus();
    }
    function ticClick(i) {
        if (ended || cpuPending || tic[i]) return;
        var a = tic.slice(); a[i] = "X"; tic = a;
        var w = Logic.winner(a);
        if (w) { finishTic(w); return; }
        cpuPending = true;
        message = "Turno de la CPU · O";
    }
    function cpuPlay() {
        if (game !== 2 || !cpuPending || ended) return;
        var a = tic.slice(), j = Logic.botMove(a);
        if (j >= 0) a[j] = "O";
        tic = a; cpuPending = false;
        var w = Logic.winner(a);
        if (w) finishTic(w);
        else message = "Tu turno · X";
    }
    function finishTic(w) {
        ended = true; cpuPending = false;
        message = w === "draw" ? "Empate" : w === "X" ? "¡Ganaste!" : "Ganó la CPU";
    }
    function cardClick(i) {
        if (!memoryStarted || flipped.length >= 2 || flipped.indexOf(i) >= 0 || matched.indexOf(i) >= 0) return;
        flipped = flipped.concat([i]);
        if (flipped.length === 2) { turns++; flipTimer.start(); }
    }
    Component.onCompleted: {
        best = plugin.setting("snakeBest", 0);
        reset();
    }
    onActiveChanged: {
        if (!active && running) { running = false; message = "En pausa"; }
    }
    Timer {
        interval: 145
        repeat: true
        running: root.active && root.game === 1 && root.running
        onTriggered: root.stepSnake()
    }
    Timer {
        id: cpuTimer
        interval: 1200
        running: root.active && root.game === 2 && root.cpuPending
        onTriggered: root.cpuPlay()
    }
    Timer {
        id: flipTimer
        interval: 700
        onTriggered: {
            if (root.flipped.length === 2 && root.cards[root.flipped[0]] === root.cards[root.flipped[1]]) {
                root.matched = root.matched.concat(root.flipped);
                root.pairs++;
            }
            root.flipped = [];
            root.message = root.pairs === root.memoryPairs[root.memoryMode] ? "¡Completado en " + root.turns + " turnos!" : "Parejas: " + root.pairs + "/" + root.memoryPairs[root.memoryMode] + " · Turnos: " + root.turns;
        }
    }
    focus: true
    Keys.onPressed: function(event) {
        if (game !== 1 || !running || !active) return;
        var k = event.key, d = -1;
        if (k === Qt.Key_Up || k === Qt.Key_W) d = 0;
        if (k === Qt.Key_Right || k === Qt.Key_D) d = 1;
        if (k === Qt.Key_Down || k === Qt.Key_S) d = 2;
        if (k === Qt.Key_Left || k === Qt.Key_A) d = 3;
        if (d >= 0) { steer(d); event.accepted = true; }
    }

    Column {
        id: content
        anchors.fill: parent
        anchors.margins: plugin.s(12)
        spacing: plugin.s(9)
        PluginText {
            id: titleLabel
            text: "Juegos"
            font.pixelSize: plugin.s(22)
            font.bold: true
        }
        Grid {
            id: tabs
            width: parent.width
            columns: 2
            spacing: plugin.s(5)
            Repeater {
                model: root.names
                PluginButton {
                    required property int index
                    required property string modelData
                    width: (tabs.width - tabs.spacing) / 2
                    text: modelData
                    accentColor: root.game === index ? root.accent : root.surface
                    textColor: root.game === index ? plugin.theme.crust : root.ink
                    onClicked: root.selectGame(index)
                }
            }
        }
        PluginText {
            id: statusLabel
            width: parent.width
            text: root.message
            wrapMode: Text.WordWrap
            font.pixelSize: plugin.s(13)
        }
        Column {
            id: modePicker
            width: parent.width
            visible: root.game === 0 || root.game === 3
            spacing: plugin.s(4)
            Row {
                id: modeRow
                spacing: plugin.s(5)
                Repeater {
                    model: ["Fácil", "Normal", "Difícil"]
                    PluginButton {
                        required property int index
                        required property string modelData
                        width: (modeRow.parent.width - 2 * modeRow.spacing) / 3
                        text: modelData
                        accentColor: (root.game === 0 ? root.mineMode : root.memoryMode) === index ? root.accent : root.surface
                        textColor: (root.game === 0 ? root.mineMode : root.memoryMode) === index ? plugin.theme.crust : root.ink
                        onClicked: root.selectMode(index)
                    }
                }
            }
            PluginText {
                visible: root.game === 0
                text: root.mineW + " × " + root.mineH + " · " + root.mineCount + " minas"
                font.pixelSize: plugin.s(11)
            }
        }
        Row {
            id: turnIndicator
            visible: root.game === 2
            spacing: plugin.s(6)
            Repeater {
                model: ["X · Tú", "O · CPU"]
                Rectangle {
                    required property int index
                    required property string modelData
                    property bool selected: !root.ended && (root.cpuPending ? index === 1 : index === 0)
                    width: plugin.s(100)
                    height: plugin.s(30)
                    radius: plugin.s(8)
                    color: selected ? root.accent : root.surface
                    PluginText {
                        anchors.centerIn: parent
                        text: parent.modelData
                        color: parent.selected ? plugin.theme.crust : root.ink
                        font.bold: parent.selected
                        font.pixelSize: plugin.s(13)
                    }
                }
            }
        }
        Item {
            id: boardArea
            width: parent.width
            visible: root.game !== 3 || root.memoryStarted
            height: visible ? Math.max(plugin.s(65), root.height - content.anchors.margins * 2 - titleSpace() - controls.height - content.spacing * 5) : 0
            function titleSpace() {
                return titleLabel.height + tabs.height + statusLabel.height + (modePicker.visible ? modePicker.height : 0) + (turnIndicator.visible ? turnIndicator.height : 0);
            }
            clip: true
            Flickable {
                id: mineView
                anchors.fill: parent
                clip: true
                interactive: root.game === 0 && root.mineMode > 0
                contentWidth: Math.max(width, board.width)
                contentHeight: Math.max(height, board.height)
                boundsBehavior: Flickable.StopAtBounds
            Grid {
                id: board
                x: Math.max(0, (mineView.width - width) / 2)
                y: Math.max(0, (mineView.height - height) / 2)
                property int cols: root.game === 0 ? root.mineW : root.game === 1 ? 16 : root.game === 2 ? 3 : root.memoryMode === 0 ? 4 : root.memoryMode === 1 ? 4 : 6
                property int rows: root.game === 0 ? root.mineH : root.game === 1 ? 12 : root.game === 2 ? 3 : Math.ceil(root.memoryPairs[root.memoryMode] * 2 / cols)
                property real gap: root.game === 1 || (root.game === 0 && root.mineMode > 0) ? 1 : plugin.s(3)
                property real cell: root.game === 0 && root.mineMode > 0 ? Math.max(plugin.s(22), Math.min((boardArea.width - gap * (cols - 1)) / cols, (boardArea.height - gap * (rows - 1)) / rows)) : Math.max(1, Math.min((boardArea.width - gap * (cols - 1)) / cols, (boardArea.height - gap * (rows - 1)) / rows))
                columns: cols
                spacing: gap
                Repeater {
                    model: board.cols * board.rows
                    Rectangle {
                        id: tile
                        required property int index
                        property var mine: root.game === 0 ? root.mines[index] : null
                        property bool isSnake: root.game === 1 && root.snake.indexOf(index) >= 0
                        property bool isFood: root.game === 1 && root.food === index
                        property bool visibleCard: root.game === 3 && (root.flipped.indexOf(index) >= 0 || root.matched.indexOf(index) >= 0)
                        width: board.cell
                        height: board.cell
                        radius: root.game === 1 ? 2 : plugin.s(5)
                        color: {
                            if (root.game === 0 && mine) {
                                if (mine.open && mine.mine) return "#e05d70";
                                if (mine.open) return plugin.theme.surface1;
                                return root.surface;
                            }
                            if (root.game === 1) return isSnake ? (root.snake[0] === index ? "#a6da95" : "#62a877") : isFood ? "#e05d70" : root.surface;
                            if (root.game === 3 && root.matched.indexOf(index) >= 0) return "#49795e";
                            return visibleCard ? root.accent : root.surface;
                        }
                        PluginText {
                            anchors.centerIn: parent
                            text: {
                                if (root.game === 0 && tile.mine) {
                                    var c = tile.mine;
                                    return c.open ? (c.mine ? "✹" : c.near ? String(c.near) : "") : c.flag ? "⚑" : "";
                                }
                                if (root.game === 2) return root.tic[tile.index] || "";
                                if (root.game === 3) return tile.visibleCard ? root.cards[tile.index] || "" : "?";
                                return "";
                            }
                            color: root.game === 0 && tile.mine && tile.mine.open && tile.mine.near > 0 && !tile.mine.mine ? ["", "#8ab4f8", "#8bcf9b", "#ef8585", "#b39af8", "#e7a275", "#72c9c5", "#eeeeee", "#cccccc"][tile.mine.near] : root.ink
                            font.pixelSize: root.game === 2 ? tile.height * 0.55 : root.game === 3 ? tile.height * 0.4 : tile.height * 0.58
                            font.bold: true
                        }
                        MouseArea {
                            anchors.fill: parent
                            enabled: root.game !== 1
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            cursorShape: Qt.PointingHandCursor
                            onClicked: function(mouse) {
                                if (root.game === 0) root.mineClick(tile.index, mouse.button === Qt.RightButton);
                                else if (mouse.button === Qt.LeftButton && root.game === 2) root.ticClick(tile.index);
                                else if (mouse.button === Qt.LeftButton && root.game === 3) root.cardClick(tile.index);
                            }
                        }
                    }
                }
            }
            }
        }
        Column {
            id: controls
            width: parent.width
            spacing: plugin.s(6)
            Row {
                visible: root.game === 0
                spacing: plugin.s(6)
                PluginButton {
                    text: root.flagMode ? "Modo bandera: sí" : "Modo bandera: no"
                    onClicked: root.flagMode = !root.flagMode
                }
            }
            Row {
                visible: root.game === 1
                spacing: plugin.s(6)
                PluginText {
                    text: "Puntos " + root.score + " · Récord " + root.best
                    anchors.verticalCenter: parent.verticalCenter
                    font.pixelSize: plugin.s(13)
                }
            }
            Row {
                visible: root.game === 1
                spacing: plugin.s(5)
                Repeater {
                    model: [3,0,2,1]
                    PluginButton {
                        required property int modelData
                        text: ["↑","→","↓","←"][modelData]
                        onClicked: { if (root.running) { root.steer(modelData); root.forceActiveFocus(); } }
                    }
                }
            }
            Row {
                spacing: plugin.s(6)
                PluginButton {
                    visible: root.game === 1
                    text: root.running ? "Pausa" : root.ended ? "Iniciar" : "Iniciar / continuar"
                    onClicked: root.toggleSnake()
                }
                PluginButton {
                    visible: root.game === 3 && !root.memoryStarted
                    text: "Iniciar"
                    onClicked: root.startMemory()
                }
                PluginButton {
                    text: "Reiniciar"
                    onClicked: root.reset()
                }
            }
            PluginText {
                visible: root.game === 0
                text: root.mineMode > 0 ? "Arrastra para recorrer · Clic derecho para marcar" : "Clic derecho para marcar minas"
                font.pixelSize: plugin.s(11)
            }
        }
    }
}
