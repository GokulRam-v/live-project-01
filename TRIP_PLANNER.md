# Trip planner

Open Trips, select the vehicle, enter the starting battery percentage and locations, then calculate the trip. An optional tariff in rupees per kWh enables an energy cost estimate.

The planner requests road distance and duration from OSRM, then searches Open Charge Map for reported stations within roughly 5 km of the route. Results are limited to 500 stations. It selects reported compatible connectors and estimates stops using a 10% reserve and an 80% charging target. Reported power is used for a simple charging time estimate.

Range comes from the selected vehicle's catalog specification. Actual consumption, charging curves, detour roads, queues, availability and traffic can change the result. Confirm connector compatibility and station access before driving. A route marked reachable is an estimate.

The default OSRM endpoint is a public demo server for reasonable noncommercial testing. For production, configure a suitable hosted or self-hosted OSRM service using `--dart-define=OSRM_BASE_URL=https://your-routing-host`. The demo server has no uptime guarantee and its usage policy applies.

Route and station data are attributed to OSRM, OpenStreetMap contributors and Open Charge Map. Address lookup uses the device geocoder.
