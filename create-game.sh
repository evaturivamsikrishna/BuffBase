#!/bin/bash

# BuffBase Production-Grade Game Generator
# Standardized for Centralized Games Folder

# 1. Calculate Manager Root and Games Directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MANAGER_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
GAMES_DIR="$MANAGER_ROOT/Games"

# Ensure the Games directory exists
mkdir -p "$GAMES_DIR"

# Default Values
ORIENTATION="landscape"
ENV="debug"

usage() {
    echo "Usage: ./create_game.sh -n <game_name> [-o landscape|portrait] [-p]"
    echo "  -n: Name of the game (Required)"
    echo "  -o: Orientation (default: landscape)"
    echo "  -p: Production mode (sets env to 'release')"
    exit 1
}

# Parse Arguments
while getopts "n:o:p" opt; do
    case $opt in
        n) GAME_NAME=$OPTARG ;;
        o) ORIENTATION=$OPTARG ;;
        p) ENV="release" ;;
        *) usage ;;
    esac
done

if [ -z "$GAME_NAME" ] && [ ! -z "$1" ]; then GAME_NAME=$1; fi
if [ -z "$GAME_NAME" ]; then usage; fi

TARGET_DIR="$GAMES_DIR/$GAME_NAME"

echo "🏁 Initializing BuffBase Project: $GAME_NAME"
echo "📍 Target: $TARGET_DIR"

# 2. Create Directory Structure
mkdir -p "$TARGET_DIR"/{.github/workflows,assets/{ui,chars,audio},src/{core,ui,utils},scripts,dist}

# 3. Generate version.json (vA.B.C format)
cat <<EOF > "$TARGET_DIR/version.json"
{
  "major": 1,
  "minor": 0,
  "minute": 0,
  "env": "$ENV",
  "orientation": "$ORIENTATION",
  "codename": "BuffBase-$GAME_NAME"
}
EOF

# 4. Generate index.html (Bulletproof Wrapper[cite: 1])
cat <<EOF > "$TARGET_DIR/index.html"
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no, viewport-fit=cover">
    <title>$GAME_NAME | BuffBase</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://cdn.jsdelivr.net/npm/phaser@3.60.0/dist/phaser.min.js"></script>
    <style>
        body { margin: 0; padding: 0; overflow: hidden; background: #000; touch-action: none; }
        canvas { display: block; margin: 0 auto; }
    </style>
</head>
<body class="bg-black text-white">
    <div id="ui-root" class="absolute inset-0 pointer-events-none z-10">
        <div class="absolute top-4 left-4 pointer-events-auto" id="hud-anchor">
            <div class="bg-black/70 border border-white/20 p-2 rounded text-xs font-mono">
                $GAME_NAME v1.0.0-$ENV
            </div>
        </div>
    </div>
    <div id="game-container"></div>
    <script type="module" src="src/main.js"></script>
</body>
</html>
EOF

# 5. Generate UI Engine (Anchor Logic[cite: 1])
cat <<EOF > "$TARGET_DIR/src/ui/ui_engine.js"
export const UI_Engine = {
    orientation: "$ORIENTATION",
    init() {
        this.refreshLayout();
    },
    refreshLayout() {
        const hud = document.getElementById('hud-anchor');
        const isPortrait = window.innerHeight > window.innerWidth;
        if (isPortrait) {
            hud.className = "absolute top-4 left-1/2 -translate-x-1/2 pointer-events-auto";
        } else {
            hud.className = "absolute top-4 left-4 pointer-events-auto";
        }
    }
};
EOF

# 6. Generate Main.js
cat <<EOF > "$TARGET_DIR/src/main.js"
import { UI_Engine } from './ui/ui_engine.js';

const config = {
    type: Phaser.AUTO,
    parent: 'game-container',
    scale: {
        mode: Phaser.Scale.FIT,
        autoCenter: Phaser.Scale.CENTER_BOTH,
        width: "$ORIENTATION" === "landscape" ? 1920 : 1080,
        height: "$ORIENTATION" === "landscape" ? 1080 : 1920
    },
    scene: { create: function() { 
        UI_Engine.init();
        this.add.text(100, 100, '$GAME_NAME', { fontSize: '48px', fill: '#fff' });
    }}
};

new Phaser.Game(config);
window.addEventListener('resize', () => UI_Engine.refreshLayout());
EOF

echo "🚀 Success! $GAME_NAME created in BuffBase_Manager/Games/"