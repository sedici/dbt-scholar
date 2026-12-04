# dbt-scholar

English | [Español](LEEME.md)

A dbt project for transforming scholarly and academic data already loaded in
PostgreSQL into reusable source, institutional, and analytical models.

## Responsibility

`dbt-scholar` defines transformations, data quality tests, and contracts for
relations loaded by extraction tools such as [`kedro-scholar`](https://github.com/sedici/kedro-scholar).
It does not extract data from source systems or manage raw files.

## Requirements

- Python 3.10 or later.
- PostgreSQL with the required source relations.
- A dbt profile defined outside the repository.

Create a virtual environment and install the project dependencies:

```bash
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
dbt deps
```

Configure the available targets in `~/.dbt/profiles.yml`. This file may
contain credentials and must not be versioned.

## Run models

Verify a target and build a bounded selection:

```bash
dbt debug --target <target>
dbt build --select <selector> --indirect-selection cautious --target <target>
```

Use `dbt ls` to explore resources and `dbt docs generate` to generate the
project catalog.

## Modeling layers

- `models/01_ldg`: minimal adaptation of loaded relations.
- `models/02_dv`: historical integration through Data Vault.
- `models/03_dm`: reusable facts, dimensions, and bridges by source.
- `models/04_org`: organizational subsets and cross-source integration.
- `models/05_analytics`: bases, dashboards, metrics, and reports for specific
  analytical cases.

Physical schemas are generated from the layer, organization, and source
configuration in `dbt_project.yml`.

## Documentation

- [SEDICIDB institutional models](models/04_org/unlp/sources/sedicidb/LEEME.md)
- [UNLP journals analytical case](models/05_analytics/unlp/sedici/revistas/README.md)
- [Contribution and modeling guide](CONTRIBUTING.md)
