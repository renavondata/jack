# Freshness forecast reasoning
hk_property_poi: 815/840 windows advanced; Laplace 0.969; near-daily but not perfect, so use p=950 for A/B/C.
hkex_disclosures: 768/836 windows advanced; Laplace 0.918; strong but not perfect, so use p=920 for A/B/C.
hkex_disclosure_interests: 770/836 windows advanced; Laplace 0.920; strong but not perfect, so use p=920 for A/B/C.
crhk_companies: 144/830 windows advanced; Laplace 0.174; mixed but recurrent across all hours, so use p=175 for A/B/C.
sfc_licences: 43/830 windows advanced; Laplace 0.053; sparse and hour-sensitive, with 01Z and 03Z historically active but 02Z not, so use p=60/50/60 for A/B/C.
hk_property_transactions: 199/825 windows advanced; Laplace 0.242; mixed but steadier than the sparse series, so use p=240 for A/B/C.
