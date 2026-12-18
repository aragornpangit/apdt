# Third-party content and licenses

This repository as a whole is distributed under MIT (see [`LICENSE`](LICENSE)). The specification baselines under `apdt-de/references/` are local copies of upstream originals, **distributed under their own licenses, not under MIT**:

| Path | Upstream source | License | Copyright |
|---|---|---|---|
| `apdt-de/references/python.md` | PEP 8 – Style Guide for Python Code | Public domain | Python Software Foundation |
| `apdt-de/references/java.md` | Google Java Style Guide | CC BY 3.0 Unported | Google LLC |
| `apdt-de/references/javascript.md` | Airbnb JavaScript Style Guide | MIT | Airbnb |
| `apdt-de/references/typescript.md` | Google TypeScript Style Guide | CC BY 3.0 Unported | Google LLC |
| `apdt-de/references/cpp.md` | Google C++ Style Guide | CC BY 3.0 Unported | Google LLC |

Each file header keeps the source URL, the retrieval date and the license; in the body only the HTML wrapping and non-http(s) links were removed, the text of the articles is unchanged. CC BY 3.0 requires attribution, so please keep the file headers and this inventory when redistributing; MIT content keeps its original license text. For the remaining files under `references/` see each file header.

For the source index and the fetching method see [`apdt-de/references/README.md`](apdt-de/references/README.md) and [`scripts/fetch-style-baselines.sh`](scripts/fetch-style-baselines.sh).

> 2026-12-14: `reverse-engineer-anything/` (the REA companion skill, [morluto/rea](https://github.com/morluto/rea) `519547d`, MIT), formerly shipped with this repo, was removed entirely by user decision; its directory, contract registration, install chain and gate/test references were deleted along with it, and no role depends on REA any more.
