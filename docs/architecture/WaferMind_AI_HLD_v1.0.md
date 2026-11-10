---
author: WaferMind AI Project
date: 10 November 2026
subtitle: Data Solution Architecture \| Architecture Baseline
title: WaferMind AI --- High-Level Architecture
version: 1.0
---

# WaferMind AI --- High-Level Architecture (HLD)

**Document status:** Architecture baseline for project review\
**Version:** 1.0\
**Date:** 10 November 2026\
**Scope:** Infrastructure, logical solution, data and machine-learning
architecture\
**Audience:** Solution architects, data engineers, data scientists,
project reviewers and technical stakeholders

------------------------------------------------------------------------

## 1. Executive Summary

WaferMind AI is a data and machine-learning portfolio project focused on
**historical semiconductor manufacturing quality-failure classification
and inspection prioritization** using the SECOM dataset.

The solution is designed as a reproducible, modular analytical
environment. It combines a containerized development and orchestration
stack with a Python-based machine-learning workflow. The architecture
separates infrastructure responsibilities (orchestration, object
storage, metadata catalog, analytical querying and interactive
development) from the logical stages of the data-science solution.

This document establishes the high-level architecture baseline. It
describes the currently deployed infrastructure, the intended logical
solution flow, key technology responsibilities, security boundaries,
architectural constraints and the future transition to a Low-Level
Design (LLD).

**Important distinction:** a component being deployed and its user
interface being reachable does not, by itself, prove that every
cross-component integration is implemented. Integrations that have not
yet been demonstrated are explicitly identified as *planned* or *to be
validated*.

## 2. Business and Analytical Context

### 2.1 Problem statement

Semiconductor manufacturing processes generate high-dimensional sensor
measurements. The project uses historical observations to classify
quality outcomes and support the prioritization of a limited inspection
capacity.

The solution is intended to demonstrate a disciplined analytical
lifecycle: data validation, preparation, model development, evaluation,
explainability and communication of inspection-prioritization results.

### 2.2 Dataset and approved analytical scope

  -----------------------------------------------------------------------
  Attribute                           Project baseline
  ----------------------------------- -----------------------------------
  Dataset                             SECOM

  Observations                        1,567

  Features                            590 anonymized features

  Pass observations                   1,463

  Fail observations                   104

  Failure prevalence                  Approximately 6.6%

  Data split                          Chronological 80/20

  Inspection capacity                 10% of observations

  Primary metric                      Average Precision (AP)

  Supporting metrics                  Capture@10, Precision@10, ROC-AUC
                                      and Brier Score
  -----------------------------------------------------------------------

The project is framed as **historical quality-failure classification**.
It must not be described as early-warning or prospective failure
prediction unless the temporal meaning and availability of the input
features are verified and the evaluation design supports that claim.

The chronological split is a deliberate control against temporal
leakage. The final implementation must preserve the approved split logic
and document how chronology is established in the source data.

## 3. Architecture Principles and Constraints

1.  **Reproducibility:** pin relevant software versions and make
    execution steps repeatable.
2.  **Separation of concerns:** distinguish orchestration, storage,
    catalog, analytical execution, development and model logic.
3.  **Minimal operational complexity:** use the existing services; do
    not introduce additional platforms without a demonstrated
    requirement.
4.  **Data integrity:** preserve source data and persist analytical
    artifacts deliberately.
5.  **Evaluation discipline:** use the approved chronological split and
    metrics; avoid leakage and unsupported performance claims.
6.  **Traceability:** document architecture decisions and keep the HLD,
    future LLD and implementation aligned.
7.  **Secrets protection:** credentials and runtime tokens must remain
    outside source control and architecture diagrams.

### 3.1 Scope boundary

The HLD documents the architecture and intended responsibilities. It
does not authorize changes to the project objective, dataset, evaluation
methodology or acceptance criteria. It is not a deployment runbook and
does not replace service-specific operational documentation.

## 4. Infrastructure Architecture

### 4.1 Deployment overview

The current environment runs on an Ubuntu host using Docker Compose. The
Compose executable used for this project is installed at
`/usr/local/bin/docker-compose` and reports version 5.7.0. The legacy
`/usr/bin/docker-compose` version 1.29.2 remains installed; operational
commands should therefore use the explicit path to avoid invoking the
legacy executable.

The Compose project includes the following services:

  ----------------------------------------------------------------------------------------------------------
  Service           Image / version observed                    Responsibility    Host access
  ----------------- ------------------------------------------- ----------------- --------------------------
  Airflow API       `wafermind-airflow:3.4.0`                   Airflow web/API   `http://localhost:8080`
  server                                                        interface         

  Airflow scheduler `wafermind-airflow:3.4.0`                   Schedules         Internal
                                                                workflow runs     

  Airflow DAG       `wafermind-airflow:3.4.0`                   Parses and        Internal
  processor                                                     processes DAG     
                                                                definitions       

  Airflow           `postgres:16`                               Airflow metadata  Internal, port 5432
  PostgreSQL                                                    database          

  JupyterLab        `wafermind-lab:0.1.0`                       Interactive       `http://localhost:8888`
                                                                development and   
                                                                notebooks         

  DuckDB UI         `duckdb/duckdb:1.5.0`                       Local analytical  `http://localhost:4213`
                                                                SQL interface     

  Nessie            `projectnessie/nessie:0.110.0`              Versioned catalog `http://localhost:19120`
                                                                / metadata        
                                                                service           

  Nessie PostgreSQL `postgres:16`                               Nessie metadata   Internal, port 5432
                                                                persistence       

  Silo              `pgsty/silo:RELEASE.2026-11-09T00-00-00Z`   S3-compatible     Console `:9001`; S3 API
                                                                object storage    `:9000`
  ----------------------------------------------------------------------------------------------------------

The Silo container currently retains the operational container name
`wafermind-minio`. This is a container identifier only; the deployed
product/image is Silo.

### 4.2 Infrastructure diagram

The diagram below distinguishes deployed services and host entry points
from application-level integrations that still require validation.

``` mermaid
flowchart TB
    DEV["Developer / Technical User"]
    HOST["Ubuntu Host"]

    subgraph DC["Docker Compose Project"]
      subgraph AF["Apache Airflow 3.4.0"]
        API["API Server / Web UI"]
        SCH["Scheduler"]
        DAG["DAG Processor"]
        APG[("PostgreSQL 16<br/>Airflow metadata")]
      end

      JUP["JupyterLab<br/>wafermind-lab:0.1.0"]
      NESS["Project Nessie 0.110.0"]
      NPG[("PostgreSQL 16<br/>Nessie metadata")]
      SILO["Silo<br/>S3-compatible storage"]
    end

    DUCK["DuckDB UI 1.5.0<br/>Host network"]
    DB[("wafermind.duckdb<br/>persistent project file")]

    DEV -->|"localhost:8080"| API
    DEV -->|"localhost:8888<br/>token authentication"| JUP
    DEV -->|"localhost:4213"| DUCK
    DEV -->|"localhost:9001"| SILO
    DEV -->|"localhost:19120"| NESS

    API --- SCH
    API --- DAG
    AF --- APG
    NESS --- NPG
    DUCK --> DB

    JUP -.->|"SQL / file access<br/>validate in implementation"| DB
    SCH -.->|"DAG orchestration<br/>integration to validate"| SILO
    SCH -.->|"Catalog operations<br/>integration to validate"| NESS
```

**Diagram interpretation:** - Solid lines represent deployed components,
known host access paths or service persistence relationships. - Dashed
lines represent intended or potential application-level interactions
that must be validated before being described as implemented. -
PostgreSQL instances are internal service dependencies and are not
presented as public host endpoints. - DuckDB UI uses
`network_mode: host` on the Linux host. Its UI is accessed at port 4213;
a Compose `ports` mapping is not used for this service.

### 4.3 Service endpoints and authentication

  --------------------------------------------------------------------------
  Service                 Endpoint                   Authentication /
                                                     credential source
  ----------------------- -------------------------- -----------------------
  Airflow                 `http://localhost:8080`    Configured Airflow user
                                                     authentication; use the
                                                     existing administrator
                                                     account

  JupyterLab              `http://localhost:8888`    Runtime-generated
                                                     Jupyter server token

  DuckDB UI               `http://localhost:4213`    No separate login was
                                                     observed in the current
                                                     configuration;
                                                     host-level access is
                                                     local

  Silo Console            `http://localhost:9001`    `MINIO_ROOT_USER` and
                                                     `MINIO_ROOT_PASSWORD`
                                                     environment variables

  Silo S3 API             `http://localhost:9000`    S3 credentials
                                                     configured for the
                                                     service/client

  Nessie                  `http://localhost:19120`   Authentication status
                                                     must be confirmed from
                                                     effective
                                                     configuration; do not
                                                     assume

  Airflow PostgreSQL      `airflow-postgres:5432`    Compose environment
                                                     configuration; internal
                                                     network

  Nessie PostgreSQL       `nessie-postgres:5432`     Compose environment
                                                     configuration; internal
                                                     network
  --------------------------------------------------------------------------

**Credential handling:** this document intentionally contains no actual
passwords, tokens, access keys or secret values. Retrieve runtime
credentials locally from the relevant service or protected environment
configuration. Never commit `.env`, generated tokens or credential
files.

### 4.4 DuckDB UI network configuration

DuckDB UI was initially running as a container but the host browser
received a connection reset. The service was corrected to use Linux host
networking:

-   `network_mode: host`
-   No Compose `ports` mapping for DuckDB UI
-   Database path inside the container:
    `/workspace/data/wafermind.duckdb`
-   Browser endpoint: `http://127.0.0.1:4213`

This configuration was applied and the user confirmed that DuckDB UI
opened successfully. Any future change to this network mode should be
treated as an architecture/configuration change and revalidated on the
target host.

## 5. Logical Solution Architecture

### 5.1 End-to-end analytical flow

The logical architecture describes how the SECOM data is transformed
into model outputs and inspection-prioritization results. These are
logical stages, not separate microservices.

``` mermaid
flowchart TD
    SRC["SECOM source dataset"]
    ING["1. Data intake and source preservation"]
    QC["2. Data validation and profiling"]
    PREP["3. Data preparation and feature analysis"]
    SPLIT["4. Chronological 80/20 split"]
    TRAIN["5. Model training and selection"]
    SCORE["6. Score held-out test observations"]
    EVAL["7. Evaluation and calibration assessment"]
    RANK["8. Rank observations for inspection"]
    REPORT["9. Reports, explanations and reproducible artifacts"]

    SRC --> ING --> QC --> PREP --> SPLIT
    SPLIT --> TRAIN
    SPLIT --> SCORE
    TRAIN --> SCORE
    SCORE --> EVAL
    SCORE --> RANK
    EVAL --> REPORT
    RANK --> REPORT
```

The flow must preserve the chronological boundary. Preprocessing,
feature selection, imputation, scaling and other learned transformations
must be fitted using training data only and then applied to held-out
data, as appropriate to the selected modeling pipeline.

### 5.2 Logical modules and responsibilities

  --------------------------------------------------------------------------
  Logical module          Responsibility             Candidate
                                                     implementation
  ----------------------- -------------------------- -----------------------
  Data intake             Load and preserve the      Python
                          source dataset; record     
                          provenance                 

  Data quality            Validate schema,           pandas
                          dimensions, missingness    
                          and target distribution    

  Exploratory analysis    Profile variables and      pandas, matplotlib
                          assess class imbalance     

  Data preparation        Apply justified cleaning   pandas, scikit-learn
                          and transformations        

  Feature analysis        Analyze feature behavior   scikit-learn
                          and select                 
                          transformations/features   

  Temporal split          Establish chronological    Python / scikit-learn
                          train/test partitions      

  Model training          Train and compare          scikit-learn
                          classification candidates  

  Model evaluation        Calculate primary and      scikit-learn
                          supporting metrics         

  Explainability          Explain model behavior and SHAP
                          feature contributions      

  Orchestration           Schedule and coordinate    Apache Airflow
                          repeatable workflows when  
                          implemented                

  Analytical querying     Inspect and query          DuckDB
                          persisted analytical data  

  Object storage          Store files and artifacts  Silo
                          where required             

  Metadata catalog        Manage table/catalog       Nessie
                          metadata where integration 
                          is implemented             
  --------------------------------------------------------------------------

These are logical responsibilities. They do not imply that each
responsibility must become an independent Python package, container or
service. Module boundaries should follow actual code ownership and
cohesion.

## 6. Data and Machine-Learning Architecture

### 6.1 Data handling

The implementation should preserve the original SECOM source and create
derived datasets or artifacts as explicit outputs. Data transformations
must be reproducible and documented. Any persisted intermediate or final
artifact should have a clear owner, format, location and lifecycle.

DuckDB is available for analytical SQL and local analytical persistence.
Silo provides S3-compatible object storage. Nessie provides a
catalog/metadata capability. The integration pattern among these
services remains subject to implementation and validation; the presence
of the services does not prove that a unified lakehouse/catalog workflow
is already operational.

### 6.2 Model development and evaluation

The project objective is to classify historical quality outcomes and
assess whether model ranking can support a constrained inspection
process.

The evaluation baseline is: - Primary: Average Precision (AP),
appropriate for the imbalanced target. - Operational ranking: Capture@10
and Precision@10, aligned to the 10% inspection budget. - Additional
discrimination metric: ROC-AUC. - Probability quality: Brier Score.

The exact definition of "@10" must be stated in the implementation (for
example, top 10% of eligible observations), avoiding ambiguity between a
percentage and a fixed count.

The held-out test set must remain isolated from model fitting and
model-selection decisions. Any threshold, ranking rule or calibration
step must be selected without using test outcomes.

### 6.3 Explainability and reporting

SHAP may be used to explain model behavior and support feature-level
analysis. Explanations should be interpreted as model attribution, not
as proof of causal relationships in the manufacturing process.

Reports should include dataset/split metadata, model configuration,
evaluation metrics, inspection-budget results and limitations. Results
must be reproducible from versioned code and documented inputs.

## 7. Technology Stack

  -----------------------------------------------------------------------
  Area                    Technology              Role
  ----------------------- ----------------------- -----------------------
  Container orchestration Docker Compose 5.7.0    Local multi-service
                          (standalone executable) environment

  Workflow orchestration  Apache Airflow 3.4.0    Workflow scheduling and
                                                  execution

  Relational metadata     PostgreSQL 16           Airflow and Nessie
                                                  metadata persistence

  Object storage          Silo (S3-compatible)    Object and artifact
                                                  storage

  Catalog                 Project Nessie 0.110.0  Catalog and metadata
                                                  management

  Analytical engine       DuckDB 1.5.0            Local analytical SQL

  Interactive environment JupyterLab custom image Notebook-based
                                                  development

  Data processing         Python, pandas          Data loading and
                                                  preparation

  Machine learning        scikit-learn            Model pipelines and
                                                  evaluation

  Explainability          SHAP                    Model interpretation

  Visualization           matplotlib              Analytical
                                                  visualization

  Testing                 pytest                  Automated tests
  -----------------------------------------------------------------------

PyTorch, Databricks and dbt are not part of the approved v1
implementation baseline unless a later architecture decision explicitly
adds them.

## 8. Security, Access and Operational Considerations

1.  **Local exposure:** host endpoints are intended for local
    development. Do not expose them to untrusted networks without a
    separate security review.
2.  **DuckDB host networking:** host networking changes the container
    network boundary. Confirm the listener binding and host firewall
    posture before using the environment on a shared or externally
    reachable machine.
3.  **Secrets:** store passwords, S3 keys and tokens in protected
    environment configuration or an approved secret mechanism. Exclude
    `.env` and generated credential files from Git.
4.  **Authentication:** retain service authentication where configured.
    Do not disable Jupyter or Airflow authentication as a convenience.
5.  **Persistence:** confirm volume mounts and backup expectations
    before recreating or removing stateful services. Never use
    destructive volume commands as a routine troubleshooting step.
6.  **Least privilege:** use service-specific credentials for
    integrations rather than reusing administrator credentials.
7.  **Version control:** pin service image versions where practical and
    record intentional upgrades as architecture changes.

## 9. Architecture Decisions and Change Control

  -------------------------------------------------------------------------------------
  Decision                Current position                  Rationale / status
  ----------------------- --------------------------------- ---------------------------
  Docker Compose for v1   Approved by project owner on 10   Supersedes the earlier
                          Nov 2026                          Charter v0.2 statement
                                                            excluding Docker from v1

  Compose executable      Use                               Avoids accidentally
                          `/usr/local/bin/docker-compose`   invoking legacy V1.29.2 at
                          v5.7.0                            `/usr/bin/docker-compose`

  DuckDB UI networking    Linux `network_mode: host`        Applied to resolve UI
                                                            reachability; user
                                                            confirmed successful access

  Silo                    Use Silo image as S3-compatible   Deployed; container retains
                          object storage                    legacy name
                                                            `wafermind-minio`

  Separate metadata       PostgreSQL 16 for Airflow and     Deployed separation of
  databases               Nessie                            metadata persistence

  ML scope                Historical failure classification Preserve approved project
                                                            objective and evaluation
                                                            design

  LLD                     Planned future documentation      To be developed as modules
                          layer                             and interfaces become
                                                            concrete
  -------------------------------------------------------------------------------------

Any change to scope, data split, evaluation criteria, core
infrastructure or service responsibilities should be recorded in the
project decision history and reflected in the Charter and architecture
documentation.

## 10. HLD-to-LLD Evolution

This HLD establishes the system-level view. A Low-Level Design (LLD)
will be developed later, when the relevant implementation details are
stable enough to specify accurately.

The future LLD is expected to cover:

  -----------------------------------------------------------------------
  LLD area                            Expected detail
  ----------------------------------- -----------------------------------
  Data engineering                    Package structure, ingestion
                                      contracts, schemas, validation
                                      rules and file formats

  Data science                        Notebook/script responsibilities,
                                      experiment structure and
                                      reproducibility controls

  Machine learning                    Pipeline components, estimator
                                      configuration, hyperparameters,
                                      scoring and evaluation contracts

  Orchestration                       Airflow DAG structure, task
                                      dependencies, retries, parameters
                                      and failure handling

  Storage and catalog                 Object layout, naming conventions,
                                      table formats and verified Nessie
                                      integration

  Interfaces                          Function/API contracts,
                                      input/output schemas and error
                                      semantics

  Testing                             Unit, integration and data-quality
                                      test design
  -----------------------------------------------------------------------

The LLD must not be pre-populated with speculative classes, APIs, DAGs
or storage integrations. It should be created incrementally from
validated implementation decisions.

### 10.1 Documentation relationship

-   **Project Charter:** why the project exists, scope, objectives and
    acceptance criteria.
-   **HLD:** what the solution contains and how the major components
    relate.
-   **LLD:** how each module and technical component is implemented.
-   **Architecture Decision Records (ADRs):** why significant
    architecture choices were made.

## 11. Open Items and Validation Register

The following items should be verified during implementation and should
not be represented as completed solely because the relevant services are
running:

1.  Confirm Airflow DAG execution and its actual integrations with
    storage/catalog services.
2.  Confirm Jupyter access to the intended persistent DuckDB database
    file.
3.  Validate the Silo S3 API using a non-administrator service identity
    where practical.
4.  Validate Nessie API/catalog integration with the selected
    table/storage approach.
5.  Define and test the persistent storage layout for raw data, prepared
    data, model artifacts and reports.
6.  Confirm the exact chronological field/order used to create the 80/20
    split.
7.  Define the precise top-10% inspection calculation and ensure no
    test-label leakage.
8.  Document backup/recovery expectations for persistent project data.

## 12. References and Repository Alignment

This HLD should be maintained alongside the Project Charter and
implementation repository. The actual repository structure, Compose
configuration, image versions and mounted paths are authoritative for
implementation details; this document should be updated when those
details change.

**Recommended repository location:** `docs/architecture/HLD.md`

**Related future documentation:** `docs/architecture/LLD/`

**Document control:** Version 1.0 --- 10 November 2026. This is the
initial high-level architecture baseline based on the project
configuration and decisions confirmed at the time of writing.
