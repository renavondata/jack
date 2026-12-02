# Freshness reasoning

- `hk_property_poi`: 614/626 advanced; Laplace 0.979; it has advanced in 05Z/06Z/07Z, so stay near-certain and cap at 950‰.
- `hkex_disclosures`: 577/625 advanced; Laplace 0.922; it has advanced in 05Z/06Z/07Z, so use a high p near the Laplace rate.
- `hkex_disclosure_interests`: 577/625 advanced; Laplace 0.922; same hour pattern as `hkex_disclosures`, so keep p high across all three windows.
- `crhk_companies`: 69/619 advanced; Laplace 0.113; it has advanced in 06Z and 07Z but not 05Z, so keep p middling and higher in the later two windows.
- `sfc_licences`: 26/620 advanced; Laplace 0.043; it has advanced only in 07Z here, but because it has surprised the record before, keep p at least 50‰.
- `hk_property_transactions`: 129/615 advanced; Laplace 0.211; it has advanced in 05Z and 07Z but not 06Z, so keep p near the Laplace rate and bias up on the hours it has advanced before.
