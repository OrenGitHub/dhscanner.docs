# Dhscanner

Dhscanner is a *free* and *open-source* static code analyzer ( [SAST][sast] engine ).
It builds a knowledge base of code facts ( a logic program ), and exposes a
REST API through which an off-the-shelf LLM agent can navigate the scan
interactively.

!!! info "Info"
    Dhscanner is built as a collaborative research effort by a team of
    programming languages PhDs from [Tel Aviv University][tau].

---

## Why another scanner ?

Rule-based SAST runs a fixed list of patterns over the whole code base. On
large applications you get *timeouts*, or *floods of false positives*
that nobody has time to triage.

Pointing an AI at the repo directly has the opposite problem. The model drowns
in files, and burns most of its budget on plumbing: which file does this
import come from ? which handler serves this route ? is this function ever
called ?

Dhscanner does the plumbing up front, so the AI can spend its time on the
security question.

<div class="grid cards" markdown>

-   :material-map-search:{ .lg .middle } *Starts from your endpoints*

    ---

    Every review starts where an attacker starts: a route, its parameters,
    and whether it requires authentication.

-   :material-source-branch:{ .lg .middle } *Follows the data across files*

    ---

    From the request parameter, through helpers and services in other files,
    all the way to the sink. Not just "this dangerous function exists
    somewhere".

-   :material-shield-lock:{ .lg .middle } *Understands sanitizers and auth*

    ---

    Validation, escaping and auth guards are part of the picture, which is
    what keeps false alarms on proper fixes low.

-   :material-translate:{ .lg .middle } *One scanner, many stacks*

    ---

    Rails, Django, Express, Next.js, NestJS, Laravel, Spring, ASP.NET and
    Go web apps are all reviewed the same way.

</div>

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

[sast]: https://en.wikipedia.org/wiki/Static_application_security_testing
[formbricks]: https://github.com/formbricks/formbricks
[formbricks-fix]: https://github.com/formbricks/formbricks/releases/tag/4.0.0
[h1]: https://hackerone.com/opportunities/all/search?asset_types=SOURCE_CODE&ordering=Newest+programs
[owasp25]: https://www.linkedin.com/posts/oren-ish-shalom-68156649_owasp-activity-7336662148623863810-MLCV
[tau]: https://english.tau.ac.il/
[issues]: https://github.com/OrenGitHub/dhscanner.runner/issues
