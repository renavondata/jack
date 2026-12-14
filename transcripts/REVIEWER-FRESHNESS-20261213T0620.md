# Freshness Stream 336

- hk_property_poi: 692/708 advanced; Laplace 0.976; every hour in the record advanced, so I used p=950 for all three windows.
- hkex_disclosures: 652/706 advanced; Laplace 0.922; every hour in the record advanced, so I held p=925 across all three windows.
- hkex_disclosure_interests: 653/706 advanced; Laplace 0.924; every hour in the record advanced, so I held p=925 across all three windows.
- crhk_companies: 106/700 advanced; Laplace 0.152; the record is low but present in every hour, so I used p=150 across all three windows.
- sfc_licences: 33/701 advanced; Laplace 0.048; the record is sparse and misses 08Z/09Z but includes 10Z, so I used p=50 for 08Z/09Z and p=90 for 10Z.
- hk_property_transactions: 164/696 advanced; Laplace 0.236; the record advances in 08Z/09Z/10Z, so I used p=240 across all three windows.
