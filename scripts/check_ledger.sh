#!/bin/bash

set -euo pipefail

for file in "$@"; do
    if [[ ! -f "$file" ]]; then
        echo "ERROR: File not found: $file"
        exit 1
    fi

    while IFS=, read -r id category status amount; do
        [[ -z "$id" ]] && continue

        if [[ ! "$id" =~ ^TX[0-9]{4}$ ]]; then
            echo "ERROR: Invalid transaction ID: $id"
            exit 1
        fi

        if [[ ! "$status" =~ ^(APPROVED|FLAGGED|DECLINED)$ ]]; then
            echo "ERROR: Invalid status: $status"
            exit 1
        fi

        if [[ ! "$amount" =~ ^[0-9]+$ ]]; then
            echo "ERROR: Invalid amount: $amount"
            exit 1
        fi

        if [[ -z "$category" ]]; then
            echo "ERROR: Missing category"
            exit 1
        fi
    done < "$file"
done

echo "Ledger validation passed!"
