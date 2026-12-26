# Freshness Stream 436 Forecasts

## Reasoning

- `hk_property_poi`: 815/840 windows advanced; Laplace 0.969; it advances in every hour, so I used 950 for all three windows.
- `hkex_disclosures`: 768/836 windows advanced; Laplace 0.918; it advances in every hour, so I used 918 for all three windows.
- `hkex_disclosure_interests`: 770/836 windows advanced; Laplace 0.920; it advances in every hour, so I used 920 for all three windows.
- `crhk_companies`: 144/830 windows advanced; Laplace 0.174; it advances in every hour, so I used 174 for all three windows.
- `sfc_licences`: 43/830 windows advanced; Laplace 0.053; 21 HKT has not advanced in the record, while 22 and 23 HKT have, so I used 50, 60, and 60.
- `hk_property_transactions`: 199/825 windows advanced; Laplace 0.242; it advances in every hour, so I used 242 for all three windows.
