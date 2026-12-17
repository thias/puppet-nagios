#!/bin/bash

# Nagios plugin to check Postfix mail queue size, with optional filtering and domain stats
# Author: Cherwin Nooitmeer <cherwin@gmail.com>
# Extended by: jpfir

STATE_OK=0
STATE_WARNING=1
STATE_CRITICAL=2
STATE_UNKNOWN=3

usage() {
    echo "Usage: $0 -w <warning_threshold> -c <critical_threshold> [--deferred] [--topdomains <N>]"
    exit $STATE_UNKNOWN
}

# Regex to match queue IDs (older and new)
#queue_id_regex='^[A-F0-9][A-F0-9][A-F0-9][A-F0-9][A-F0-9][A-F0-9][A-F0-9][A-F0-9][A-F0-9][A-F0-9]'
queue_id_regex='^[A-Za-z0-9]{10,25}'

# Default values
filter_deferred=false
show_top_domains=0

# Parse options
while [[ $# -gt 0 ]]; do
    case $1 in
        -w) warning="$2"; shift 2 ;;
        -c) critical="$2"; shift 2 ;;
        --deferred) filter_deferred=true; shift ;;
        --topdomains) show_top_domains="$2"; shift 2 ;;
        *) usage ;;
    esac
done

# Validate input
if [[ -z "$warning" || -z "$critical" ]]; then
    usage
fi

# Collect queue (Postfix mailq)
queue_output=$(mailq 2>/dev/null)

if [[ "$filter_deferred" == true ]]; then
    # Count only deferred messages
    qsize=$(echo "$queue_output" | grep -B 1 "deferred" | grep -cE "$queue_id_regex")
else
    # Count all messages
    qsize=$(echo "$queue_output" | grep -cE "$queue_id_regex")
fi

if ! [[ "$qsize" =~ ^[0-9]+$ ]]; then
    echo "UNKNOWN: Could not determine mail queue size"
    exit $STATE_UNKNOWN
fi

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

# Display top recipient domains if requested
if (( show_top_domains > 0 )); then
    echo "$status: $qsize mail(s) in queue | mail_queue=$qsize"
    echo
    echo "Top recipient domains:"
    echo "$queue_output" | \
        grep -Eo '[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]+' | \
        awk -F@ '{print $2}' | \
        sort | uniq -c | sort -rn | head -n "$show_top_domains"
else
    if [[ "$filter_deferred" == true ]]; then
        echo "$status: $qsize deferred mail(s) in queue | mail_queue=$qsize"
    else
        echo "$status: $qsize mail(s) in queue | mail_queue=$qsize"
    fi
fi

exit $code

