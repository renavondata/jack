# Freshness Stream 446 Forecasts

## Reasoning

- `hk_property_poi`: 827/852 windows advanced; Laplace 0.970; advanced at every hour, so keep p at the ceiling, 950‰, across 20Z, 21Z, and 22Z.
- `hkex_disclosures`: 779/848 windows advanced; Laplace 0.918; advanced at every hour, so keep p high at 950‰ across all three windows.
- `hkex_disclosure_interests`: 781/848 windows advanced; Laplace 0.920; advanced at every hour, so keep p high at 950‰ across all three windows.
- `crhk_companies`: 144/842 windows advanced; Laplace 0.172; advanced at every hour, but far less often overall, so stay near the Laplace rate at 180‰ across all three windows.
- `sfc_licences`: 43/842 windows advanced; Laplace 0.052; advanced at 01Z, 03Z, 04Z, 07Z, 09Z, 10Z, 16Z, 18Z, 19Z, 20Z, 22Z, and 23Z, so bias up for 20Z and 22Z and keep 21Z lower.
- `hk_property_transactions`: 201/837 windows advanced; Laplace 0.241; advanced at every hour, so keep p moderate at 260‰ across all three windows.
