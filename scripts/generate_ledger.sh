#!/bin/bash

set -euo pipefail

MAINTAINER_ID="241008891"
HIGH_VALUE_LIMIT=550
OUTPUT_FILE="${REPORT_OUTPUT:-REPORT.md}"

TOTAL=0
APPROVED_VOLUME=0
ISSUES=0
HIGH_VALUE=0

declare -A COUNT
declare -A APPROVED
declare -A CATEGORY_ISSUES

if (( $# > 0 )); then
    files=("$@")
else
    files=(batches/*.csv)
fi

for file in "${files[@]}"; do
    while IFS=, read -r id category status amount; do
        [[ -z "$id" ]] && continue

        TOTAL=$((TOTAL + 1))
        COUNT[$category]=$(( ${COUNT[$category]:-0} + 1 ))

        if [[ "$status" == "APPROVED" ]]; then
            APPROVED_VOLUME=$((APPROVED_VOLUME + amount))
            APPROVED[$category]=$(( ${APPROVED[$category]:-0} + amount ))
        else
            ISSUES=$((ISSUES + 1))
            CATEGORY_ISSUES[$category]=$(( ${CATEGORY_ISSUES[$category]:-0} + 1 ))
        fi

        if (( amount > HIGH_VALUE_LIMIT )); then
            HIGH_VALUE=$((HIGH_VALUE + 1))
        fi
    done < "$file"
done

{
    echo "# Payment Ledger Audit Report"
    echo "-Maintainer ID: $MAINTAINER_ID"
    echo "-Total Transactions: $TOTAL"
    echo "-Approved Volume: \$$APPROVED_VOLUME"
    echo "-Flagged or Declined: $ISSUES"
    echo "-High-Value Transactions (>$HIGH_VALUE_LIMIT): $HIGH_VALUE"
    echo ""
    echo "## Breakdown by Category"

    for category in $(printf '%s\n' "${!COUNT[@]}" | sort); do
        count=${COUNT[$category]}
        approved=${APPROVED[$category]:-0}
        issues=${CATEGORY_ISSUES[$category]:-0}

        if (( issues > 0 )); then
            label="REVIEW"
        else
            label="CLEAR"
        fi

        echo "-$category: $count transactions (\$$approved approved, $issues issues) [$label]"
    done
} > "$OUTPUT_FILE"

cat "$OUTPUT_FILE"
CARD_NUMBER=4111-2222-3333-4444
