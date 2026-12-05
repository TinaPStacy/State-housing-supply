"""Retrieve publication metadata and optional public PDFs for the review.

Run from the repository root. PDFs and extracted text are local, ignored
reading copies. Crossref API responses are flattened to CSV, not used as
substitutes for reading papers. No authentication or paywall bypass is used.
"""

import argparse
import csv
import hashlib
import json
import time
import urllib.parse
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

from pypdf import PdfReader


def retrieve_url(source_url):
  """Fetch a public source with a finite timeout and descriptive agent."""
  request = urllib.request.Request(
    source_url,
    headers={"User-Agent": "StateHousingLiteratureReview/1.0"}
  )
  with urllib.request.urlopen(request, timeout=45) as response:
    return response.read(), response.geturl()


def write_csv(destination, records, field_names):
  """Write a stable UTF-8 CSV, including headers for empty results."""
  with destination.open("w", newline="", encoding="utf-8") as stream:
    writer = csv.DictWriter(stream, fieldnames=field_names)
    writer.writeheader()
    writer.writerows(records)


def main():
  """Archive API metadata and optionally retrieve reading copies."""
  parser = argparse.ArgumentParser(description=__doc__)
  parser.add_argument("--pdfs", action="store_true")
  parser.add_argument("--only", default="")
  arguments = parser.parse_args()
  project_root = Path(__file__).resolve().parents[2]
  review_path = project_root / "data" / "literature"
  cache_path = review_path / "reading_copies"
  cache_path.mkdir(parents=True, exist_ok=True)
  catalog = list(csv.DictReader(
    (review_path / "source_catalog.csv").open(encoding="utf-8-sig")
  ))
  manifest_path = review_path / "retrieval_manifest.csv"
  previous_records = {}
  if manifest_path.exists():
    previous_records = {
      row["study_id"]: row for row in csv.DictReader(
        manifest_path.open(encoding="utf-8-sig")
      )
    }
  metadata_path = review_path / "crossref_metadata.csv"
  metadata_records = {}
  if metadata_path.exists():
    metadata_records = {
      row["study_id"]: row for row in csv.DictReader(
        metadata_path.open(encoding="utf-8-sig")
      )
    }
  for source in catalog:
    study_id = source["study_id"]
    if arguments.only and study_id not in arguments.only.split(","):
      continue
    accessed_at = datetime.now(timezone.utc).isoformat()
    record = previous_records.get(study_id, {})
    record.update({"study_id": study_id, "accessed_at": accessed_at})
    if source["doi"] and study_id not in metadata_records:
      endpoint = "https://api.crossref.org/works/" + urllib.parse.quote(
        source["doi"], safe=""
      )
      try:
        payload, resolved_url = retrieve_url(endpoint)
        metadata = json.loads(payload)["message"]
        metadata_records[study_id] = {
          "study_id": study_id,
          "doi": metadata.get("DOI", ""),
          "title": " | ".join(metadata.get("title", [])),
          "journal": " | ".join(metadata.get("container-title", [])),
          "authors": "; ".join(
            author.get("given", "") + " " + author.get("family", "")
            for author in metadata.get("author", [])
          ),
          "published_online": str(metadata.get("published-online", {})),
          "published_print": str(metadata.get("published-print", {})),
          "license_metadata": json.dumps(metadata.get("license", [])),
          "api_url": resolved_url,
          "accessed_at": accessed_at,
          "response_sha256": hashlib.sha256(payload).hexdigest()
        }
        record["metadata_status"] = "retrieved"
      except Exception as error:
        record["metadata_status"] = str(error)
      time.sleep(0.2)
    if arguments.pdfs and source["full_text_url"]:
      pdf_path = cache_path / (study_id + ".pdf")
      try:
        if not pdf_path.exists():
          payload, resolved_url = retrieve_url(source["full_text_url"])
          if not payload.startswith(b"%PDF"):
            raise ValueError("Response is not a PDF")
          pdf_path.write_bytes(payload)
          record["resolved_pdf_url"] = resolved_url
        reader = PdfReader(pdf_path)
        pages = [page.extract_text() or "" for page in reader.pages]
        text_path = cache_path / (study_id + ".txt")
        text_path.write_text("\n\n".join(
          f"[PDF page {index + 1}]\n{page}"
          for index, page in enumerate(pages)
        ), encoding="utf-8")
        record.update({
          "pdf_status": "retrieved",
          "local_pdf": pdf_path.relative_to(project_root).as_posix(),
          "pdf_sha256": hashlib.sha256(pdf_path.read_bytes()).hexdigest(),
          "pdf_pages": len(pages),
          "text_characters": sum(map(len, pages))
        })
      except Exception as error:
        record["pdf_status"] = str(error)
    previous_records[study_id] = record
    print(study_id, record.get("pdf_status", "metadata only"), flush=True)
    write_csv(manifest_path, list(previous_records.values()), [
      "study_id", "accessed_at", "metadata_status", "pdf_status",
      "resolved_pdf_url", "local_pdf", "pdf_sha256", "pdf_pages",
      "text_characters"
    ])
    write_csv(metadata_path, list(metadata_records.values()), [
      "study_id", "doi", "title", "journal", "authors",
      "published_online", "published_print", "license_metadata",
      "api_url", "accessed_at", "response_sha256"
    ])


if __name__ == "__main__":
  main()
