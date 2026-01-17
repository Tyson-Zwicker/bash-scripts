#!/bin/bash

# Check if directory and extension parameters are provided
if [ $# -lt 2 ]; then
    echo "Usage: $0 <directory> <extension>"
    echo "Example: $0 /home/user/myFolder .txt"
    exit 1
fi

searchDir="$1"
fileExt="$2"

# Ensure extension starts with a dot
if [[ ! "$fileExt" =~ ^\. ]]; then
    fileExt=".$fileExt"
fi

# Check if directory exists
if [ ! -d "$searchDir" ]; then
    echo "Error: Directory '$searchDir' does not exist."
    exit 1
fi

echo ""
echo "Searching for *$fileExt files in: $searchDir"
echo ""
echo "================================================================================"

# Find files, get sizes, sort by size (largest first)
tempFile=$(mktemp)
find "$searchDir" -type f -name "*$fileExt" -printf "%s\t%p\n" | sort -rn > "$tempFile"

# Check if any files were found
if [ ! -s "$tempFile" ]; then
    echo "No files with extension '$fileExt' found."
    rm "$tempFile"
    exit 0
fi

# Display header
printf "%-15s %s\n" "SIZE" "FILE PATH"
echo "--------------------------------------------------------------------------------"

# Display sorted files with human-readable sizes
totalSize=0
fileCount=0

while IFS=$'\t' read -r size filepath; do
    # Convert size to human-readable format
    if [ "$size" -ge 1073741824 ]; then
        humanSize=$(awk "BEGIN {printf \"%.2f GB\", $size/1073741824}")
    elif [ "$size" -ge 1048576 ]; then
        humanSize=$(awk "BEGIN {printf \"%.2f MB\", $size/1048576}")
    elif [ "$size" -ge 1024 ]; then
        humanSize=$(awk "BEGIN {printf \"%.2f KB\", $size/1024}")
    else
        humanSize="${size} bytes"
    fi
    
    printf "%-15s %s\n" "$humanSize" "$filepath"
    
    totalSize=$((totalSize + size))
    fileCount=$((fileCount + 1))
done < "$tempFile"

# Convert total size to human-readable format
if [ "$totalSize" -ge 1073741824 ]; then
    humanTotal=$(awk "BEGIN {printf \"%.2f GB\", $totalSize/1073741824}")
elif [ "$totalSize" -ge 1048576 ]; then
    humanTotal=$(awk "BEGIN {printf \"%.2f MB\", $totalSize/1048576}")
elif [ "$totalSize" -ge 1024 ]; then
    humanTotal=$(awk "BEGIN {printf \"%.2f KB\", $totalSize/1024}")
else
    humanTotal="$totalSize bytes"
fi

# Display summary
echo "================================================================================"
echo "Total files found: $fileCount"
echo "Total size: $humanTotal ($totalSize bytes)"
echo ""

# Clean up
rm "$tempFile"
