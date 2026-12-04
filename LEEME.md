# dbt-scholar

[English](README.md) | Español

Proyecto dbt para transformar datos científicos y académicos ya cargados en
PostgreSQL en modelos reutilizables por fuente, institución y caso analítico.

## Responsabilidad

`dbt-scholar` define transformaciones, pruebas de calidad y contratos para las
relaciones cargadas por herramientas de extracción como [`kedro-scholar`](https://github.com/sedici/kedro-scholar).
No extrae datos de los sistemas fuente ni administra archivos crudos.

## Requisitos

- Python 3.10 o posterior.
- PostgreSQL con las relaciones de origen requeridas.
- Un perfil dbt definido fuera del repositorio.

Crear un entorno virtual e instalar las dependencias del proyecto:

```bash
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
dbt deps
```

Los targets disponibles se configuran en `~/.dbt/profiles.yml`. Este archivo
puede contener credenciales y no debe versionarse.

## Ejecutar modelos

Verificar un target y construir una selección acotada:

```bash
dbt debug --target <target>
dbt build --select <selector> --indirect-selection cautious --target <target>
```

`dbt ls` permite explorar los recursos y `dbt docs generate` genera el
catálogo del proyecto.

## Capas de modelado

- `models/01_ldg`: adaptación mínima de las relaciones cargadas.
- `models/02_dv`: integración histórica mediante Data Vault.
- `models/03_dm`: hechos, dimensiones y bridges reutilizables por fuente.
- `models/04_org`: subconjuntos organizacionales e integración entre fuentes.
- `models/05_analytics`: bases, dashboards, métricas y reportes para casos
  analíticos concretos.

Los esquemas físicos se generan a partir de la configuración de capa,
organización y fuente definida en `dbt_project.yml`.

## Documentación

- [Modelos institucionales de SEDICIDB](models/04_org/unlp/sources/sedicidb/LEEME.md)
- [Caso analítico de revistas UNLP](models/05_analytics/unlp/sedici/revistas/README.md)
- [Guía de contribución y modelado](CONTRIBUTING.md)
