# Freshness stream 341

- hk_property_poi: 698/714 windows advanced; every UTC hour has hits, so keep p high but under the 950 cap.
- hkex_disclosures: 658/712 windows advanced; all hours hit, so use a very high p in the low 900s.
- hkex_disclosure_interests: 659/712 windows advanced; all hours hit, so use a very high p in the mid 900s.
- crhk_companies: 109/706 windows advanced; every UTC hour hits but the overall rate is only 15.5%, so stay near the Laplace rate.
- hk_property_transactions: 167/702 windows advanced; most hours hit, including 23Z/00Z/01Z, so stay near the Laplace rate around 240‰.
- sfc_licences: 33/707 windows advanced; sparse hits overall, but 23Z and 01Z are hit hours while 00Z is not, so use a modest lift for the hit hours and stay near floor for 00Z.
