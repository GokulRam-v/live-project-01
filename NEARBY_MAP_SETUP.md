# Nearby charging map

Home uses OpenStreetMap tiles through `flutter_map` and fetches nearby stations
from Open Charge Map. Google Maps is not required.

## Run locally

The Open Charge Map key is stored in the ignored local file
`.tool_state/nearby.json`. Run

```powershell
.\run_android.ps1
```

Or use Flutter directly

```powershell
flutter run --dart-define-from-file=.tool_state/nearby.json
```

To build an ARM64 release APK with the same key, configure your Android
release signing key and run

```powershell
flutter build apk --release --target-platform android-arm64 --dart-define-from-file=.tool_state/nearby.json
```

The local JSON contains `OPEN_CHARGE_MAP_API_KEY`. Register an application
in your Open Charge Map profile if you need another key. Mobile build keys
can be extracted, so use a rate-limited server proxy for production.

## Map and pricing

Location permission is requested to find up to 100 stations within 20 km.
Tap View Details for the station page, reported tariffs and verification dates.
Directions opens Google Maps through a public URL without an API key.
Refresh to update the search around the current position.

Open Charge Map supplies reported usage-cost text when available. An energy
estimate is shown for a single explicit INR/kWh rate. It excludes other fees
and taxes. Real-time prices and availability require an operator feed.

The other booking, charging and station-list screens still use demo data.

Public OpenStreetMap tiles are best-effort and subject to the
[tile usage policy](https://operations.osmfoundation.org/policies/tiles/).
The app displays attribution and identifies its tile requests. Do not bulk
download tiles. For high traffic, use a suitable hosted or self-hosted tile
service. `MAP_TILE_URL` can override the tile URL at build time.
