# Freshness stream 467

- `hk_property_poi`: 856/883 windows advanced; Laplace 0.968; it is near-certain across all hours, so I keep it at `p=950`.
- `hkex_disclosures`: 802/879 windows advanced; Laplace 0.911; strong and broad, so I keep it high at `p=930`.
- `hkex_disclosure_interests`: 805/879 windows advanced; Laplace 0.915; similarly strong and broad, so I keep it high at `p=930`.
- `crhk_companies`: 146/873 windows advanced; Laplace 0.168; mixed but active in every hour, so I stay near the empirical rate at `p=170`.
- `sfc_licences`: 45/873 windows advanced; Laplace 0.053; sparse with hits at 01Z, 03Z, 04Z, 07Z, 09Z, 10Z, 16Z, 18Z, 19Z, 20Z, 22Z, and 23Z, so I keep it low at `p=70`.
- `hk_property_transactions`: 205/868 windows advanced; Laplace 0.237; moderate and recurring, so I keep it near the rate at `p=240`.
