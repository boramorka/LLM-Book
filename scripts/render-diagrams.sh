#!/bin/bash
# Renders every docs/**/diagrams/*.puml to an SVG next to it.
# Needs PlantUML 1.2026.10 or newer (older releases reject ":step; <<#color>>").
#
#   ./scripts/render-diagrams.sh                      # uses `plantuml` from PATH
#   PLANTUML_JAR=/path/to/plantuml.jar ./scripts/render-diagrams.sh
set -euo pipefail
cd "$(dirname "$0")/.."

if [ -n "${PLANTUML_JAR:-}" ]; then
  plantuml_cmd=(java -Djava.awt.headless=true -jar "$PLANTUML_JAR")
else
  plantuml_cmd=(plantuml)
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
# Show "<<<" literally instead of turning it into guillemets.
echo 'skinparam guillemet false' > "$tmp/web.cfg"

find docs -path '*/diagrams/*.puml' | sort | while read -r src; do
  # "scale N" is only needed for print; on the web it makes diagrams oversized.
  sed -E '/^scale [0-9.]+$/d' "$src" > "$tmp/diagram.puml"
  "${plantuml_cmd[@]}" -charset UTF-8 -config "$tmp/web.cfg" -tsvg -pipe \
    < "$tmp/diagram.puml" > "$tmp/diagram.svg" || { echo "Failed: $src" >&2; exit 1; }
  mv "$tmp/diagram.svg" "${src%.puml}.svg"
  echo "Rendered ${src%.puml}.svg"
done
