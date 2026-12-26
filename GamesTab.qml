import QtQuick
import qs.sdk
import "GameLogic.js" as Logic

QuickActionTab {
    id: root
    property real preferredWidth: plugin.s(game === 0 && mineMode > 0 ? (mineMode === 1 ? 520 : 760) : 370)
    property real preferredExtraLength: plugin.s(game === 0 && mineMode > 0 ? (mineMode === 1 ? 640 : 680) : 480)
    property var interceptedShortcuts: game === 1 && running ? ["Up", "Down", "Left", "Right"] : []
    property int game: 0
    readonly property var names: [tr("mines"), tr("snake"), tr("tic"), tr("memory")]
    readonly property var difficultyNames: [tr("easy"), tr("normal"), tr("hard")]
    readonly property color ink: plugin.theme.text
    readonly property color surface: plugin.theme.surface0
    readonly property color accent: plugin.theme.mauve
    property string messageKey: ""
    property var messageArgs: []
    readonly property string message: tr(messageKey, messageArgs)
    function tr(key, args) {
        if (!key) return "";
        var fallback = Logic.english[key] || key;
        var value = plugin.t(key, fallback);
        if (!value || value === key) value = fallback;
        if (args) for (var i = 0; i < args.length; ++i) value = value.replace("%" + (i + 1), String(args[i]));
        return value;
    }
    function say(key, args) {
        messageKey = key; messageArgs = args || [];
    }
    property int mineMode: 0
    readonly property var mineModes: [
        {label: "Fácil", w: 8, h: 8, count: 10},
        {label: "Normal", w: 16, h: 16, count: 40},
        {label: "Difícil", w: 30, h: 16, count: 99}
    ]
    readonly property int mineW: mineModes[mineMode].w
    readonly property int mineH: mineModes[mineMode].h
    readonly property int mineCount: mineModes[mineMode].count
    property int ticMode: 0
    readonly property var ticDifficultyNames: [tr("easy"), tr("normal"), tr("impossible")]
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
    readonly property int pointsPerApple: 4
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
        say("");
        flagMode = false;
        if (game === 0) {
            planted = false;
            mineView.contentX = 0; mineView.contentY = 0;
            mines = Array.from({length: mineW * mineH}, function() { return {mine:false, near:0, open:false, flag:false}; });
            say("openFirst");
        } else if (game === 1) {
            snake = [101, 100, 99];
            direction = 1; nextDirection = 1; queued = false;
            food = Logic.foodAt(snake, 16, 12);
            score = 0;
            say("startSnake");
        } else if (game === 2) {
            tic = Array(9).fill("");
            say("yourTurn");
        } else {
            cards = [];
            matched = []; flipped = []; pairs = 0; turns = 0;
            say("chooseMemory");
        }
    }
    function startMemory() {
        var symbols = ["●", "◆", "★", "▲", "■", "♥", "☀", "☾", "✿", "✚", "⬟", "♫"];
        var deck = [];
        for (var i = 0; i < memoryPairs[memoryMode]; ++i) deck.push(symbols[i], symbols[i]);
        cards = Logic.shuffled(deck);
        matched = []; flipped = []; pairs = 0; turns = 0;
        memoryStarted = true;
        say("pairs", [memoryPairs[memoryMode]]);
    }
    function selectMode(n) {
        if (game === 0 && mineMode !== n) {
            mineMode = n; reset(); mineView.contentX = 0; mineView.contentY = 0;
        } else if (game === 2 && ticMode !== n) {
            ticMode = n; reset();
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
                say("gameOver");
            } else {
                Logic.reveal(a, i, mineW, mineH);
                if (a.filter(function(c) { return !c.mine && c.open; }).length === mineW * mineH - mineCount) {
                    ended = true; say("fullBoard");
                } else say("mineCount", [mineCount - a.filter(function(c) { return c.flag; }).length]);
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
            running = false; ended = true; say("gameOver"); return;
        }
        body.unshift(n); snake = body;
        if (eating) {
            score += pointsPerApple;
            if (score > best) {
                best = score;
                plugin.setSetting("snakeBestPoints", best);
            }
            food = Logic.foodAt(snake, 16, 12);
            if (food < 0) { running = false; ended = true; say("fullBoard"); }
        }
    }
    function toggleSnake() {
        if (ended) reset();
        running = !running;
        say(running ? "snakeKeys" : "paused");
        forceActiveFocus();
    }
    function ticClick(i) {
        if (ended || cpuPending || tic[i]) return;
        var a = tic.slice(); a[i] = "X"; tic = a;
        var w = Logic.winner(a);
        if (w) { finishTic(w); return; }
        cpuPending = true;
        say("cpuTurn");
    }
    function cpuPlay() {
        if (game !== 2 || !cpuPending || ended) return;
        var a = tic.slice(), j = Logic.botMove(a, ticMode);
        if (j >= 0) a[j] = "O";
        tic = a; cpuPending = false;
        var w = Logic.winner(a);
        if (w) finishTic(w);
        else say("yourTurn");
    }
    function finishTic(w) {
        ended = true; cpuPending = false;
        say(w === "draw" ? "draw" : w === "X" ? "youWin" : "cpuWin");
    }
    function cardClick(i) {
        if (!memoryStarted || flipped.length >= 2 || flipped.indexOf(i) >= 0 || matched.indexOf(i) >= 0) return;
        flipped = flipped.concat([i]);
        if (flipped.length === 2) { turns++; flipTimer.start(); }
    }
    Component.onCompleted: {
        best = plugin.setting("snakeBestPoints", plugin.setting("snakeBest", 0) * pointsPerApple);
        reset();
    }
    onActiveChanged: {
        if (!active && running) { running = false; say("paused"); }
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
            if (root.pairs === root.memoryPairs[root.memoryMode]) root.say("complete", [root.turns]);
            else root.say("progress", [root.pairs, root.memoryPairs[root.memoryMode], root.turns]);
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
            text: root.tr("games")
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
            visible: root.game === 0 || root.game === 2 || root.game === 3
            spacing: plugin.s(4)
            Row {
                id: modeRow
                spacing: plugin.s(5)
                Repeater {
                    model: root.game === 2 ? root.ticDifficultyNames : root.difficultyNames
                    PluginButton {
                        required property int index
                        required property string modelData
                        width: (modeRow.parent.width - 2 * modeRow.spacing) / 3
                        text: modelData
                        accentColor: (root.game === 0 ? root.mineMode : root.game === 2 ? root.ticMode : root.memoryMode) === index ? root.accent : root.surface
                        textColor: (root.game === 0 ? root.mineMode : root.game === 2 ? root.ticMode : root.memoryMode) === index ? plugin.theme.crust : root.ink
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
            width: parent.width
            visible: root.game === 2
            spacing: plugin.s(8)
            Repeater {
                model: ["X", "O"]
                Rectangle {
                    required property int index
                    required property string modelData
                    property bool selected: !root.ended && (root.cpuPending ? index === 1 : index === 0)
                    width: (turnIndicator.width - turnIndicator.spacing) / 2
                    height: plugin.s(34)
                    radius: plugin.s(9)
                    color: selected ? (index === 0 ? "#a63842" : "#23649d") : root.surface
                    border.color: index === 0 ? "#ef5350" : "#42a5f5"
                    border.width: selected ? 2 : 1
                    PluginText {
                        anchors.fill: parent
                        anchors.margins: plugin.s(4)
                        text: root.tr(parent.index === 0 ? "yourTurn" : "cpuTurn")
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        fontSizeMode: Text.HorizontalFit
                        minimumPixelSize: plugin.s(9)
                        font.pixelSize: plugin.s(14)
                        font.bold: parent.selected
                        color: parent.selected ? "#ffffff" : (parent.index === 0 ? "#ef5350" : "#42a5f5")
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
                            color: root.game === 2 ? (root.tic[tile.index] === "X" ? "#ef5350" : "#42a5f5") : root.game === 0 && tile.mine && tile.mine.open && tile.mine.near > 0 && !tile.mine.mine ? ["", "#8ab4f8", "#8bcf9b", "#ef8585", "#b39af8", "#e7a275", "#72c9c5", "#eeeeee", "#cccccc"][tile.mine.near] : root.ink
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
                    text: root.tr(root.flagMode ? "flagOn" : "flagOff")
                    onClicked: root.flagMode = !root.flagMode
                }
            }
            Row {
                visible: root.game === 1
                spacing: plugin.s(6)
                PluginText {
                    text: root.tr("points", [root.score]) + " · " + root.tr("best", [root.best])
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
                    text: root.tr(root.running ? "pause" : root.ended ? "start" : "resume")
                    onClicked: root.toggleSnake()
                }
                PluginButton {
                    visible: root.game === 3 && !root.memoryStarted
                    text: root.tr("start")
                    onClicked: root.startMemory()
                }
                PluginButton {
                    text: root.tr("restart")
                    onClicked: root.reset()
                }
            }
            PluginText {
                visible: root.game === 0
                text: root.tr(root.mineMode > 0 ? "dragFlag" : "rightFlag")
                font.pixelSize: plugin.s(11)
            }
        }
    }
}
