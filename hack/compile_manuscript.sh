#!/bin/bash
set -euo pipefail

# Concatenate source files for the editable manuscript.
 process_files() {
     for file in "$@"; do
         cat "$file"
        printf "\n\n"
     done
 }
 
# Add PDF-only page breaks between source files.
process_pdf_files() {
    for file in "$@"; do
		cat "$file"
		printf "\n\n\\\newpage\n\n"
    done
}

files=(
	FRONTMATTER.md
	Home/*.md
	Level-0/*.md
	Level-1/*.md
	Level-2/*.md
	Level-3/*.md
	Level-Null/*.md
	Field-Notes/*.md
)

# Create/overwrite manuscript.md without PDF-only LaTeX commands.
process_files "${files[@]}" |
    sed '/^[[:space:]]*\\\(frontmatter\|mainmatter\|newpage\|tableofcontents\)[[:space:]]*$/d' \
    > manuscript.md

# Keep PDF-specific markup out of manuscript.md.
pdf_manuscript=$(mktemp)
trap 'rm -f "$pdf_manuscript"' EXIT
process_pdf_files "${files[@]}" > "$pdf_manuscript"

rm -f TechnicallyMystic-v*.pdf

pandoc <(sed -e "s/VERSION_TAG/$(date +'%Y-%m-%d.0')/" -e "s/DATE/$(date +'%B %Y')/" metadata.yaml) "$pdf_manuscript" \
       -f markdown \
       -H hack/header.tex \
       -V geometry:margin=1.5in \
       -o TechnicallyMystic-v$(date +'%Y-%m-%d.0').pdf
