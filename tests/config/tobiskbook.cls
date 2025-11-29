\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{config/tobiskbook}[2024/01/01 Custom Book Class]

% Load the base class
\LoadClass[a4paper, openany]{book}

% Required Packages
\RequirePackage{ifthen}
\RequirePackage{amsmath}
\RequirePackage{fontspec}
\RequirePackage{xcolor}
\RequirePackage{titlesec}
\RequirePackage{titletoc}
\RequirePackage{tocloft}
\RequirePackage{fancyhdr}
\RequirePackage{tikz}
\RequirePackage{xspace}
\RequirePackage{etoolbox}
\RequirePackage{graphicx}
\RequirePackage{xparse}
\RequirePackage{geometry}
\RequirePackage[most]{tcolorbox}
\RequirePackage{enumitem}
\RequirePackage{hyperref}

% TikZ Setup
\usetikzlibrary{calc,positioning,decorations.pathreplacing}

% Font Setup (Mocked for testing without physical font files)
% In the real user setup, these lines point to valid .ttf files.
% \setmainfont{RobotoSlab}[Path=sources/fonts/, ...]
% \setsansfont{Roboto}[Path=sources/fonts/, ...]
% \setromanfont{RobotoSlab}[Path=sources/fonts/, ...]

% We just set standard fonts for the test case
\setmainfont{Latin Modern Roman}
\setsansfont{Latin Modern Sans}
\setmonofont{Latin Modern Mono}

% Colors
\definecolor{lightgrey}{HTML}{AAAAAA}
\definecolor{midgrey}{HTML}{535F65}
\definecolor{darkgrey}{HTML}{171717}
\definecolor{brandred}{HTML}{FF4900}
\definecolor{brandblue}{HTML}{615F85}
\definecolor{brandlightblue}{HTML}{918FC5}

% Geometry Setup Command
\newboolean{print}
\newboolean{proofread}
\newboolean{directspeech}
\newboolean{includecover}
\setboolean{print}{false}
\setboolean{proofread}{false}
\setboolean{directspeech}{false}
\setboolean{includecover}{true}

\newcommand{\SetupBookGeometry}{
    \geometry{paperwidth=210mm, paperheight=297mm, top=2cm, bottom=2.3cm, left=2cm, right=2cm}
}

% Header/Footer
\fancypagestyle{plain}{
  \fancyhf{}
  \fancyfoot[C]{\thepage}
  \renewcommand{\headrulewidth}{0pt}
}
\pagestyle{plain}

% Custom Commands from snippet
\newcommand{\centerwarning}[1]{
  \begin{center}
    % \includegraphics{images/exclaim} % Commented out to avoid missing file error unless we create it
    \textcolor{brandred}{\textbf{#1}}
  \end{center}
}

\newtcolorbox{blockquote}[1][brandred]{
  blanker,
  borderline west={3pt}{0pt}{#1},
  left=2em,
  top=2pt,
  bottom=2pt,
  right=0pt,
  sharp corners,
  breakable
}

\newcommand{\headercenterrule}{
  \begin{center}
    \begin{tikzpicture}
      \fill [midgrey] ([xshift=-15mm, yshift=-0.2mm] current bounding box.center) rectangle ++(18mm,0.25mm);
    \end{tikzpicture}
  \end{center}
}
