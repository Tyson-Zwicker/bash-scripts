#!/bin/bash

# Create directory name with timestamp in YYYY-MM-DD-HH:MM format
DIR_NAME=$(date +"%Y-%m-%d-%H:%M")

# Create the directory
mkdir "../backups/$DIR_NAME"

# Check if directory creation was successful
if [ $? -eq 0 ]; then
    echo "Created directory: ../backups/$DIR_NAME"
    
    # Find and copy all .js and .html files from current directory and subdirectories
    # Using -type f to find only files
    # Using -print0 and xargs -0 to handle filenames with spaces
    find . -type f \( -name "*.js" -o -name "*.html" \) -print0 | while IFS= read -r -d '' file; do
        # Get the relative path of the file
        rel_path="${file#./}"
        
        # Create the directory structure in the backup directory
        target_dir="../backups/$DIR_NAME/$(dirname "$rel_path")"
        mkdir -p "$target_dir"
        
        # Copy the file preserving the directory structure
        cp "$file" "$target_dir/"
        echo "Copied: $rel_path"
    done
    
    echo "Backup complete!"
else
    echo "Error: Failed to create directory ../backups/$DIR_NAME"
    exit 1
fi
