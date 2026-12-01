"""AWS S3 and SQS integration helpers with safe local-dev fallbacks."""

import json
import logging
import os
from typing import Any
import uuid

import boto3
from werkzeug.datastructures import FileStorage
from werkzeug.utils import secure_filename

logger = logging.getLogger(__name__)

ALLOWED_EXTENSIONS = {"png", "jpg", "jpeg", "webp", "gif"}
S3_KEY_PREFIX = "s3key:"


def _aws_region() -> str:
    return os.environ.get("AWS_REGION", "us-east-1")


def _s3_bucket() -> str:
    return os.environ.get("S3_BUCKET_NAME", "").strip()


def _sqs_queue_url() -> str:
    return os.environ.get("SQS_QUEUE_URL", "").strip()


def _is_allowed_image(filename: str) -> bool:
    return "." in filename and filename.rsplit(".", 1)[1].lower() in ALLOWED_EXTENSIONS


def upload_product_image(file_storage: FileStorage | None, product_name: str) -> str:
    """Upload an image to S3 in-memory (stateless) and return its reference key.

    Falls back to a placeholder image URL when S3_BUCKET_NAME is unset (local dev).
    """
    if file_storage is None or not file_storage.filename:
        label = product_name.strip().replace(" ", "+") or "Product"
        return f"https://placehold.co/600x400/0f172a/e2e8f0?text={label}"

    filename = secure_filename(file_storage.filename)
    if not _is_allowed_image(filename):
        raise ValueError("Unsupported image format. Allowed: png, jpg, jpeg, webp, gif.")

    bucket = _s3_bucket()
    if not bucket:
        logger.info("S3_BUCKET_NAME not set; skipping S3 upload for %s (local dev mode).", filename)
        label = product_name.strip().replace(" ", "+") or "Local+Upload"
        return f"https://placehold.co/600x400/0f172a/e2e8f0?text={label}"

    key = f"products/{uuid.uuid4().hex}-{filename}"
    content_type = file_storage.mimetype or "application/octet-stream"
    s3_client = boto3.client("s3", region_name=_aws_region())
    file_storage.stream.seek(0)
    s3_client.upload_fileobj(
        file_storage.stream,
        bucket,
        key,
        ExtraArgs={"ContentType": content_type},
    )
    return f"{S3_KEY_PREFIX}{key}"


def resolve_image_url(stored_ref: str, expires_in: int = 3600) -> str:
    """Resolve a stored image reference to an HTTP URL or S3 pre-signed URL."""
    if not stored_ref.startswith(S3_KEY_PREFIX):
        return stored_ref

    bucket = _s3_bucket()
    key = stored_ref[len(S3_KEY_PREFIX) :]
    if not bucket:
        return "https://placehold.co/600x400/0f172a/94a3b8?text=S3+Image"

    s3_client = boto3.client("s3", region_name=_aws_region())
    return s3_client.generate_presigned_url(
        "get_object",
        Params={"Bucket": bucket, "Key": key},
        ExpiresIn=expires_in,
    )


def publish_order_event(order_payload: dict[str, Any]) -> str:
    """Publish a checkout order event to Amazon SQS, or log in local dev mode."""
    queue_url = _sqs_queue_url()
    if not queue_url:
        logger.info("SQS_QUEUE_URL not set; simulated SQS message: %s", json.dumps(order_payload))
        return "local-dev-mock-msg-id"

    sqs_client = boto3.client("sqs", region_name=_aws_region())
    response = sqs_client.send_message(
        QueueUrl=queue_url,
        MessageBody=json.dumps(order_payload),
    )
    return response["MessageId"]
