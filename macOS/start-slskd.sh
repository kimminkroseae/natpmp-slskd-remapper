#!/bin/bash

# ---------------------------------------------------
# CONFIG
# ---------------------------------------------------

COMPOSE_DIR="/DirectoryToComposeFile"
COMPOSE_FILE="$COMPOSE_DIR/docker-compose.yml"

GATEWAY="10.2.0.1"

# Temp log file for natpmp output
LOGFILE="/tmp/natpmp.log"

# ---------------------------------------------------
# CLEAN OLD LOG
# ---------------------------------------------------

rm -f "$LOGFILE"
touch "$LOGFILE"

# ---------------------------------------------------
# START NAT-PMP LOOP IN NEW TERMINAL
# ---------------------------------------------------

osascript <<EOF
tell application "Terminal"
    set newTab to do script "
        while true ; do
            date ;
            natpmpc -a 1 0 udp 60 -g $GATEWAY &&
            natpmpc -a 1 0 tcp 60 -g $GATEWAY ||
            { echo 'ERROR with natpmpc command'; break; } ;
            sleep 45 ;
        done | tee -a $LOGFILE
    "

    delay 1

    try
        set miniaturized of front window to true
    end try
end tell
EOF

echo "Waiting for NAT-PMP port..."

# ---------------------------------------------------
# WAIT FOR TCP PORT TO APPEAR
# ---------------------------------------------------

PORT=""

while [ -z "$PORT" ]; do
    sleep 2

    PORT=$(grep "Mapped public port" "$LOGFILE" \
        | grep "protocol TCP" \
        | tail -n 1 \
        | sed -E 's/.*Mapped public port ([0-9]+).*/\1/')
done

echo "Detected TCP port: $PORT"

# ---------------------------------------------------
# UPDATE docker-compose.yml
# ---------------------------------------------------


cp "$COMPOSE_FILE" "$COMPOSE_FILE.bak"

# Get current slskd listen port from compose file
OLD_PORT=$(grep "SLSKD_SLSK_LISTEN_PORT=" "$COMPOSE_FILE" \
    | sed -E 's/.*SLSKD_SLSK_LISTEN_PORT=([0-9]+).*/\1/')

echo "Previous slskd port: $OLD_PORT"
echo "New slskd port: $PORT"

# Replace ALL occurrences of old port with new port
sed -i '' "s/$OLD_PORT/$PORT/g" "$COMPOSE_FILE"

echo "Updated docker-compose.yml with port $PORT"

# ---------------------------------------------------
# START DOCKER COMPOSE IN NEW TERMINAL
# ---------------------------------------------------

osascript <<EOF
tell application "Terminal"
    set newTab to do script "
        cd '$COMPOSE_DIR'
        docker compose up
    "

    delay 1

    try
        set miniaturized of front window to true
    end try
end tell
EOF

# ---------------------------------------------------
# LAUNCH BROWSER WINDOW
# ---------------------------------------------------

open "http://localhost:5030"

echo "Done."

# ---------------------------------------------------
# CLOSE LAUNCHER TERMINAL WINDOW AFTER EXIT
# ---------------------------------------------------

(
sleep 1
osascript <<EOF
tell application "Terminal"
    try
        close front window saving no
    end try
end tell
EOF
) >/dev/null 2>&1 &