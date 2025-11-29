#!/bin/bash
set -e

# Inputs provided by GitHub Actions or environment variables
INPUT_LATEX_FILE="${1:-$INPUT_LATEX_FILE}"
INPUT_COVER_IMAGE="${2:-$INPUT_COVER_IMAGE}"

# Optional inputs for metadata override (Action inputs mapped to env vars)
# These will be read by make4ht.lua
export EPUB_TITLE="${INPUT_TITLE}"
export EPUB_AUTHOR="${INPUT_AUTHOR}"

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

# Prepare the runtime configuration
# We will create a local .cfg file that imports the base one and adds dynamic settings (like cover)
RUNTIME_CFG="runtime.cfg"
cp "$BASE_CONFIG_CFG" "$RUNTIME_CFG"

# Handle Cover Image
if [ -n "$INPUT_COVER_IMAGE" ]; then
    echo "Processing cover image: $INPUT_COVER_IMAGE"
    # Resolve absolute path of cover image BEFORE we changed directory?
    # Actually, we changed directory. If input path is relative to repo root, we need to adjust.
    # But usually inputs are relative to workspace root.
    # Let's assume input path is relative to workspace root (which was $GITHUB_WORKSPACE).
    # But we are now in $DIRNAME (subdir).

    # We need to copy the cover image to the current directory (where main.tex is)
    # so tex4ht can see it easily.

    # Calculate absolute path of the input cover image
    # We are in $DIRNAME. The workspace root was passed implicitly or we can use $GITHUB_WORKSPACE.
    # Let's try to copy it.

    if [ -f "$GITHUB_WORKSPACE/$INPUT_COVER_IMAGE" ]; then
        cp "$GITHUB_WORKSPACE/$INPUT_COVER_IMAGE" ./cover_image_file
        COVER_FILENAME="cover_image_file"

        # Inject \CoverMetadata into the config
        # We need to insert it before \begin{document}
        # The base cfg has \Preamble{xhtml} ... \begin{document} \EndPreamble

        # We use sed to insert the line before \begin{document}
        # \CoverMetadata{filename}
        sed -i "/\\\\begin{document}/i \\\\CoverMetadata{$COVER_FILENAME}" "$RUNTIME_CFG"
        echo "Injected cover metadata into config."
    else
        echo "Warning: Cover image '$INPUT_COVER_IMAGE' not found at '$GITHUB_WORKSPACE/$INPUT_COVER_IMAGE'. Skipping."
    fi
fi


echo "Running make4ht..."
# -l: Use LuaLaTeX
# -u: UTF-8
# -c: Config file for tex4ht (our runtime one)
# -e: Build file (lua)
# -f: Output format (epub)
make4ht -l -u -c "$RUNTIME_CFG" -e "$BASE_CONFIG_LUA" -f epub "$BASENAME.tex"

# Check output
EPUB_FILE="$BASENAME.epub"
if [ -f "$EPUB_FILE" ]; then
    echo "Success: Generated $EPUB_FILE"
    echo "epub_path=$DIRNAME/$EPUB_FILE" >> $GITHUB_OUTPUT
else
    echo "Error: Failed to generate EPUB."
    exit 1
fi
