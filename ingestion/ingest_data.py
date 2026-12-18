import argparse
import logging
from pathlib import Path

import boto3
import requests
from botocore.exceptions import ClientError

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(message)s",
)
logger = logging.getLogger(__name__)

DEFAULT_BUCKET = "nyc-taxi-lakehouse-dev-crg"
BASE_URL = "https://d37ci6vzurychx.cloudfront.net"

DATASETS = [
    {
        "url": f"{BASE_URL}/trip-data/yellow_tripdata_2026-09.parquet",
        "filename": "yellow_tripdata_2026-09.parquet",
        "s3_key": "bronze/trips/yellow_tripdata_2026-09.parquet",
    },
    {
        "url": f"{BASE_URL}/trip-data/yellow_tripdata_2026-10.parquet",
        "filename": "yellow_tripdata_2026-10.parquet",
        "s3_key": "bronze/trips/yellow_tripdata_2026-10.parquet",
    },
    {
        "url": f"{BASE_URL}/misc/taxi_zone_lookup.csv",
        "filename": "taxi_zone_lookup.csv",
        "s3_key": "bronze/zones/taxi_zone_lookup.csv",
    },
]


def download_file(url: str, dest_path: Path) -> None:
    """Descarga un archivo por streaming si no existe localmente."""
    if dest_path.exists():
        logger.info("Archivo local encontrado, se omite descarga: %s", dest_path)
        return

    logger.info("Descargando %s -> %s", url, dest_path)
    dest_path.parent.mkdir(parents=True, exist_ok=True)
    with requests.get(url, stream=True, timeout=120) as response:
        response.raise_for_status()
        with open(dest_path, "wb") as f:
            for chunk in response.iter_content(chunk_size=8192):
                f.write(chunk)
    logger.info("Descarga completada: %s", dest_path.name)


def upload_to_s3(s3_client, file_path: Path, bucket: str, s3_key: str) -> None:
    """Sube un archivo local a S3."""
    logger.info("Subiendo %s -> s3://%s/%s", file_path.name, bucket, s3_key)
    try:
        s3_client.upload_file(str(file_path), bucket, s3_key)
        logger.info("Carga exitosa: s3://%s/%s", bucket, s3_key)
    except ClientError as exc:
        logger.error("Error subiendo %s a S3: %s", file_path.name, exc)
        raise


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Ingesta de datos NYC TLC hacia la capa Bronze en S3."
    )
    parser.add_argument(
        "--bucket",
        default=DEFAULT_BUCKET,
        help=f"Nombre del bucket S3 destino (default: {DEFAULT_BUCKET})",
    )
    parser.add_argument(
        "--local-dir",
        type=Path,
        default=Path(__file__).resolve().parent / "tmp_data",
        help="Carpeta local donde buscar/descargar los archivos antes de subirlos.",
    )
    args = parser.parse_args()

    s3_client = boto3.client("s3")

    for item in DATASETS:
        local_file = args.local_dir / item["filename"]
        download_file(item["url"], local_file)
        upload_to_s3(s3_client, local_file, args.bucket, item["s3_key"])

    logger.info("Ingesta a capa Bronze finalizada correctamente.")


if __name__ == "__main__":
    main()
