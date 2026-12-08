# Geographical Origin of Music

Creator and dataset citation as listed by UCI  
Zhou, F. (2014). *Geographical Origin of Music* [Dataset]. UCI Machine Learning Repository. <https://doi.org/10.24432/C5VK5D>

Retrieved on 2026-12-04 from the [UCI dataset page](https://archive.ics.uci.edu/dataset/315/geographical+original+of+music) using its [official ZIP download](https://archive.ics.uci.edu/static/public/315/geographical%2Boriginal%2Bof%2Bmusic.zip). License is [Creative Commons Attribution 4.0 International](https://creativecommons.org/licenses/by/4.0/).

| Original filename | Documented layout |
|---|---|
| `default_features_1059_tracks.txt` | 68 audio columns, latitude, longitude |
| `default_plus_chromatic_features_1059_tracks.txt` | 116 audio columns, latitude, longitude |

The two original headerless, comma-separated tables were extracted byte for byte. No project transformations were applied. Archive metadata and unrelated entries were omitted.

## Verified layout and alignment

The audit compared all 1,059 rows in source order, using only audio columns.

| Baseline audio columns | Exact matches in expanded audio columns |
|---|---|
| 1–17 | 1–17 |
| 18–34 | 30–46 |
| 35–51 | 59–75 |
| 52–68 | 88–104 |

All 68 matches were unique and distinct. Selecting them in baseline feature
order reproduces all 1,059 unique baseline audio vectors exactly. The remaining
expanded audio columns are 18–29, 47–58, 76–87, and 105–116. UCI describes
the added features as chromatic. The audit verifies their positions, and
individual feature names and meanings remain unverified.
