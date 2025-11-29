#!/bin/bash
set -e

# Build the Docker image
echo "Building Docker image..."
docker build -t latex-epub-action .

# Define test inputs
TEST_FILE="tests/main.tex"
TEST_COVER="" # Add path if you have a cover, e.g., "tests/cover.png"

# Ensure the test file exists (just a sanity check for the script user)
if [ ! -f "$TEST_FILE" ]; then
    echo "Warning: Default test file '$TEST_FILE' not found."
    echo "Usage: ./run-local.sh [path_to_tex_file] [path_to_cover]"
    exit 1
fi

INPUT_FILE="${1:-$TEST_FILE}"
COVER_IMAGE="${2:-$TEST_COVER}"

echo "Running Action locally on '$INPUT_FILE'..."

# Run the container
# We mount the current directory to /github/workspace so the container can access files.
# We map the inputs as arguments to the entrypoint.
docker run --rm \
    --user $(id -u):$(id -g) \
    -v "$(pwd):/github/workspace" \
    -e INPUT_TITLE="Local Run Title" \
    -e INPUT_AUTHOR="Local Run Author" \
    latex-epub-action \
    "$INPUT_FILE" "$COVER_IMAGE"

echo "Done. Check the output directory for the .epub file."
