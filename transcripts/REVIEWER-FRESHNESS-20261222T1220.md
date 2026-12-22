Freshness stream 404 review note.

Windows queued: 2026-12-22T14:00:00Z, 2026-12-22T15:00:00Z, 2026-12-22T16:00:00Z.

- hk_property_poi: 760/778 windows advanced; Laplace 0.976; it is active across all 24 hours, so keep it very high at p=980 for all three windows.
- hkex_disclosures: 716/776 windows advanced; Laplace 0.922; also active across all 24 hours, but a touch below hk_property_poi, so use p=930 throughout.
- hkex_disclosure_interests: 717/776 windows advanced; Laplace 0.923; same pattern as hkex_disclosures, so use p=930 throughout.
- crhk_companies: 133/770 windows advanced; Laplace 0.174; it has surprised the record at least once but stays middling, so keep it near the base rate at p=180 throughout.
- sfc_licences: 39/771 windows advanced; Laplace 0.052; it is sparse and only spikes in a few hours (01Z, 03Z, 04Z, 07Z, 10Z, 16Z, 18Z, 19Z, 20Z, 22Z, 23Z), so stay low at p=55 for 14Z and 15Z, then p=70 for 16Z.
- hk_property_transactions: 183/766 windows advanced; Laplace 0.240; active across all 24 hours and near its Laplace rate, so use p=240 throughout.
