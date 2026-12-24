# Freshness Stream 422 Forecasts

## Reasoning

- `hk_property_poi`: 790/812 advanced overall; the record is nearly saturated across all hours, so keep both windows near the ceiling but under the 950‰ cap.
- `hkex_disclosures`: 743/808 advanced overall; strong and flat across hours, so keep both windows high and just below the top.
- `hkex_disclosure_interests`: 745/808 advanced overall; same shape as disclosures, so use the same high-but-capped treatment.
- `crhk_companies`: 140/803 advanced overall; mixed but present in every hour, so stay near the Laplace rate rather than forcing it low or high.
- `sfc_licences`: 42/803 advanced overall; sparse record, and 05/06 HKT are outside the hours that have shown advance, so keep the forecasts near the low end but above 50‰.
- `hk_property_transactions`: 194/798 advanced overall; middling but present in every hour, so keep both windows modest and near the pooled rate.
