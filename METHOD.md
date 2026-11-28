# Conformance testing: an open method

Copyright © 2026 Pauhu Ltd. Written and maintained by Pauhu Ltd. Free to use, copy and adapt under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), with credit to Pauhu Ltd. No tool, vendor or subscription is needed.

A practical method for testing an implementation against a published specification. The test suite is derived from the specification's own clauses. Each test id is tied to the clause it checks. Interoperability tests are run with another party. Results are published with the versions that produced them.

## The method

Work through the steps in order. A clause with no test is listed as a gap. It is never silently passed.

## 1. List the clauses

Take the specification and list every normative clause with its clause identifier. Where a clause uses a BCP 14 keyword (RFC 2119 and RFC 8174), record that keyword: MUST, MUST NOT, SHOULD, SHOULD NOT or MAY. A keyword is not the only test of a requirement: a normative clause written without a keyword is still a requirement, so classify it by its meaning in the specification and record the reason. Clauses that give no requirement are listed too, with the level informative and the reason, so every clause of the specification has one row.

Accept when:

- every normative clause has a clause identifier, and either one keyword or a recorded meaning-based classification;
- the clause list names the version of the specification it was taken from.

## 2. Tie each test to a clause

Each test has an identifier built from its clause identifier, such as TEST- followed by the clause identifier and a number. A test names one clause. A clause can have several tests. A mandatory clause (MUST, MUST NOT, or a clause without a keyword classified as mandatory in step 1) with no test is a gap, and the gap is listed in the report.

Accept when:

- every test names exactly one clause identifier that exists in the clause list;
- every mandatory clause, keyword or meaning-classified, has at least one test, or a recorded gap with an owner and a reason. A recorded gap is documented, not covered: it blocks a conformance claim for that clause until a test exists.

## 3. Write the tests to fail first

For each test, write it so that it fails against a deliberately wrong implementation. Keep that wrong implementation in the repository. A test that passes on the wrong implementation is wrong, and it is fixed before it counts.

Accept when:

- each test fails against its planted wrong implementation;
- the failing run is saved with the test.

## 4. Run the suite with versions

Run the suite against the implementation. The run records the specification version, the suite version, the implementation version and the commit. A run with a missing version is not a result.

Accept when:

- the run output names the three versions and the commit;
- a run that omits any version is refused by the report step.

## 5. Interoperability test events

Agree an event with another party: the date, the scope, the clauses under test and the format of results. Both sides run the same suite version against their own implementations. The parties then carry out cross-party exchanges: each side sends the agreed test messages to the other side's implementation, and each side verifies the results it receives against the suite, not only its own. Each exchange is logged with its time and its result. Results are shared in the agreed format and not edited afterwards.

Accept when:

- the event record names both parties, the agreed date, and the suite version both sides used;
- each cross-party exchange is logged with the result each side verified;
- a result changed after the event is recorded as a new entry, not an edit.

## 6. Treat failures by keyword

A failing mandatory clause (MUST, MUST NOT, or classified as mandatory) is a defect in the implementation or in the specification, and it is raised with the owner. A failing recommended clause (SHOULD, SHOULD NOT, or classified as recommended) needs a written reason, such as a known and accepted limit. A failing MAY clause is recorded and does not block release.

Accept when:

- each failing mandatory clause has an open defect with an owner;
- each failing SHOULD or SHOULD NOT clause has a written reason and a date.

## 7. Publish the results with their versions

Publish the results with the specification version, the suite version, the implementation version, the commit, the date and the full list of failures. Do not publish a summary without the list behind it. Do not publish a single score in place of the clause results.

Accept when:

- a published result names its three versions and the commit, and lists every failed clause;
- a summary that omits the failed clauses is refused.

## 8. Re-run on each change

Run the suite again on every change to the implementation, and on every new specification version. The report shows which results changed since the last run.

Accept when:

- the report lists each clause whose result changed since the previous run;
- a change with no new run is reported as untested.

## What each check proves and does not prove

- The clause list proves which clauses were read as requirements. It does not prove the reading was right.
- The clause-to-test map proves each mandatory clause, keyword or meaning-classified, has a test or a gap. It does not prove the test is sufficient.
- The fail-first check proves a test can detect a planted fault. It does not prove the test detects every fault.
- A passing suite proves the implementation met the tests on that run. It does not certify the implementation, and it does not prove it fit for any particular use. A person qualified in the field decides what the results mean for a given purpose.
- The interoperability record proves what each party reported, and that each side verified the results it received. It does not prove either party ran the suite unchanged.

## Done means

Done means: every normative clause has an identifier and a keyword or a recorded classification, every mandatory clause has a test or a recorded gap, the published result lists each gap as untested, each test fails against its planted wrong implementation, every run names its versions and commit, interoperability events are logged with cross-party exchanges verified on both sides and their results kept as first recorded, every failing mandatory clause has an owner, and each published result lists every failed clause. A suite that passes with mandatory clauses missing from both the tests and the gap list is not done, and no clause in the gap list is claimed as conformant.

## Files to keep in the repo

    clauses.tsv         one row per clause: identifier, keyword (blank if none), level (mandatory, recommended, optional or informative), classification reason, specification version
    tests/              one test file per clause group, each test naming its clause identifier
    wrong-impls/        planted wrong implementations, one per failure type
    runs/               one run record per execution: versions, commit, date, results
    interop/            one record per interoperability event: parties, date, suite version, results
    defects.tsv         failing mandatory clauses, with owner and status
    gaps.tsv            clauses with no test, with owner and reason
    published/          the published results, each with its three versions and commit

## Using Pauhu with this method

Pauhu is a modular AI system whose parts fit this method. It does not replace the clause list, the tests or the interoperability record. Where a part supports it, an answer carries a source citation, its version date, the time it was retrieved and a receipt. Those records help you trace where a clause or a figure came from. They do not prove an implementation conforms. A person qualified in the field decides whether the results are enough for the purpose.
