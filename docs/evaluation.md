---
hide:
  - toc
---

# Evaluation

Dhscanner believes in publishing its performance on *real-life* codebases.
Even when the false positive rate is suboptimal, and the scan is long
( 48 minutes on Grafana, arrgghh ... we're working on it ! ). We are always looking for collaborators to
help us improve the tradeoffs between *running time*, *precision* and *LLM cost*.

<div class="scans" markdown>

| Repository ( stars[^stars] ) | Language | Framework | Vulnerabilities | FP[^fp] | Files | Time[^time] | Cost[^cost] | Endpoints |
|---|---|---|:---:|:---:|:---:|---|---|---|
| [nopCommerce][nopcommerce] ( 10.2k ) | C# | asp.net | 1[^nop]<sup>,</sup>[^disclosed] ( [#8469][nop8469] ) | 26 | 4,119 | 21 min | $0.14 | 882 |
| [DocuSeal][docuseal] ( 19.4k ) | Ruby | rails | - | 13 | 521 | 2 min | $0.05 | 228 |
| [NetBox][netbox] ( 22.2k ) | Python | django | - | 5 | 1,183 | 2 min | $0.01 | 44 |
| [Grafana][grafana] ( 78.7k ) | Go | | - | 23 | 3,720 | 48 min | $0.08 | 258 |
| [ThingsBoard][thingsboard] ( 22.8k ) | Java | spring | - | 12 | 5,521 | 28 min | $0.07 | 959 |
| [Ghost][ghost] ( 56.1k ) | JavaScript | express | - | 4 | 1,339 | 3 min | $0.01 | 226 |
| [Immich][immich] ( 124k ) | TypeScript | nestjs | - | 18 | 781 | 12 min | $0.12 | 381 |

</div>

[nopcommerce]: https://github.com/nopSolutions/nopCommerce
[docuseal]: https://github.com/docusealco/docuseal
[netbox]: https://github.com/netbox-community/netbox
[grafana]: https://github.com/grafana/grafana
[thingsboard]: https://github.com/thingsboard/thingsboard
[ghost]: https://github.com/TryGhost/Ghost
[immich]: https://github.com/immich-app/immich
[nop8469]: https://github.com/nopSolutions/nopCommerce/issues/8469

[^stars]: GitHub stars ( see [here](https://docs.github.com/en/get-started/exploring-projects-on-github/saving-repositories-with-stars) ).
[^fp]: False positives found in the scan.
[^time]: Measured on a laptop: Intel Core i9-13900H, 32 GB RAM.
[^cost]: Evaluated from the token consumption of the model used.
[^nop]: Path traversal, arbitrary file write.
[^disclosed]: Responsibly disclosed to vendor.
