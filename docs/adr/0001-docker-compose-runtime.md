# ADR 0001: Docker Compose as the local runtime

- **Status:** Proposed (becomes Accepted when the project owner approves it)
- **Date:** November 9, 2026
- **Related:** WaferMind AI Project Charter v0.2 (approved October 28, 2026; unchanged)

## Context

Charter v0.2, Section 8, lists Docker as "not used in v1", to be reconsidered only if a pinned Python environment cannot reproduce results across machines. Section 10 repeats the exclusion under "Settled in v0.2". The project owner has decided that the local execution environment on Ubuntu is Docker Compose, with no host-based Python virtual environment as the primary runtime.

**Reason for departing from the charter:** to be stated by the project owner.

## Decision

- One Compose service named `lab`, built from `python:3.15.2-slim`, running JupyterLab.
- All dependencies are installed in the image from `pyproject.toml`: core (numpy, pandas, scikit-learn, matplotlib, seaborn, shap), `notebook` (jupyterlab) and `dev` (pytest).
- The repository is persisted through a single bind mount at `/workspace`. Notebooks, source, tests and documentation live in the repository. Datasets (`data/`) and generated artifacts (`artifacts/`) are in the same mount but excluded from Git.
- The container runs as host user 1000:1000, so files written to the repository belong to the host user. Git is used on the host.
- JupyterLab is published on `127.0.0.1:8888` only and uses its default token (`docker compose logs lab`).
- Tests run in the same image: `docker compose run --rm lab pytest`.
- No additional services. PyTorch, Databricks and dbt remain out of v1.

## Relationship to the charter

This ADR supersedes only the Docker exclusion in Charter v0.2 Sections 8 and 10. Everything else in the charter, including the exclusion of PyTorch, Databricks and dbt, stays in force. The approved charter text is not edited, so the charter and this ADR must be read together.

## Dependency policy

`pyproject.toml` starts with lower bounds taken from the first releases that publish CPython 3.15 wheels. After the first successful build, those bounds are replaced with exact pinned versions, and the resolved versions are recorded in `docs/experiment-log.md`. The image build runs `pip check` and an import and plotting smoke test. If a dependency is incompatible with Python 3.15.2, the build fails and the exact error is reported. Python is not silently downgraded and the architecture is not changed.

## Consequences

- Runtime no longer depends on the host's Python. Docker Engine and the Compose plugin are required on the host.
- The first build downloads the base image and the scientific stack, so it is slow and needs network access.
- Python 3.15 is recent, so some packages may lack wheels. Compiled packages without a 3.15 wheel would need a compiler, which the slim image does not include. That case is reported, not worked around.
- If the host user is not 1000:1000, `user:` in `compose.yaml` needs changing.
