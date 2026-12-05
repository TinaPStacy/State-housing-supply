"""List public download links on an author or institutional source page."""

import html
import re
import sys
import urllib.request

for source_url in sys.argv[1:]:
  print(source_url, flush=True)
  try:
    with urllib.request.urlopen(source_url, timeout=30) as response:
      document = response.read().decode("utf-8", errors="replace")
    links = re.findall(r'href=[\"\']([^\"\']+)', document)
    for link in links:
      if any(term in link.lower() for term in (
        "dropbox", ".pdf", "village", "parking", "minimum", "rgstatic"
      )):
        print(html.unescape(link), flush=True)
  except Exception as error:
    print(str(error), flush=True)
