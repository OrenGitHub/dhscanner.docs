# Dhscanner

Dhscanner is a *free* and *open-source* static code analyzer ( [SAST][sast] engine ).
{ .stretch-line }

It builds a knowledge base of code facts ( a logic program ), and exposes a
REST API through which an off-the-shelf LLM agent can navigate the scan
interactively.

!!! info "Info"
    Dhscanner is built as a collaborative research effort by a team of
    programming languages PhDs from [Tel Aviv University][tau].

---

Static analysis in 2027 is changing fast. It now competes with out-of-the-box
coding agents that can read and understand entire codebases. However, with
today's release cadence, running an agent on *every* PR is not trivial. Cost is
only one of the problems. Deciding when a specific suspicious code path is
*no longer worth* spending tokens and time on is hard. Codebases are sometimes
*huge*, with thousands of files and hundreds of endpoints.

!!! success "Zero configuration"
    No queries, sources or sinks to specify. Dhscanner does it all for you.

??? example "GitHub Actions ( copy paste )"
    ```yaml
    name: dhscanner

    on:
      push:
        branches:
          - main
      pull_request:

    jobs:
      dhscanner:
        runs-on: ubuntu-latest
        env:
          OPENAI_API_KEY: ${{ secrets.OPENAI_API_KEY }}

        steps:
          - name: checkout the code to scan
            uses: actions/checkout@v4
            with:
              path: app

          - name: checkout dhscanner
            uses: actions/checkout@v4
            with:
              repository: OrenGitHub/dhscanner.runner
              path: dhscanner
              submodules: recursive

          - uses: actions/setup-python@v5
            with:
              python-version: '3.12'

          - name: credentials for the local dhscanner server
            run: |
              echo "APPROVED_URL_0=$(openssl rand -hex 16)" >> "$GITHUB_ENV"
              echo "APPROVED_BEARER_TOKEN_0=$(openssl rand -hex 32)" >> "$GITHUB_ENV"

          - name: start dhscanner
            working-directory: dhscanner
            run: |
              docker compose \
                -f compose/compose.base.yaml \
                -f compose/compose.app.yaml \
                -f compose/compose.fronts.yaml \
                -f compose/compose.prebuilt.yaml \
                -f compose/compose.workers.yaml \
                -f compose/compose.agent.yaml \
                up -d
              for i in $(seq 1 30); do
                curl -s -o /dev/null http://127.0.0.1:8000/ && break
                sleep 2
              done
              pip install -r requirements.txt

          - name: build the knowledge base
            working-directory: dhscanner
            run: |
              python -m cli run \
                --create_knowledge_base_from ../app \
                --ignore_testing_code true 2>&1 | tee kb.log
              kb=$(awk -F 'kb filename: ' 'NF>1{print $2}' kb.log | awk '{print $1}' | tail -n 1)
              test -n "$kb"
              echo "KB=$kb" >> "$GITHUB_ENV"

          - name: run the agent
            working-directory: dhscanner
            run: python -m agent.loop --use_kb "$KB" | tee scan.log

          - name: upload the full trace
            if: always()
            uses: actions/upload-artifact@v4
            with:
              name: dhscanner-trace
              path: dhscanner/agent/.scan_traces/
              include-hidden-files: true

          - name: fail on suspicious endpoints
            working-directory: dhscanner
            run: |
              if grep -qE 'verdict\[suspicious *\]: *[1-9]' scan.log; then
                echo "dhscanner found suspicious endpoints"
                exit 1
              fi
    ```

---

To the best of our knowledge, dhscanner is the only open-source static
analyzer that defines a proper API to the knowledge base representation of the
code. The documentation of this API is maintained on [Hackage][kbapi].

!!! tip "Free and open source"
    Dhscanner is licensed under [AGPL-3.0][agpl]. You can start scanning your
    application *today*.

---

## Real findings, in real code

Dhscanner found a *path traversal ( CWE-22 )* in [formbricks][formbricks], a
highly starred TypeScript application. The maintainers acknowledged it, and it
was [fixed upstream in formbricks 4.0.0][formbricks-fix].

We are now scanning applications listed on
[HackerOne bug bounty programs][h1], looking for *real dataflows from user
input to a real sink*: a request parameter that ends up in a redirect, an
HTTP request, a database query or a file path.

---

## How a scan works

```mermaid
flowchart LR
    src[(your code)] --> map[build a map of<br/>the application]
    map --> eps[list every<br/>endpoint]
    eps --> agent{{AI agent reviews<br/>one endpoint at a time}}
    agent --> verdict[verdict per endpoint<br/>+ reasoning]
```

1. *Map the application.* Every file is parsed, and imports, calls and
   data flows are resolved across the whole code base.
2. *List the endpoints.* Routes, handlers, their parameters and their auth
   requirements.
3. *Review each endpoint.* The AI agent asks targeted questions about the
   map ( *does this parameter reach a SQL query ? is there an auth check
   before it ?* ). Every question has a time limit, so a scan never hangs on
   one corner of the code.
4. *Report.* A verdict per endpoint ( safe, suspicious, or inconclusive
   when the agent ran out of budget ), with its reasoning and the full trail
   of questions it asked and answers it got.

Supported languages:
*JavaScript, TypeScript, Python, PHP, Ruby, Go, C# and Java*.

Everything runs locally in a single `docker compose` stack. *Your code does
not leave your machine.*

---

## Talks

- *OWASP IL 2025*: an objective way to compare SAST scanners, built on
  dozens of real CVEs and their fixes. Where dhscanner catches the
  vulnerability, where it raises a false alarm on the fix, and where it misses.
  [Watch the announcement][owasp25].
- *OWASP IL 2026* ( October ): letting AI drive the scan, and a live demo
  of the formbricks finding.

---

## Get involved

- *Run it* on an application you care about: [getting started](getting_started/cli.md).
- *Missing a sink, sanitizer or framework ?* [Open an issue][issues] with a
  code example, and we will add it.
- *Large open-source target ?* [Open an issue][issues], we are happy to
  lend compute.

[agpl]: https://github.com/OrenGitHub/dhscanner.runner/blob/main/LICENSE
[kbapi]: https://hackage.haskell.org/package/dhscanner-kbapi/docs/Kbapi.html
[sast]: https://en.wikipedia.org/wiki/Static_application_security_testing
[formbricks]: https://github.com/formbricks/formbricks
[formbricks-fix]: https://github.com/formbricks/formbricks/releases/tag/4.0.0
[h1]: https://hackerone.com/opportunities/all/search?asset_types=SOURCE_CODE&ordering=Newest+programs
[owasp25]: https://www.linkedin.com/posts/oren-ish-shalom-68156649_owasp-activity-7336662148623863810-MLCV
[tau]: https://english.tau.ac.il/
[issues]: https://github.com/OrenGitHub/dhscanner.runner/issues
