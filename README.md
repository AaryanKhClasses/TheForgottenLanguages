# The Forgotten Languages Project
A knowledge reconstruction, deductive reasoning, and visual exploration engine built in **SWI-Prolog**.

Rather than functioning as a passive database, this system models historical and linguistic entities, tracks scholarly provenance and confidence scores, deduces multi-hop relationships via recursive Prolog rules, explains its reasoning step-by-step using a custom proof-tree meta-interpreter, detects chronological and logical contradictions, and serves an interactive web-based graph explorer directly from Prolog.

---

## Architecture Overview
The project is organized into modular, single-responsibility files separating storage, inference, meta-reasoning, interactive interfaces, and the HTTP/JSON API:

| File | Role |
| :--- | :--- |
| **`kb.pl`** | **Persistent Knowledge Store:** Dynamic `entity/3` and `fact/6` schema with validation guardrails (`add_entity/3`, `add_fact/6`) and canonical disk persistence (`save_kb/1`, `load_kb/1`). |
| **`rules.pl`** | **Deductive & Recursive Inference:** Transitive ancestry (`ancestor/2`), shared linguistic roots (`common_ancestor/3`, `related_languages/2`), chronological/geographic contact (`possible_contact/2`), and contradiction detection (`conflict/2`). |
| **`explainer.pl`** | **Meta-Interpreter & Audit Engine:** Custom `clause/2`-based meta-interpreters (`solve/2`, `solve_conf/3`) that capture proof trees, compute weakest-link chain confidence, pretty-print explanations (`explain/1`), and run full integrity audits (`audit_kb/0`). |
| **`sandbox.pl`** | **What-If Hypothesis Sandbox:** Uses `setup_call_cleanup/3` (`assume/2`) to temporarily assert hypothetical facts, run queries or audits, and automatically roll back changes. |
| **`cli.pl`** | **Interactive Terminal REPL:** Custom shell supporting `list`, `why <X> -> <Y>`, `audit`, `save`, `load`, `explorer`, and `quit`. |
| **`server.pl`** | **SWI-Prolog HTTP & JSON Server:** Exposes `GET /api/graph`, `POST /api/entity`, and `POST /api/fact`, and serves the frontend directly on port `8080`. |
| **`index.html`** | **Visual Knowledge Graph Explorer:** Cytoscape.js interactive graph canvas displaying asserted facts (solid arrows) alongside inferred multi-hop relations (dashed gold arrows), paired with a sidebar for adding entities/facts and inspecting the live KB. |
| **`saved.pl`** | **Knowledge Base Snapshot:** Auto-persisted store of entities and facts. |

---

## Prerequisites
* **SWI-Prolog** (v9.0+ recommended) — [swi-prolog.org](https://www.swi-prolog.org/)
* A modern web browser (for the Visual Knowledge Graph Explorer; Cytoscape.js is loaded via CDN).

---

## Quick Start
1. **Launch SWI-Prolog** in the project directory:
   ```bash
   swipl
   ```
2. **Load the modules and saved knowledge base:**
   ```prolog
   ?- [kb, rules, explainer, sandbox, cli, server].
   ?- load_kb('saved.pl').
   ```
3. **Explore via the Interactive CLI (`>`):**
   ```prolog
   ?- start_cli.
   ```

    Available commands inside `>`:
    * `list` — Display all registered entities and asserted facts.
    * `why proto_indo_european -> lycian` — Print the step-by-step deduction tree and scholarly citations.
    * `audit` — Scan the knowledge base for chronological or circular contradictions.
    * `save` / `load` — Persist or reload `saved.pl`.
    * `explorer` — Launch the Visual Knowledge Graph Explorer in your default web browser.
    * `quit` — Return to the standard Prolog prompt.

4. **Launch the Visual Graph Explorer:**
   ```prolog
   ?- start_server(8080).
   ?- % or alternatively, use the `explorer` command in the CLI.
   ```
   Open **`http://localhost:8080/`** in your browser to inspect the graph, add new entities or facts via the sidebar, and watch inferred relationships update live.

---

## Key Capabilities & Examples
### 1. Multi-Hop Deductive Queries
```prolog
?- common_ancestor(hittite, lycian, SharedRoot).
SharedRoot = proto_anatolian ;
SharedRoot = proto_indo_european.
```

### 2. Explainable Reasoning (`explain/1`)
```prolog
?- explain(ancestor(proto_indo_european, lycian)).

[RULE] ancestor(proto_indo_european,lycian) because:
    [FACT f010] proto_indo_european --(ancestor_of)--> proto_anatolian (src_melchert_1994, 0.98)
    [RULE] ancestor(proto_anatolian,lycian) because:
        [FACT f011] proto_anatolian --(ancestor_of)--> luwian (src_melchert_1994, 0.99)
        [RULE] ancestor(luwian,lycian) because:
            [FACT f012] luwian --(ancestor_of)--> lycian (src_melchert_1994, 0.92)
```

### 3. Safe Hypothesis Testing (`assume/2`)
```prolog
?- assume(fact(hyp1, lycian, ancestor_of, hittite, hypothesis, 0.4), audit_kb).
```
Temporarily asserts `hyp1`, detects the chronological paradox (`lycian` started in `-500` while `hittite` ended in `-1180`), and automatically rolls back `hyp1` afterward.

---

## Contributing
Contributions are welcome! Please fork the repository, make your changes, and submit a pull request. Ensure that your code adheres to the existing style and includes appropriate tests for new features.

---

## License
[@AaryanKhClasses](https://github.com/AaryanKhClasses) is the author of this project. All rights reserved. This project is licensed under the GNU General Public License v3.0 (GPL-3.0). See the [LICENSE](LICENSE) file for details.
