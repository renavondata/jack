# Freshness Stream 278 Reasoning

- `hk_property_poi`: 653/669 windows advanced, Laplace 0.975, and it has advanced in every hour; treat 20Z/21Z/22Z as near-certain and use `p=980`.
- `hkex_disclosures`: 614/668 windows advanced, Laplace 0.918, with advances in every hour; keep it high but not maximal at `p=930`.
- `hkex_disclosure_interests`: 615/668 windows advanced, Laplace 0.919, with advances in every hour; keep it high but not maximal at `p=930`.
- `crhk_companies`: 83/662 windows advanced, Laplace 0.127, and it has advanced in every hour; stay modest despite the all-hours pattern and use `p=160`.
- `sfc_licences`: 30/663 windows advanced, Laplace 0.047, with prior hits only at 01Z, 03Z, 04Z, 07Z, 10Z, 20Z, and 23Z; the 20Z window is the best fit, while 21Z/22Z stay low at `p=60`/`p=55`.
- `hk_property_transactions`: 144/658 windows advanced, Laplace 0.220, and 20Z/21Z/22Z are all in its historically active hours; keep it middling at `p=260`/`p=255`/`p=255`.
