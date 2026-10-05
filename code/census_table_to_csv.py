"""Archive Census worksheet values as CSV without storing Excel files.

Uses only Python's standard library. Source bytes are read in memory.
The raw CSV retains worksheet rows, headers, and source notes.
"""
import csv
import hashlib
import io
import pathlib
import sys
import urllib.request
import xml.etree.ElementTree as xml
import zipfile
from datetime import datetime, timezone


def archive_table(source_url, destination):
  """Download an official table and preserve its first worksheet values."""
  if not source_url.startswith("https://www2.census.gov/"):
    raise ValueError("Expected an official Census source")
  with urllib.request.urlopen(source_url, timeout=60) as response:
    source_bytes = response.read()
  namespace = {"s": "http://schemas.openxmlformats.org/spreadsheetml/2006/main"}
  with zipfile.ZipFile(io.BytesIO(source_bytes)) as workbook:
    strings = []
    if "xl/sharedStrings.xml" in workbook.namelist():
      root = xml.fromstring(workbook.read("xl/sharedStrings.xml"))
      strings = ["".join(item.itertext()) for item in root]
    sheet = xml.fromstring(workbook.read("xl/worksheets/sheet1.xml"))
    rows = []
    for row in sheet.findall("s:sheetData/s:row", namespace):
      values = []
      for cell in row.findall("s:c", namespace):
        column = 0
        for letter in cell.attrib["r"]:
          if not letter.isalpha():
            break
          column = column * 26 + ord(letter.upper()) - ord("A") + 1
        while len(values) < column:
          values.append("")
        value = cell.find("s:v", namespace)
        text = "" if value is None else value.text
        if cell.attrib.get("t") == "s":
          text = strings[int(text)]
        elif cell.attrib.get("t") == "inlineStr":
          text = "".join(cell.find("s:is", namespace).itertext())
        if cell.find("s:f", namespace) is not None and value is None:
          raise ValueError("Formula has no cached value")
        values[column - 1] = text
      rows.append(values)
  width = max(map(len, rows))
  destination = pathlib.Path(destination)
  with destination.open("w", newline="", encoding="utf-8") as output:
    writer = csv.writer(output)
    writer.writerows(row + [""] * (width - len(row)) for row in rows)
  with destination.with_suffix(".metadata.csv").open(
      "w", newline="", encoding="utf-8") as output:
    writer = csv.writer(output)
    writer.writerow(["source_url", "source_filename", "retrieved_utc",
                     "source_sha256", "csv_md5", "stored_format"])
    writer.writerow([source_url, source_url.rsplit("/", 1)[-1],
                     datetime.now(timezone.utc).isoformat(),
                     hashlib.sha256(source_bytes).hexdigest(),
                     hashlib.md5(destination.read_bytes()).hexdigest(),
                     "CSV conversion of first worksheet; no Excel stored"])


if __name__ == "__main__":
  archive_table(sys.argv[1], sys.argv[2])
