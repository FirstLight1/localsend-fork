#!/bin/bash

# Example script for LocalSend receive complete hook
# This script will be called after files are successfully received
# Each received file path is passed as a command-line argument

echo "LocalSend: Files received at $(date)"
echo "Number of files: $#"
echo ""

# Loop through all file paths and print them
for file in "$@"; do
    echo "Received: $file"
done

# Example: Move files to a specific directory
# DEST_DIR="$HOME/LocalSend_Received"
# mkdir -p "$DEST_DIR"
# for file in "$@"; do
#     mv "$file" "$DEST_DIR/"
#     echo "Moved $file to $DEST_DIR"
# done

# Example: Send a notification
# notify-send "LocalSend" "Received $# file(s)"

# Example: Log to a file
# echo "$(date): Received $# files" >> "$HOME/localsend_log.txt"
# for file in "$@"; do
#     echo "  - $file" >> "$HOME/localsend_log.txt"
# done
