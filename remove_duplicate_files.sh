#!/bin/bash

# Script to automatically remove duplicate files based on hash comparison
# Usage: ./remove_duplicate_files.sh [directory]

# Set the directory to scan (default to current directory)
TARGET_DIR="${1:-.}"

# Check if directory exists
if [ ! -d "$TARGET_DIR" ]; then
    echo "Error: Directory '$TARGET_DIR' does not exist"
    exit 1
fi

echo "Scanning for duplicate files in: $TARGET_DIR"
echo "=========================================="

# Associative array to store hash -> filepath mappings
declare -A hash_map

# Counters
total_files=0
duplicates_removed=0

# Find all files
while IFS= read -r -d '' file; do
    ((total_files++))
    
    # Calculate MD5 hash
    hash=$(md5sum "$file" | cut -d' ' -f1)
    
    # Check if hash exists
    if [[ -n "${hash_map[$hash]}" ]]; then
        # Duplicate found - remove it
        echo "Duplicate: $file (same as ${hash_map[$hash]})"
        rm "$file"
        ((duplicates_removed++))
    else
        # Store this file as the original
        hash_map[$hash]="$file"
    fi
    
done < <(find "$TARGET_DIR" -type f -print0 | sort -z)

# Print summary
echo ""
echo "=========================================="
echo "Summary:"
echo "  Total files scanned: $total_files"
echo "  Unique files: $((total_files - duplicates_removed))"
echo "  Duplicates removed: $duplicates_removed"
echo "=========================================="
