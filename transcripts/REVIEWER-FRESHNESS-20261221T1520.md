hk_property_poi: 748/766 advanced, Laplace 0.975, and it advances in every hour bucket, so I capped it at p=950 for all three windows.
hkex_disclosures: 705/764 advanced, Laplace 0.922, with no hour skew, so I used p=923 for all three windows.
hkex_disclosure_interests: 706/764 advanced, Laplace 0.923, with no hour skew, so I used p=924 for all three windows.
crhk_companies: 133/758 advanced, Laplace 0.176, and it still hits every hour bucket, so I used p=180 for all three windows.
hk_property_transactions: 182/754 advanced, Laplace 0.242, and it also hits every hour bucket, so I used p=242 for all three windows.
sfc_licences: 38/759 advanced, Laplace 0.051, with hits only in 01,03,04,07,10,16,18,19,20,22,23Z, so I used p=52 at 17:00Z and p=64 at 18:00Z and 19:00Z.
