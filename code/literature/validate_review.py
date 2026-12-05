"""Validate research provenance and JSON-to-CSV integrity, offline."""

import csv
import hashlib
import json
import math
from collections import Counter
from datetime import date
from pathlib import Path


def validate_review(project_root):
  """Fail on ambiguous values, broken joins or accidental calibration."""
  review_path = project_root / "data" / "literature"
  review = json.loads(
    (review_path / "evidence_review.json").read_text(encoding="utf-8")
  )
  studies = review["studies"]
  study_ids = [study["study_id"] for study in studies]
  assert len(study_ids) == len(set(study_ids)), "Duplicate study ID"
  with (review_path / "source_catalog.csv").open(encoding="utf-8-sig") as f:
    catalog = {row["study_id"]: row for row in csv.DictReader(f)}
  assert set(study_ids) == set(catalog), "Catalog and review differ"
  parameter_ids = {
    parameter["parameter_id"]
    for parameter in review["parameter_requirements"]
  }
  for parameter in review["parameter_requirements"]:
    assert set(parameter["study_ids"]).issubset(study_ids)

  evidence_types = {
    "quasi_experimental", "structural_counterfactual",
    "iv_supply_response", "descriptive", "association", "synthesis"
  }
  effects = []
  for study in studies:
    for field in (
      "publication", "publication_date_recorded", "reviewed_url",
      "reviewed_version", "review_depth", "design", "summary",
      "limitations", "transferability", "scenario_relevance"
    ):
      assert study.get(field), (study["study_id"], field)
    assert study["reviewed_url"].startswith("https://")
    publication_year = int(study["publication_date_recorded"][:4])
    assert 2016 <= publication_year <= 2026
    if len(study["publication_date_recorded"]) == 10:
      recorded_date = date.fromisoformat(study["publication_date_recorded"])
      assert date(2016, 10, 25) <= recorded_date <= date(2026, 10, 25)
    assert study["publication"]["title"]
    assert study["publication"]["authors"]
    assert study["publication"]["venue"]
    assert (
      study["publication"].get("doi") == catalog[study["study_id"]]["doi"]
      or not catalog[study["study_id"]]["doi"]
    )
    reading_copy = study["reading_copy"]
    if reading_copy:
      pdf_path = (project_root / reading_copy["path"]).resolve()
      assert pdf_path.is_relative_to(review_path.resolve())
      assert pdf_path.read_bytes().startswith(b"%PDF")
      assert (
        hashlib.sha256(pdf_path.read_bytes()).hexdigest()
        == reading_copy["sha256"]
      )
    for effect in study["estimates"]:
      assert effect["parameter_role"] in parameter_ids
      assert effect["evidence_type"] in evidence_types
      assert effect["selected_for_model"] is False
      assert effect["unit"] and effect["denominator"]
      assert effect["source_locator"] and effect["source_url"]
      assert effect["uncertainty"]["status"]
      assert effect["calibration_status"]
      assert effect["value"] is None or (
        isinstance(effect["value"], (int, float))
        and math.isfinite(effect["value"])
      )
      if "range" in effect:
        assert len(effect["range"]) == 2
        assert effect["range"][0] <= effect["range"][1]
        assert effect["range_type"]
      if "confidence_interval" in effect["uncertainty"]:
        lower, upper = effect["uncertainty"]["confidence_interval"]
        assert lower <= upper
        assert 0 < effect["uncertainty"]["confidence_level"] < 1
      if study["review_depth"] in {"abstract_only", "partial_text"}:
        assert effect["calibration_status"].startswith("blocked_")
      effects.append(effect)
  effect_ids = [effect["effect_id"] for effect in effects]
  assert len(effect_ids) == len(set(effect_ids)), "Duplicate effect ID"
  derived_effect = next(
    effect for effect in effects
    if effect["effect_id"] == "dong_2021_development"
  )
  assert math.isclose(derived_effect["value"], 100 * (111 - 58) / 2197)
  assert derived_effect["unit"] == "percentage_points"
  assert derived_effect["derivation"]
  with (review_path / "evidence_to_parameter.csv").open(
    encoding="utf-8-sig", newline=""
  ) as stream:
    exported = {row["effect_id"]: row for row in csv.DictReader(stream)}
  assert set(exported) == set(effect_ids), "CSV effects differ from JSON"
  for effect in effects:
    row = exported[effect["effect_id"]]
    assert row["source_url"] == effect["source_url"]
    assert row["parameter_id"] == effect["parameter_role"]
    assert row["unit"] == effect["unit"]
    assert row["selected_for_model"] == "FALSE"
    if effect["value"] is None:
      assert row["value"] == "", "Missing value became a numeric value"
    else:
      assert math.isclose(float(row["value"]), effect["value"])
  with (review_path / "study_inventory.csv").open(
    encoding="utf-8-sig", newline=""
  ) as stream:
    inventory = list(csv.DictReader(stream))
  assert {row["study_id"] for row in inventory} == set(study_ids)
  counts = Counter(study["review_depth"] for study in studies)
  print(f"Validated {len(studies)} studies and {len(effects)} evidence rows.")
  print("Review depth:", dict(counts))
  print("Cached PDFs:", sum(bool(s["reading_copy"]) for s in studies))
  print("All model selections remain false; no parameters were calibrated.")


if __name__ == "__main__":
  validate_review(Path(__file__).resolve().parents[2])
