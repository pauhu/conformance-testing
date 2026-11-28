# Pauhu Conformance Testing

Conformance testing method: list the clauses, tie each test to a clause, fail tests first, publish results with their versions and record interoperability events. Free developer key via GitHub.

This repository is a base pack: the open method in [METHOD.md](METHOD.md), plus everything an AI coding assistant needs to connect to the Pauhu demo backend over MCP. Fork it and build your own expansion pack.

## Quickstart

1. Get a free Pauhu developer key by signing in with GitHub at https://api.pauhu.ai/v1/dev/github/start (terms: https://pauhu.dev/developer-terms/). Free, 90 days, 50 requests a day (reset 00:00 UTC), at most 5 a minute.
2. Set it in your own environment: `export PAUHU_DEV_KEY=...`
3. Run one example: `bash examples/quickstart.sh`, `node examples/quickstart.mjs` or `python3 examples/quickstart.py`. Without a key, each stops and says where to get one.
4. To connect an AI assistant, use `examples/mcp-config.json` or `server.json`. Instructions for agents are in [AGENTS.md](AGENTS.md).

## The Method

[METHOD.md](METHOD.md) is a step-by-step method you can run with your own tools, with checkable acceptance criteria and what each check does and does not prove.

## Utensils
Empty templates and checks for the files the method names. Every check exits 0 on pass and 1 on fail with one reason line.

- `clauses.tsv`: one row per clause (identifier, keyword, level, classification reason, specification version).
- `tests/`: one test file per clause group, each test naming its clause identifier.
- `wrong-impls/`: planted wrong implementations, one per failure type.
- `runs/`: one run record per execution (versions, commit, date, results).
- `interop/`: one record per interoperability event (parties, date, suite version, results).
- `defects.tsv`: failing mandatory clauses, with owner and status.
- `gaps.tsv`: clauses with no test, with owner and reason.
- `published/`: the published results, each with its three versions and commit.
- `checks/check-clauses.sh`: fails a clause row with a blank identifier, level, classification reason or specification version.
- `checks/check-clause-test-map.sh`: fails a mandatory clause that has neither a test naming it nor a gap row.
- `checks/check-fail-first.sh`: fails a planted wrong implementation that names no failure type.
- `checks/check-suite-pass.sh`: fails a run record that names no versions or no commit.
- `checks/check-interop.sh`: fails an interoperability record that names no parties or lacks the two-sided verification line.
- `.github/workflows/checks.yml`: runs every script in `checks/` on push.

## The Pauhu Menu

This repository is one item on [the Pauhu Menu](https://github.com/pauhu), which lists every Pauhu repository and the developer key terms in one place.

## Build Your Own Expansion Pack

Fork this base pack and add your own tools; see [EXTENDING.md](EXTENDING.md). Keep the LICENSE and NOTICE files.

## Licence

METHOD.md is licensed under CC BY 4.0, with credit to Pauhu Ltd. Every other file in this repository, including code, configuration, README.md, AGENTS.md and llms.txt, is licensed under the Apache License 2.0 ([LICENSE](LICENSE), [NOTICE](NOTICE)).

Copyright © 2026 Pauhu Ltd. Written and maintained by Pauhu Ltd.
