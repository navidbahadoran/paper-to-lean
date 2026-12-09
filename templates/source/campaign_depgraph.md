# CURRENT CAMPAIGN: build the dependency graph

The statements in anchors.toml are frozen and reviewed by the author.
1. Use build-proof-dependency-graph, with the frozen anchors from anchors.toml as roots. If the skill's checker needs a frozen-anchor manifest in its own JSON format, generate source/frozen_manifest.json from anchors.toml.
2. Copy the skill's DEPGRAPH.template.md and DEPGRAPH_COVERAGE.template.md to source/DEPGRAPH.md and source/DEPGRAPH_COVERAGE.md.
3. Run all phases: specification, full inventory of the working .tex, parallel extraction by slices, a single writer merging with EDGE evidence, independent reviews of every node, one global adversarial review per theorem.
4. Run the skill's checker with --require-reviewed --require-complete-coverage --require-initial-lean-status --require-all-reachable, first with --write-dashboard, then with --check. Export source/depgraph.json with --json.
5. Write source/milestone_depgraph.md: node and edge counts, the closure size per theorem, the external results (in Mathlib or not), the SOURCE_GAP nodes, the excluded items.

Then stop. The author reads the report.
