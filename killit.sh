#!/usr/bin/env bash

if [ $# -lt 1 ]; then
    echo "usage: killit <process_name>"
    exit 1
fi

TARGET="$1"

echo "[*] Finding root processes matching: $TARGET"

ROOT_PIDS=$(pgrep -if "$TARGET")

if [ -z "$ROOT_PIDS" ]; then
    echo "[!] No matching processes found."
    exit 0
fi

# recursively kill child processes
kill_tree() {
    local parent=$1

    # find children
    local children=$(pgrep -P "$parent")

    # recurse downward first
    for child in $children; do
        kill_tree "$child"
    done

    # then kill this process
    echo "[-] Killing PID $parent"
    kill -9 "$parent" 2>/dev/null
}

for pid in $ROOT_PIDS; do
    kill_tree "$pid"
done

# extra cleanup:
# sometimes detached/orphan helpers survive
pkill -9 -if "$TARGET" 2>/dev/null

sleep 1

echo
echo "[*] Remaining matches:"
pgrep -aif "$TARGET"

echo
echo "[+] Finished."
