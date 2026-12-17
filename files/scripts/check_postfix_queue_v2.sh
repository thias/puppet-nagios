#!/bin/bash

# Nagios plugin to check Postfix mail queue size, with optional filtering and domain stats
# Author: Cherwin Nooitmeer <cherwin@gmail.com>
# Extended by: jpfir

STATE_OK=0
STATE_WARNING=1
STATE_CRITICAL=2
STATE_UNKNOWN=3

PATH="$PATH:/usr/sbin:/sbin"

usage() {
    echo "Usage: $0 -w <warning_threshold> -c <critical_threshold> [--deferred] [--topdomains <N>]"
    exit $STATE_UNKNOWN
}

unknown() {
    echo "UNKNOWN: $*"
    exit $STATE_UNKNOWN
}

# Both parsers output one line per message: the queue name, then its recipients

# One JSON object per line, see postqueue(1)
parse_json() {
    awk '
        match($0, /^\{"queue_name": "[^"]*"/) {
            line = substr($0, 17, RLENGTH - 17)
            rest = $0
            while (match(rest, /"address": "[^"]*"/)) {
                line = line " " substr(rest, RSTART + 12, RLENGTH - 13)
                rest = substr(rest, RSTART + RLENGTH)
            }
            print line
        }'
}

# The queue ID is followed by "*" for active and "!" for hold. Deferred messages
# have no mark, but have the delay reason between parentheses.
parse_text() {
    awk '
        function flush() { if (queue != "") print queue rcpt; queue = ""; rcpt = "" }
        /^[0-9A-Za-z]+[*!#]*[ \t]+[0-9]+ / {
            flush()
            queue = "incoming"
            if ($1 ~ /\*/) queue = "active"
            if ($1 ~ /!/)  queue = "hold"
            next
        }
        /^[ \t]*\(/ { if (queue == "incoming") queue = "deferred"; next }
        /^[ \t]+[^ \t]/ { if (queue != "") rcpt = rcpt " " $1 }
        END { flush() }'
}

# Default values
filter_deferred=false
show_top_domains=0

# Parse options
while [[ $# -gt 0 ]]; do
    case $1 in
        -w) warning="$2"; shift 2 || usage ;;
        -c) critical="$2"; shift 2 || usage ;;
        --deferred) filter_deferred=true; shift ;;
        --topdomains) show_top_domains="$2"; shift 2 || usage ;;
        *) usage ;;
    esac
done

# Validate input
for value in "$warning" "$critical" "$show_top_domains"; do
    [[ "$value" =~ ^[0-9]+$ ]] || usage
done

# The JSON output requires Postfix 3.1+, so fall back to the text one (RHEL 7)
if output=$(postqueue -j 2>/dev/null); then
    messages=$(parse_json <<< "$output")
elif output=$(mailq 2>&1); then
    messages=$(parse_text <<< "$output")
else
    unknown "Could not read the mail queue: ${output%%$'\n'*}"
fi

# Never report an empty queue because of an unexpected output
if [[ -z "$messages" && -n "$output" && "$output" != *"queue is empty"* ]]; then
    unknown "Could not parse the mail queue: ${output%%$'\n'*}"
fi

what="mail(s)"
if [[ "$filter_deferred" == true ]]; then
    what="deferred mail(s)"
    messages=$(awk '$1 == "deferred"' <<< "$messages")
fi
qsize=$(awk 'NF { n++ } END { print n + 0 }' <<< "$messages")

# Determine Nagios status
if (( qsize >= critical )); then
    status="CRITICAL"
    code=$STATE_CRITICAL
elif (( qsize >= warning )); then
    status="WARNING"
    code=$STATE_WARNING
else
    status="OK"
    code=$STATE_OK
fi

echo "$status: $qsize $what in queue | mail_queue=$qsize;$warning;$critical;0"

# Display top recipient domains if requested
if (( show_top_domains > 0 )); then
    echo
    echo "Top recipient domains:"
    awk '{ for (i = 2; i <= NF; i++) { sub(/.*@/, "", $i); print $i } }' <<< "$messages" | \
        sort | uniq -c | sort -rn | head -n "$show_top_domains"
fi

exit $code
