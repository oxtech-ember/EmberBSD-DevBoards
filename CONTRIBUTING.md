# Contribute device development knowledge

First identify the board, module, carrier, revision and intended device function.
Check existing IDs and the implementation owner's documentation.
Add facts at the owning [knowledge layer](README.md#find-information). A shared SoC does not establish shared wiring.
Keep shared hardware loader requirements in `bootloaders/`; link each applicable board's actual boot chain to them.
DevBoards owns canonical hardware, SoC, bootloader and installation applicability, including current scoped support.
The implementing repository owns software API contracts, build commands and executable checks.
Consolidate new evidence into the existing profile. Remove superseded claims and test chronology.
Preserve source revisions and hashes; a source snapshot is not a new hardware test.

1. Copy the relevant [template](templates/board/README.md).
2. Add source records with URLs, dates, revisions and available hashes.
3. State connector numbering, voltage units, signal direction and source for every pin map.
4. Describe boot stages, controls, power requirements, driver dependencies and design transfer limits.
5. Add a configuration manifest for each reusable configuration.
6. Record checks at their actual level. Keep source, build, VM and physical results separate.
7. Run `ruby tools/validate.rb` and `ruby tools/check-validator.rb`. Inspect the rendered Markdown and changed source references.
8. Submit through the repository's configured contribution process. Include the changed facts, evidence and remaining unknowns.

For driver or package changes, follow the current rules of EmberBSD or Ports.
Keep executable checks beside that implementation and link them here.
Describe the reusable mechanism, prerequisites and limits. Keep current lab status and deployment history in the lab records.
Use bounded reference experiments to support design claims. Retain reusable results, hardware scope, inputs and applicability here; keep individual-device inventory in lab records.
For upstream contributions, follow the receiving project's rules and disclose AI assistance.

Write short English sentences with exact identifiers and units.
Keep vendor identifiers and source attribution intact.
Link original schematics and datasheets. Obtain the required rights before copying or redrawing them.
Store no credentials, private keys, device serial numbers or network addresses in shared profiles.
Do not commit firmware binaries, full device images or unredacted personal logs.

The [BSD 2-Clause License](LICENSE) applies to the original content of this repository.
It grants no rights to third-party material. Source links do not change the original material's license.
