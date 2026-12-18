# 🚕 NYC Taxi AWS Lakehouse (Terraform + PySpark + Glue)

## 📌 Descripción del Proyecto

Este proyecto implementa un pipeline de ingeniería de datos **End-to-End** en **Amazon Web Services (AWS)** aprovisionado mediante **Infraestructura como Código (Terraform)**. El objetivo es ingestar, limpiar, transformar y modelar datos reales de movilidad urbana de la ciudad de Nueva York bajo una arquitectura **Medallion (Bronze, Silver, Gold)** en un **Esquema Estrella**, habilitando su consulta analítica mediante SQL en **Amazon Athena**.

### 📊 Datos Manejados
- **Fuente Oficial:** [NYC TLC Trip Record Data](https://www.nyc.gov/site/tlc/about/tlc-trip-record-data.page)
- **Viajes (`Yellow Taxi Trip Records`):** Archivos mensuales en formato **Parquet** (~3 a 6 millones de registros), con información de fechas de recogida/llegada, distancia, cantidad de pasajeros, tarifas, propinas, método de pago e IDs de ubicación.
- **Catálogo de Zonas (`taxi_zone_lookup.csv`):** Tabla maestra en **CSV** que mapea cada `LocationID` a su distrito (`Borough`), zona (`Zone`) y zona de servicio (`service_zone`).

---

## 🛠️ Stack Tecnológico

- **Cloud:** AWS (S3, Glue, Step Functions, IAM, Athena)
- **IaC:** Terraform (`>= 1.5.0`)
- **Procesamiento:** PySpark (AWS Glue 4.0)
- **Entorno Local:** Docker (`amazon/aws-glue-libs`)
- **Ingesta:** Python (`boto3`, `requests`)

---

## 🏗️ Arquitectura

```text
[NYC TLC Web (Parquet / CSV)]
       │
       ▼  (Python / Boto3)
[S3: Capa BRONZE]  ──► Datos crudos intactos en formato original
       │
       ▼  (AWS Glue Job 1: PySpark)
[S3: Capa SILVER]  ──► Datos limpios, tipados y particionados (year/month)
       │
       ▼  (AWS Glue Job 2: PySpark)
[S3: Capa GOLD]    ──► Modelo Dimensional (Esquema Estrella: Fact & Dimensions)
       │
       ▼  (AWS Glue Crawler)
[AWS Glue Data Catalog / Amazon Athena] ──► Consultas SQL de negocio
```

---

## 📁 Estructura del Repositorio

```text
nyc-taxi-aws-lakehouse-terraform/
├── docker/             # Entorno local AWS Glue 4.0 para pruebas PySpark sin costo
├── ingestion/          # Scripts de extracción y carga hacia S3 Bronze
├── glue_jobs/          # Jobs PySpark (Bronze -> Silver -> Gold)
├── terraform/          # Infraestructura como Código (S3, IAM, Glue, Step Functions)
├── sql/                # Consultas analíticas de validación en Amazon Athena
└── README.md
```

---

## 🚀 Guía de Despliegue (Paso a Paso)

### 1. Desplegar Infraestructura Base (Terraform)
```bash
cd terraform
terraform init
terraform plan
terraform apply
```

### 2. Ingesta de Datos a Capa Bronze
```bash
python -m venv .venv
# Activar entorno virtual y luego:
pip install -r ingestion/requirements.txt
python ingestion/ingest_data.py
```
