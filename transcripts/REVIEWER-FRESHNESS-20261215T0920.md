# Freshness reasoning
- hk_property_poi: 713/729 windows advanced; Laplace 0.977; it has missed 16 times but still advances in every hour, so keep p high but capped at 950.
- hkex_disclosures: 673/727 windows advanced; Laplace 0.925; it is broadly hot across all hours, so stay near the Laplace rate at 930.
- hkex_disclosure_interests: 674/727 windows advanced; Laplace 0.926; same shape as hkex_disclosures, so stay near the Laplace rate at 930.
- crhk_companies: 117/721 windows advanced; Laplace 0.163; it advances in every hour but rarely overall, so keep p middling-low at 170.
- sfc_licences: 33/722 windows advanced; Laplace 0.047; it is sparse and only shows up in selected hours, so use the floor-ish 50 to 60 band.
- hk_property_transactions: 168/717 windows advanced; Laplace 0.235; it is active in the late-day hours we are forecasting, so keep p around 240.
