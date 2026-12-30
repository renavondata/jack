# Freshness stream 465

- `hk_property_poi`: 854/881 windows advanced; Laplace 0.968. Near-certain and broad across the day, so I use `p=950`.
- `hkex_disclosures`: 800/877 windows advanced; Laplace 0.911. Strongly positive, so I keep `p=950`.
- `hkex_disclosure_interests`: 803/877 windows advanced; Laplace 0.915. Also strongly positive, so I keep `p=950`.
- `crhk_companies`: 146/871 windows advanced; Laplace 0.168. Mixed but active in every hour, so I stay near the empirical rate at `p=170`.
- `sfc_licences`: 44/871 windows advanced; Laplace 0.052. Sparse overall, with hits in the 04Z and 07Z hours that match this session's outer windows, so I use `p=80` there and `p=60` on the middle hours.
- `hk_property_transactions`: 204/866 windows advanced; Laplace 0.236. Moderate and recurring, so I use `p=240`.
