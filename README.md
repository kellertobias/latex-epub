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
      # cover_image: 'cover.png'     # Optional (Not yet fully implemented)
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
