"""Convert the supplied Indian charger CSV to a compact Flutter JSON asset."""

import csv
import json
import sys
from pathlib import Path


def main() -> None:
    if len(sys.argv) != 3:
        raise SystemExit(
            "Usage: python tooling/convert_india_stations.py INPUT.csv OUTPUT.json"
        )

    source = Path(sys.argv[1])
    output = Path(sys.argv[2])
    stations = []
    invalid_coordinates = 0
    duplicate_rows = 0
    seen = set()

    with source.open("r", encoding="utf-8-sig", newline="") as stream:
        for index, row in enumerate(csv.DictReader(stream), start=1):
            try:
                latitude = float(row.get("Latitude", ""))
                longitude = float(row.get("Longitude", ""))
                if not (-90 <= latitude <= 90 and -180 <= longitude <= 180):
                    raise ValueError("coordinates out of range")
            except (TypeError, ValueError):
                invalid_coordinates += 1
                continue

            try:
                power = float(row.get("Charger Rating", ""))
                if power <= 0:
                    power = None
            except (TypeError, ValueError):
                power = None

            try:
                count = int(float(row.get("No. of Connector", "")))
                if count < 0:
                    count = None
            except (TypeError, ValueError):
                count = None

            duplicate_key = (
                (row.get("CPO Name") or "").strip().casefold(),
                (row.get("Location") or "").strip().casefold(),
                latitude,
                longitude,
                (row.get("Types of Chargers Installed/Connector") or "")
                .strip()
                .casefold(),
                power,
                count,
            )
            if duplicate_key in seen:
                duplicate_rows += 1
                continue
            seen.add(duplicate_key)

            stations.append(
                [
                    index,
                    (row.get("CPO Name") or "Unknown operator").strip(),
                    (row.get("State") or "").strip(),
                    (row.get("District") or "").strip(),
                    (row.get("City/Village") or "").strip(),
                    (row.get("Location") or "").strip(),
                    latitude,
                    longitude,
                    (
                        row.get("Types of Chargers Installed/Connector") or ""
                    ).strip(),
                    power,
                    count,
                ]
            )

    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text(
        json.dumps(stations, ensure_ascii=False, separators=(",", ":")),
        encoding="utf-8",
    )
    print(
        f"Wrote {len(stations):,} stations to {output}; "
        f"skipped {invalid_coordinates:,} rows without valid coordinates and "
        f"{duplicate_rows:,} exact duplicates."
    )


if __name__ == "__main__":
    main()
