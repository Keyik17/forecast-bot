#!/bin/zsh
# Runs the forecasting bot on the live tournament + MiniBench (launchd, every 20 min).
export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/bin:/bin:$PATH"
cd "$HOME/money-challenges/metaculus-bot" || exit 1
LOCK=/tmp/forecast-bot.lock
if ! mkdir "$LOCK" 2>/dev/null; then
  # stale lock older than 3 h -> clear
  if [ -n "$(find "$LOCK" -maxdepth 0 -mmin +180 2>/dev/null)" ]; then rm -rf "$LOCK"; mkdir "$LOCK" || exit 0; else exit 0; fi
fi
trap 'rm -rf "$LOCK"' EXIT
LOG="logs/run_$(date +%Y%m%d).log"
echo "=== $(date) start" >> "$LOG"
uv run python main.py --mode tournament >> "$LOG" 2>&1
echo "=== $(date) exit $?" >> "$LOG"
find logs -name 'run_*.log' -mtime +30 -delete
