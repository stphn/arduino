#!/bin/bash
# Simple Arduino Development with Neovim + Tmux
# Left: Editor | Right: Commands

if [ -z "$1" ]; then
  echo "Usage: ./arduino-dev.sh ProjectName"
  exit 1
fi

PROJECT_NAME="$1"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$SCRIPT_DIR/$PROJECT_NAME"
SESSION_NAME="arduino-$PROJECT_NAME"
LOG_DIR="$SCRIPT_DIR/logs"

# Check if project exists
if [ ! -d "$PROJECT_DIR" ]; then
  echo "Project '$PROJECT_NAME' not found."
  read -p "Create it? (y/n): " -n 1 -r
  echo
  if [[ $REPLY =~ ^[Yy]$ ]]; then
    "$SCRIPT_DIR/new-arduino-project.sh" "$PROJECT_NAME"
    exit 0
  else
    exit 1
  fi
fi

# Ensure log directory
mkdir -p "$LOG_DIR"

# Check if session exists
if tmux has-session -t "$SESSION_NAME" 2>/dev/null; then
  tmux attach-session -t "$SESSION_NAME"
  exit 0
fi

# Create session
tmux new-session -d -s "$SESSION_NAME" -c "$PROJECT_DIR"

# Split vertically (left 70%, right 30%)
tmux split-window -h -t "$SESSION_NAME:0" -l 30% -c "$PROJECT_DIR"

# Left pane: Neovim
tmux send-keys -t "$SESSION_NAME:0.0" "nvim $PROJECT_NAME.ino" C-m

# Right pane: Show help
tmux send-keys -t "$SESSION_NAME:0.1" "clear" C-m
tmux send-keys -t "$SESSION_NAME:0.1" "cat << 'HELP'
╔══════════════════════════╗
║  Arduino: $PROJECT_NAME
╚══════════════════════════╝

  ac     - compile
  au     - upload
  af     - flash (compile+upload)
  am     - monitor (9600)
  am 115200  - monitor custom baud
  ab     - list boards

Navigation:
  Ctrl-h/l - switch panes
  Ctrl-b d - detach session

Ready to code!
HELP
" C-m

# Select left pane
tmux select-pane -t "$SESSION_NAME:0.0"

# Attach
tmux attach-session -t "$SESSION_NAME"
