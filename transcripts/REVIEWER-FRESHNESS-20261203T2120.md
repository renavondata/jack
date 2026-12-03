# Freshness Forecast Reasoning

- `hk_property_poi`: 639/655 windows advanced, Laplace 0.974; it advances in every hour, including 23Z/00Z/01Z, so I’m using 980/980/980.
- `hkex_disclosures`: 601/654 windows advanced, Laplace 0.918; it advances in every hour, so I’m using 950/950/950.
- `hkex_disclosure_interests`: 602/654 windows advanced, Laplace 0.919; it advances in every hour, so I’m using 950/950/950.
- `crhk_companies`: 75/648 windows advanced, Laplace 0.117; 23Z and 01Z have prior hits but 00Z does not, so I’m using 180/90/180.
- `sfc_licences`: 28/649 windows advanced, Laplace 0.045; 23Z and 01Z have prior hits but 00Z does not, so I’m using 120/50/120.
- `hk_property_transactions`: 135/643 windows advanced, Laplace 0.211; all three hours have prior hits, so I’m using 260/260/260.
