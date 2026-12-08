#!/bin/bash
WARN=${1:-80}
CRIT=${2:-90}

read total used <<< $(free -m | awk '/^Mem:/ {print $2, $3}')
PCT=$((used * 100 / total))

if [ "$PCT" -ge "$CRIT" ]; then
    echo "MEMORY CRITICAL - ${PCT}% used (${used}MB/${total}MB)|mem=${PCT}%;${WARN};${CRIT};0;100"
    exit 2
elif [ "$PCT" -ge "$WARN" ]; then
    echo "MEMORY WARNING - ${PCT}% used (${used}MB/${total}MB)|mem=${PCT}%;${WARN};${CRIT};0;100"
    exit 1
else
    echo "MEMORY OK - ${PCT}% used (${used}MB/${total}MB)|mem=${PCT}%;${WARN};${CRIT};0;100"
    exit 0
fi
