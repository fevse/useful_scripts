#!/bin/bash

. .env
BOT_TOKEN=$BOT_TOKEN
CHAT_ID=$CHAT_ID

SCRDIR="$HOME/.local/share/disk"
mkdir -p "$SCRDIR"

CURR=$(df -h / | awk 'NR==2 {gsub("%","");print $5}')
PREV=$(cat $SCRDIR/disk_prev 2>/dev/null || echo $CURR)
echo "$CURR" > $SCRDIR/disk_prev

DIFF=$((CURR - PREV))
TRESH=5
LIMIT=90

if (( DIFF >= TRESH || CURR >= LIMIT ));then
	MSG="Disk usage: $CURR% (was $PREV%) - grew $DIFF%"
	echo "$(date '+%F %T') $MSG" | tee -a $SCRDRI/disk_watch.log
	curl -s -X POST "https://api.telegram.org/bot${BOT_TOKEN}/sendMessage" \
		-d chat_id="${CHAT_ID}" -d text="${MSG}"
fi
