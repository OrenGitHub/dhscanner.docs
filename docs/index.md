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
code. The documentation of this API is maintained on *[Hackage][kbapi]*.
It is meant for both human and LLM consumption. The agents that steer the
exploration loop use its auto-generated *[OpenAPI JSON schema][openapi]*. See the exact details in the
*[GitHub Action][schema]*.

!!! tip "Free and open source"
    Dhscanner is licensed under [AGPL-3.0][agpl]. You can start scanning your
    application *today*.

---

## Real findings, in real code

| Repository | Stars | Stack | Files | Endpoints | Scan time | Suspicious | Cost | Findings |
|---|---|---|---|---|---|---|---|---|
| [nopCommerce][nopcommerce] | 10.2k | C# / ASP.NET Core | | | | | | |
| [DocuSeal][docuseal] | 19.4k | Ruby / Rails | | | | | | |
| [NetBox][netbox] | 22.2k | Python / Django | | | | | | |
| [Grafana][grafana] | 78.7k | Go | | | | | | |
| [ThingsBoard][thingsboard] | 22.8k | Java / Spring | | | | | | |
| [Ghost][ghost] | 56.1k | JavaScript / Express | | | | | | |

---

## Get involved

- *Run it* on an application you care about: [getting started](getting_started/cli.md).
- *Missing a sink, sanitizer or framework ?* [Open an issue][issues] with a
  code example, and we will add it.
- *Large open-source target ?* [Open an issue][issues], we are happy to
  lend compute.

[agpl]: https://github.com/OrenGitHub/dhscanner.runner/blob/main/LICENSE
[kbapi]: https://hackage.haskell.org/package/dhscanner-kbapi/docs/Kbapi.html
[schema]: https://github.com/OrenGitHub/dhscanner.kbapi/blob/main/query.schema.json
[openapi]: https://spec.openapis.org/oas/v3.0.3.html#schema-object
[nopcommerce]: https://github.com/nopSolutions/nopCommerce
[docuseal]: https://github.com/docusealco/docuseal
[netbox]: https://github.com/netbox-community/netbox
[grafana]: https://github.com/grafana/grafana
[thingsboard]: https://github.com/thingsboard/thingsboard
[ghost]: https://github.com/TryGhost/Ghost
[sast]: https://en.wikipedia.org/wiki/Static_application_security_testing
[tau]: https://english.tau.ac.il/
[issues]: https://github.com/OrenGitHub/dhscanner.runner/issues
