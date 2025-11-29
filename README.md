# LaTeX to EPUB GitHub Action

This GitHub Action converts a LaTeX project into an EPUB ebook using `make4ht` and `lualatex`. It is designed to handle complex LaTeX setups, including custom classes and TikZ graphics (rendered as PNGs).

## Features

-   **Zero Configuration**: Works with standard LaTeX directory structures.
-   **TikZ Support**: Automatically converts `tikzpicture` environments to PNG images.
-   **Metadata**: Extracts metadata from LaTeX or allows overrides via inputs.
-   **Dockerized**: Comes with a full TeX Live environment.

## Usage

```yaml
steps:
  - uses: actions/checkout@v3

  - name: Convert to EPUB
    uses: tobisk/latex-epub@main # Replace with your repo name/version
    with:
      latex_file: 'path/to/your/main.tex'
      title: 'My Custom Title'       # Optional
      author: 'My Name'              # Optional
      cover_image: 'cover.png'       # Optional
```

## Requirements

The action runs in a Docker container with `texlive-full` (or equivalent), so it supports most standard packages.

-   Your project must compile with `lualatex`.
-   TikZ libraries used must be compatible with standard externalization or the `dvisvgm` pipeline.

## Inputs

| Input | Description | Required | Default |
| :--- | :--- | :--- | :--- |
| `latex_file` | Path to the main `.tex` file. | Yes | |
| `title` | Override the book title. | No | From LaTeX |
| `author` | Override the book author. | No | From LaTeX |
| `cover_image` | Path to a cover image. | No | |

## Outputs

| Output | Description |
| :--- | :--- |
| `epub_path` | The path to the generated `.epub` file. |

## Running Locally

To test the action locally without pushing to GitHub, you can use the provided script:

```bash
./run-local.sh tests/main.tex
```

This will:
1.  Build the Docker image.
2.  Run the conversion on the specified file.
3.  Output the `.epub` in the same directory as the source file.

## AI Attribution & Context

This utility was written using an AI assistant.

**Project Goals & Requirements:**
-   Create a tool to convert LaTeX files to EPUB.
-   Package it as a GitHub Action.
-   Support custom styling and macros.
-   **Specific Constraints:**
    -   Must handle `tikzpicture` environments by rendering them as PNG images.
    -   Must support a cover image provided as a separate file (PNG/JPG).
    -   Must allow metadata (Title, Author) to be overridden via CLI/Environment.
    -   **Crucially**: No manual modifications to the original LaTeX source files should be required (no added packages or code changes in the `.tex` file).

**Prompt Highlights:**
The initial request emphasized:
> "This package should take one input latex file, with latex macros etc. and output an epub ebook. We need the ability to define how the book looks (colors, etc.). We also need support for tikzpicture - they need to be rendered as png. We can provide a png or jpg file as cover and also can provide metadata as command line arguments or environment variables. Ideally I would not need to do any manual changes to my LaTeX file."

Later clarifications simplified the scope to focus solely on the GitHub Action (skipping npm) and provided specific LaTeX class examples to test against.
