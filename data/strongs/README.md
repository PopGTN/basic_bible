# Strong's meanings in other languages

The app downloads one of these files the first time a word is looked up in
that language: they are not bundled with the app. Each is gzipped JSON. The
app downloads from a fixed commit and checks the file's size and SHA-256
(`lib/src/features/strongs/data/strongs_meanings_manifest.dart`), so after
changing a file, commit and push it, then run
`tool/strongs/write_meanings_manifest.py <commit>` and commit the manifest.

| File | Language | Content | Licence |
| --- | --- | --- | --- |
| `meanings_es.json.gz` | Spanish | UBS dictionaries: glosses and short definitions | CC BY-SA 4.0 |
| `meanings_fr.json.gz` | French | UBS dictionaries: glosses and short definitions | CC BY-SA 4.0 |
| `meanings_zh.json.gz` | Chinese (simplified) | UBS dictionaries: glosses and short definitions | CC BY-SA 4.0 |
| `meanings_de.json.gz` | German | STEPBible's glosses, machine-translated | CC BY 4.0 |

## UBS dictionaries (Spanish, French, Chinese)

Built by `tool/strongs/build_ubs_meanings.py` from
<https://github.com/ubsicap/ubs-open-license> (revision b5ec693).

> UBS Dictionary of Biblical Hebrew © United Bible Societies, 2023. Adapted
> from Semantic Dictionary of Biblical Hebrew © 2000-2023 United Bible
> Societies.
>
> UBS Dictionary of New Testament Greek, © United Bible Societies, 2023.
> Adapted from Semantic Dictionary of Biblical Greek: © United Bible Societies
> 2018-2023, which is adapted from Greek-English Lexicon of the New Testament:
> Based on Semantic Domains, Eds. J P Louw, Eugene Albert Nida © United Bible
> Societies 1988, 1989.

Licensed under the [Creative Commons Attribution-ShareAlike 4.0 International
License](https://creativecommons.org/licenses/by-sa/4.0/). These files are
adapted (only the glosses and short definitions, under Strong's numbers,
with the markup removed; the full list of changes is in
`assets/licenses/ubs_dictionaries_notice.txt`) and are licensed under the
same licence.

## German glosses

Built by `tool/strongs/build_translated_glosses.py` from
`tool/strongs/stepbible_glosses_de.tsv`: STEPBible's English glosses
(TBESH/TBESG, data created by www.STEPBible.org based on work at Tyndale
House Cambridge) machine-translated into German. Licensed under the
[Creative Commons Attribution 4.0 International
License](https://creativecommons.org/licenses/by/4.0/), like STEPBible's
data. Corrections are welcome: edit the TSV and rebuild.
