#!/bin/sh
# Zensical 0.1.6 escapes "&" twice in two places, so a topic such as
# "Maths & stats" comes out as "Maths &amp;amp; stats":
#   - the og:title and twitter:title tags used when a page is shared
#   - the aria-label on the previous/next links in the footer
# This puts those right in the built site. It touches only those lines, so
# article text is never changed. Run it after `zensical build`.
# Delete this script, and the workflow step that calls it, once Zensical no
# longer needs it: the script says so when it finds nothing to fix.
set -eu

site="${1:-site}"

before=$(grep -rl --include='*.html' '&amp;amp;' "$site" | wc -l)

find "$site" -name '*.html' -exec sed -i -E \
  -e '/<meta property="(og|twitter):title"/ s/&amp;amp;/\&amp;/g' \
  -e '/class="md-footer__link/ s/&amp;amp;/\&amp;/g' {} +

after=$(grep -rl --include='*.html' '&amp;amp;' "$site" | wc -l)

echo "Pages with a double-escaped ampersand: $before before, $after after"
if [ "$before" -eq 0 ]; then
  echo "Nothing to fix. Zensical may have fixed this; the script can go."
fi
