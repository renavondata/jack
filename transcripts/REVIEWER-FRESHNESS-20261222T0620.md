# Reviewer freshness note

- hk_property_poi: 758/776 windows advanced; Laplace 0.976; overwhelmingly live, so keep p very high for every eligible hour.
- hkex_disclosures: 714/774 windows advanced; Laplace 0.921; strong live bias with no hour gap in this window set, so stay high but below hk_property_poi.
- hkex_disclosure_interests: 715/774 windows advanced; Laplace 0.923; same story as disclosures, so use a similarly high p.
- crhk_companies: 133/768 windows advanced; Laplace 0.174; mixed record, so stay near the base rate and avoid overconfidence.
- sfc_licences: 38/769 windows advanced; Laplace 0.051; sparse and surprise-prone, so keep p low, with only a small bump in historically active hours.
- hk_property_transactions: 183/764 windows advanced; Laplace 0.240; modestly live with broad hour coverage, so use a middling p near the Laplace rate.
