"""Attach archived bibliographic metadata and source provenance, offline.

The curated JSON is the source for research judgments. This script adds
machine-readable citations, source checksums and explicit calibration gates.
It does not generate or change numerical estimates or literature summaries.
"""

import ast
import csv
import hashlib
import json
from pathlib import Path


def read_rows(source_path):
  """Read CSV records indexed by stable study identifier."""
  with source_path.open(encoding="utf-8-sig") as stream:
    return {row["study_id"]: row for row in csv.DictReader(stream)}


def parse_date(date_value):
  """Convert a cached Crossref date object to an ISO partial date."""
  date_parts = ast.literal_eval(date_value).get("date-parts", [])
  if not date_parts:
    return None
  return "-".join(
    str(part) if index == 0 else f"{part:02d}"
    for index, part in enumerate(date_parts[0])
  )


def prepare_review(project_root):
  """Enrich a curated review using existing CSV metadata and PDF caches."""
  review_path = project_root / "data" / "literature"
  json_path = review_path / "evidence_review.json"
  review = json.loads(json_path.read_text(encoding="utf-8"))
  catalog = read_rows(review_path / "source_catalog.csv")
  metadata = read_rows(review_path / "crossref_metadata.csv")
  review["scope"]["date_rule"] = (
    "Use online-first publication when verified, otherwise the recorded "
    "journal issue date. Manuscript dates do not determine eligibility."
  )
  for study in review["studies"]:
    study_id = study["study_id"]
    source = catalog[study_id]
    if "first_publication" in study:
      study["publication_date_recorded"] = study.pop("first_publication")
    if study_id in metadata:
      citation = metadata[study_id]
      online_date = parse_date(citation["published_online"])
      print_date = parse_date(citation["published_print"])
      study["publication"] = {
        "title": citation["title"],
        "authors": citation["authors"].split("; "),
        "venue": citation["journal"],
        "publication_type": (
          "book_chapter" if study_id == "baum_snow_duranton_2025"
          else "journal_article"
        ),
        "doi": source["doi"],
        "doi_url": "https://doi.org/" + source["doi"],
        "crossref_online_date": online_date,
        "crossref_issue_date": print_date,
        "metadata_api_url": citation["api_url"],
        "metadata_accessed_at": citation["accessed_at"]
      }
      study["publication"]["status"] = "published"
      if study_id in ("asquith_2023", "mast_2023", "bratu_2023"):
        study["publication_date_recorded"] = online_date or print_date
    study.setdefault("reviewed_url", source["full_text_url"])
    if study_id == "buffalo_parking_2021":
      study["publication"]["title"] = (
        "Minus Minimums: Development Response to the Removal of Minimum "
        "Parking Requirements in Buffalo (NY)"
      )
    if study_id == "kuhlmann_2021":
      study["publication"]["title"] += (
        ": A (Very) Early Analysis of the Minneapolis 2040 Plan"
      )
    scenario_map = {
      "auckland_2023": ["missing_middle", "transit_density"],
      "auckland_supply_2026": ["missing_middle", "transit_density"],
      "auckland_rents_2026": ["missing_middle", "transit_density"],
      "sao_paulo_2026": ["transit_density"],
      "kulka_2026": ["missing_middle", "transit_density"],
      "dong_portland_2021": ["missing_middle"],
      "seattle_lowrise_2025": ["missing_middle"],
      "freemark_chicago_2019": ["transit_density", "parking"],
      "san_jose_2021": ["transit_density"],
      "brisbane_2022": ["transit_density"],
      "kuhlmann_2021": ["missing_middle"],
      "buffalo_parking_2021": ["parking"],
      "seattle_parking_2020": ["parking"],
      "parking_nine_cities_2025": ["parking"],
      "parking_preemption_2025": ["parking"]
    }
    study["scenario_relevance"] = scenario_map.get(
      study_id, ["cross_cutting"]
    )
    pdf_path = review_path / "reading_copies" / (study_id + ".pdf")
    study["reading_copy"] = None
    if pdf_path.exists():
      study["reading_copy"] = {
        "path": pdf_path.relative_to(project_root).as_posix(),
        "sha256": hashlib.sha256(pdf_path.read_bytes()).hexdigest(),
        "git_status": "ignored_local_research_copy"
      }
    study["transferability"] = (
      "Candidate evidence only. Match Pennsylvania exposure, bindingness, "
      "market demand, policy intensity, baseline and delivery horizon. "
      "Study-specific barriers are recorded in limitations."
    )
    for effect in study["estimates"]:
      context_types = {
        "descriptive", "association", "structural_counterfactual",
        "iv_supply_response", "synthesis"
      }
      limited_depths = {"abstract_only", "partial_text"}
      if study["review_depth"] in limited_depths:
        effect["calibration_status"] = "blocked_incomplete_text_review"
      elif effect["evidence_type"] in context_types:
        effect["calibration_status"] = "supporting_context_only"
      else:
        effect["calibration_status"] = "candidate_requires_transfer_review"
        if "working" in study["reviewed_version"].lower():
          effect["calibration_status"] = (
            "candidate_requires_final_version_and_transfer_review"
          )
      effect["source_url"] = study["reviewed_url"]
  review["data_dictionary"]["publication_date_recorded"] = (
    "Verified online or issue date, sometimes partial. See publication "
    "metadata and reviewed_version; not necessarily earliest online date."
  )
  json_path.write_text(
    json.dumps(review, indent=2, ensure_ascii=False) + "\n",
    encoding="utf-8"
  )


if __name__ == "__main__":
  prepare_review(Path(__file__).resolve().parents[2])
