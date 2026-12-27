# Freshness review

Windows: `2026-12-27T13:00:00Z`, `2026-12-27T14:00:00Z`, `2026-12-27T15:00:00Z`, `2026-12-27T16:00:00Z`.

- `hk_property_poi`: 824/849 advanced; Laplace 0.969; advanced in every hour, so this stays near-ceiling at `p=950` across all windows.
- `hkex_disclosures`: 776/845 advanced; Laplace 0.917; also advanced in every hour, so `p=930` is high but still below the cap.
- `hkex_disclosure_interests`: 778/845 advanced; Laplace 0.920; also advanced in every hour, so `p=930` matches the same strong but not perfect record.
- `crhk_companies`: 144/839 advanced; Laplace 0.172; every hour advanced, but the long-run rate is low, so `p=170` is the right middling level.
- `sfc_licences`: 43/839 advanced; Laplace 0.052; it has surprised the record, so stay at the floor of `p=50` for 13:00-15:00 UTC and lift slightly to `p=70` at 16:00 UTC, the hour that has advanced before.
- `hk_property_transactions`: 201/834 advanced; Laplace 0.242; broad but mixed history, so `p=250` is a cautious middle.
