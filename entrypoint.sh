#!/bin/bash
set -e

# Inputs provided by GitHub Actions or environment variables
INPUT_LATEX_FILE="${1:-$INPUT_LATEX_FILE}"
INPUT_COVER_IMAGE="${2:-$INPUT_COVER_IMAGE}"

# Optional inputs for metadata override (Action inputs mapped to env vars)
# These will be read by make4ht.lua
export EPUB_TITLE="${INPUT_TITLE}"
export EPUB_AUTHOR="${INPUT_AUTHOR}"
export COVER_IMAGE_NAME=""

echo "Starting LaTeX to EPUB conversion..."
echo "Input File: $INPUT_LATEX_FILE"

if [ ! -f "$INPUT_LATEX_FILE" ]; then
    echo "Error: Input file '$INPUT_LATEX_FILE' not found!"
    exit 1
fi

# Determine working directory and file name
DIRNAME=$(dirname "$INPUT_LATEX_FILE")
BASENAME=$(basename "$INPUT_LATEX_FILE" .tex)

# Base config files
BASE_CONFIG_LUA="/opt/latex-epub/make4ht.lua"
BASE_CONFIG_CFG="/opt/latex-epub/tex4ht.cfg"

# Move to the directory of the latex file to ensure relative paths work.
cd "$DIRNAME"

# Handle Cover Image
if [ -n "$INPUT_COVER_IMAGE" ]; then
    echo "Processing cover image: $INPUT_COVER_IMAGE"

    # Resolve absolute path of the input cover image
    # Note: inputs are usually relative to the workspace root ($GITHUB_WORKSPACE).
    # We are currently in $DIRNAME.

    # We construct the full path to the input image
    FULL_COVER_PATH="$GITHUB_WORKSPACE/$INPUT_COVER_IMAGE"

    # If explicitly passed via CLI (run-local), handle that case too (absolute path or relative to original PWD)
    # The safest bet in GHA is $GITHUB_WORKSPACE/$INPUT_COVER_IMAGE

    if [ -f "$FULL_COVER_PATH" ]; then
        # Copy to a standard name in the build directory
        cp "$FULL_COVER_PATH" ./epub-cover.png
        echo "Copied cover image to ./epub-cover.png"
        export COVER_IMAGE_NAME="epub-cover.png"
    elif [ -f "$INPUT_COVER_IMAGE" ]; then
         # Maybe relative path worked directly?
         cp "$INPUT_COVER_IMAGE" ./epub-cover.png
         echo "Copied cover image to ./epub-cover.png"
         export COVER_IMAGE_NAME="epub-cover.png"
    else
        echo "Warning: Cover image '$INPUT_COVER_IMAGE' not found. Skipping."
    fi
fi

echo "Running make4ht..."
# -l: Use LuaLaTeX
# -u: UTF-8
# -c: Config file for tex4ht
# -e: Build file (lua)
# -f: Output format (epub)
make4ht -l -u -c "$BASE_CONFIG_CFG" -e "$BASE_CONFIG_LUA" -f epub "$BASENAME.tex"

# Check output
EPUB_FILE="$BASENAME.epub"
if [ -f "$EPUB_FILE" ]; then
    echo "Success: Generated $EPUB_FILE"
    echo "epub_path=$DIRNAME/$EPUB_FILE" >> $GITHUB_OUTPUT
else
    echo "Error: Failed to generate EPUB."
    exit 1
fi
