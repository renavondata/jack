# reviewer freshness stream 382

- `hk_property_poi`: 735/753 windows advanced, Laplace 0.975; almost always advances across all hours, so I’ll use 945‰ for each window.
- `hkex_disclosures`: 695/751 windows advanced, Laplace 0.924; strong but not perfect, with no clear hour split in the target band, so I’ll use 930‰ for each window.
- `hkex_disclosure_interests`: 696/751 windows advanced, Laplace 0.926; same shape as disclosures and similarly strong, so I’ll use 930‰ for each window.
- `crhk_companies`: 130/745 windows advanced, Laplace 0.175; mixed record but present in every hour, so I’ll stay near the base rate at 175‰ for each window.
- `sfc_licences`: 38/746 windows advanced, Laplace 0.052; sparse overall, but it has advanced at 10Z before and not the other target hours, so I’ll use 65‰ at 10Z and 50‰ at 11Z-13Z.
- `hk_property_transactions`: 178/741 windows advanced, Laplace 0.241; mixed but meaningfully above chance, so I’ll use 240‰ for each window.
