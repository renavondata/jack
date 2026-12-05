# freshness stream 256

- `hk_property_poi`: 613/623 windows advanced, Laplace 0.982, and the target hours 02Z/03Z/04Z are all in its advanced set, so I used a near-ceiling p but capped at 950 because it has missed at least once.
- `hkex_disclosures`: 576/622 windows advanced, Laplace 0.925, and all three target hours are historically live, so I kept p at 925.
- `hkex_disclosure_interests`: 576/622 windows advanced, Laplace 0.925, and all three target hours are historically live, so I kept p at 925.
- `crhk_companies`: 69/616 windows advanced, Laplace 0.113, but 02Z/03Z/04Z are all in its advanced-hours cluster, so I lifted it modestly above the Laplace rate to 140.
- `sfc_licences`: 26/617 windows advanced, Laplace 0.044, with 02Z cold and 03Z/04Z historically live, so I kept the first window at the floor (50) and the later ones slightly higher at 70.
- `hk_property_transactions`: 129/612 windows advanced, Laplace 0.212, and 02Z/03Z/04Z are all in its advanced set, so I placed p just above the base rate at 230/240.
