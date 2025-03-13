#!/usr/bin/env bash
set -o pipefail

COLOR_GREEN="\e[32m"
COLOR_RESET="\e[39m"

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
MERMAID_CLI="$PROJECT_ROOT/node_modules/.bin/mmdc"
ARCHITECTURE_DOC="$PROJECT_ROOT/doc/development/architecture.md"
ARCHITECTURE_DIAGRAM_OUTPUT="$PROJECT_ROOT/doc/development/img/architecture_diagram.png"

# shellcheck disable=2059
printf "${COLOR_GREEN}INFO: Creating PNGs from the mermaid diagrams in 'doc/development/architecture.md'...${COLOR_RESET}\n"
"$MERMAID_CLI" -i "$ARCHITECTURE_DOC" -o "$ARCHITECTURE_DIAGRAM_OUTPUT" -b transparent

# shellcheck disable=2059
printf "${COLOR_GREEN}INFO: Compressing the created images...${COLOR_RESET}\n"
"$PROJECT_ROOT/bin/pngquant" compress "$PROJECT_ROOT"/doc/development/img/architecture_diagram-*.png
