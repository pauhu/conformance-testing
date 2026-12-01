# Pauhu Conformance Testing

Conformance testing method: list the clauses, tie each test to a clause, fail tests first, publish results with their versions and record interoperability events. Free developer key via GitHub.

This repository is a base pack: the open method in [METHOD.md](METHOD.md), plus everything an AI coding assistant needs to connect to the Pauhu demo backend over MCP. Fork it and build your own expansion pack.

## Quickstart

1. Get a free Pauhu developer key by signing in with GitHub at https://api.pauhu.dev/v1/dev/github/start (terms: https://pauhu.dev/developer-terms/). Free, 90 days, 50 requests a day (reset 00:00 UTC), at most 5 a minute.
2. Set it in your own environment: `export PAUHU_DEV_KEY=...`
3. Run one example: `bash examples/quickstart.sh`, `node examples/quickstart.mjs` or `python3 examples/quickstart.py`. Without a key, each stops and says where to get one.
4. To connect an AI assistant, use `examples/mcp-config.json` or `server.json`. Instructions for agents are in [AGENTS.md](AGENTS.md).

## The Method

[METHOD.md](METHOD.md) is a step-by-step method you can run with your own tools, with checkable acceptance criteria and what each check does and does not prove.

## Utensils
Empty templates and checks for the files the method names. Each check prints PASS, FAIL or SKIP and exits 1 only on FAIL. SKIP means the record is still the empty template, so nothing was verified; an empty log while records exist is a FAIL. Dates must be real calendar dates, hashes 64 lowercase hex, and every path must resolve (symlinks followed) to a file inside the repository. Checks read records only: they do not run tests, fetch served copies or prove a record is true. `checks/lib/common.sh` holds the shared functions (not run on its own). Needs `sh`, `awk`, `realpath` and `python3` (JSON checks).

- `clauses.tsv`: one row per clause (identifier, keyword, level, classification reason, specification version).
- `tests/`: one test file per clause group, each test naming its clause identifier.
- `wrong-impls/`: planted wrong implementations, one per failure type.
- `runs/`: one run record per execution (versions, commit, date, results).
- `interop/`: one record per interoperability event (parties, date, suite version, results).
- `defects.tsv`: failing mandatory clauses, with owner and status.
- `gaps.tsv`: tab separated, header `type identifier owner approver reason`. Type `gap` is an ordinary unresolved coverage gap (owner and reason); type `exclusion` is an approved exclusion of a mandatory clause from run results and needs an approver and a reason.
- `published/`: the published results, each with its three versions and commit.
- `checks/check-clauses.sh`: each clause row needs a unique identifier, a level from the allowed set, a keyword from the allowed set (or blank), a classification reason and a specification version. No rows: SKIP.
- `checks/check-clause-test-map.sh`: each test names its test and exactly one `clause:` that exists in clauses.tsv; each mandatory clause needs a test naming that exact identifier (REQ-1 does not match REQ-10) or a gap row with an owner and reason. A gap is not coverage.
- `checks/check-fail-first.sh`: each planted wrong implementation needs `failure_type:`, `test:` and `result: FAIL`, and every test must be named by one. It checks the records only and does not run anything.
- `checks/check-suite-pass.sh`: each run record needs `spec_version`, `suite_version`, `implementation_version`, a `commit` (7 to 40 lowercase hex), a real `date` and `result: <clause> PASS|FAIL` lines for known clauses; every mandatory clause in clauses.tsv needs a result row or a gaps.tsv row of type `exclusion` (identifier, approver, reason all filled), otherwise it fails; an ordinary `gap` row does not exempt a mandatory clause and fails this check; a failing mandatory clause needs a defect row with an owner. The suite is not run. The check reads the recorded approver field of an exclusion row only; it does not verify that the approver had the authority to approve.
- `checks/check-interop.sh`: each record needs two different parties (`party_a`, `party_b`), a real `date`, `suite_version` and `exchange: <id> a=PASS|FAIL b=PASS|FAIL` lines. The exchanges themselves are not verified.
- `.github/workflows/checks.yml`: runs every script in `checks/` on push.

## The Pauhu Menu

This repository is one item on [the Pauhu Menu](https://github.com/pauhu), which lists every Pauhu repository and the developer key terms in one place.

## Build Your Own Expansion Pack

Fork this base pack and add your own tools; see [EXTENDING.md](EXTENDING.md). Keep the LICENSE and NOTICE files.

## Licence

METHOD.md is licensed under CC BY 4.0, with credit to Pauhu Ltd. Every other file in this repository, including code, configuration, README.md, AGENTS.md and llms.txt, is licensed under the Apache License 2.0 ([LICENSE](LICENSE), [NOTICE](NOTICE)).

Copyright © 2026 Pauhu Ltd. Written and maintained by Pauhu Ltd.
