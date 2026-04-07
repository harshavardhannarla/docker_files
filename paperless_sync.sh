#!/bin/bash
# ================= CONFIGURATION =================
SOURCE_DIR="/data/magic_compute_data"        # Read-only source
CONSUME_DIR="/data/paperless/consume"       # Paperless consume dir
TRACKING_FILE="/data/magic_compute_data/paperless_processed.log"

# ==================== LOGIC ======================

touch "$TRACKING_FILE"

find "$SOURCE_DIR" -type f -not -path "$TRACKING_FILE" | while read -r filepath; do

    if ! grep -Fxq "$filepath" "$TRACKING_FILE"; then

        # Get relative path from source
        # e.g. Finance/2023/invoice.pdf
        rel_path="${filepath#$SOURCE_DIR/}"

        # Target path inside consume (same structure)
        target_path="$CONSUME_DIR/$rel_path"

        # Ensure parent directory exists
        mkdir -p "$(dirname "$target_path")"

        # Create hardlink
        if ln "$filepath" "$target_path"; then
            echo "[$(date)] Linked: $rel_path"
            echo "$filepath" >> "$TRACKING_FILE"
        else
            echo "[$(date)] Failed to link: $filepath"
        fi
    fi
done
