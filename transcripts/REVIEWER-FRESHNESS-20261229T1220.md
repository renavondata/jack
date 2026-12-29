# Freshness stream 460

- `hk_property_poi`: 846/873 windows advanced; Laplace 0.968. It is near-certain and has advanced across the full day, so I use `p=950`.
- `hkex_disclosures`: 793/869 windows advanced; Laplace 0.912. Strongly positive and broadly distributed, so I use `p=950`.
- `hkex_disclosure_interests`: 796/869 windows advanced; Laplace 0.915. Also strongly positive, so I use `p=950`.
- `crhk_companies`: 146/863 windows advanced; Laplace 0.170. Mixed but clearly active, so I stay near the empirical rate at `p=170`.
- `sfc_licences`: 44/863 windows advanced; Laplace 0.052. Sparse with hour hits at 01Z, 03Z, 04Z, 07Z, 09Z, 10Z, 16Z, 18Z, 19Z, 20Z, 22Z, and 23Z, so I keep a low-but-not-minimal `p=80`.
- `hk_property_transactions`: 204/858 windows advanced; Laplace 0.238. Moderate and recurring, so I use `p=240`.
