# Política de confianza (Trust Policy): permite que AWS Glue asuma este rol

data "aws_iam_policy_document" "glue_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type = "Service"
      identifiers = ["glue.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}


# Rol IAM que usarán los jobs de AWS Glue del proyecto

resource "aws_iam_role" "glue_role" {
  name = "${var.project_name}-${var.environment}-glue-role"
  assume_role_policy = data.aws_iam_policy_document.glue_assume_role.json
}


# Política inline con permisos acotados al bucket del Lakehouse y a logs de Glue

data "aws_iam_policy_document" "glue_lakehouse_policy" {
  # 1. Listar el bucket para inspeccionar prefijos/objetos
  statement {
    sid = "AllowListLakehouseBucket"
    effect = "Allow"
    actions = [
      "s3:ListBucket",
      "s3:GetBucketLocation"
    ]
    resources = [
      aws_s3_bucket.lakehouse.arn
    ]
  }


  # 2. Leer y escribir objetos dentro del bucket (bronze, silver, gold, scripts, etc.)

  statement {
    sid = "AllowReadWriteLakehouseObjects"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject"
    ]
    resources = [
      "${aws_s3_bucket.lakehouse.arn}/*"
    ]
  }

  # 3. Permitir a Glue escribir logs en CloudWatch Logs
  statement {
    sid = "AllowGlueCloudWatchLogs"
    effect = "Allow"
    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]
    resources = [
      "arn:aws:logs:${var.aws_region}:*:log-group:/aws-glue/*"
    ]
  }
}

# Adjunta la política al rol de Glue
resource "aws_iam_role_policy" "glue_lakehouse_policy" {
  name = "${var.project_name}-${var.environment}-glue-lakehouse-policy"
  role = aws_iam_role.glue_role.id
  policy = data.aws_iam_policy_document.glue_lakehouse_policy.json
}