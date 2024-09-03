#!/bin/bash

css_classes=("border-width-1px" "border-style-dashed" "border-style-solid" "border-color-blue-300" "border-color-default" "border-radius-small" "box-shadow-default")


# Get a list of all files tracked by Git and not ignored by .gitignore
files_to_search=$(git ls-files)

# Check if the git command succeeded
if [ $? -ne 0 ]; then
    echo "Error: This script should be run in a Git repository."
    exit 1
fi

# Flag to track if any used classes are found
used_found=false

# Loop through each class in the array
for class in "${css_classes[@]}"; do
    # Use grep to search for the class in the codebase
    # The regex '\bclass\b' ensures it's checking whole words (avoiding partial matches within other strings)
    result=$(grep -i --color=always -E "\b$class\b" $files_to_search)

    # If grep found something, print the class and where it was found
    if [ -n "$result" ]; then
        echo "Class '$class' is found in the codebase:"
        echo "$result"
        echo
        used_found=true
    fi
done

# If no classes were found to be used, print a message
if [ "$used_found" = false ]; then
    echo "No used classes found from the provided list."
fi
