import json
import os
import re
import secrets
import string
from datetime import datetime, timezone
from urllib.parse import urlparse
import boto3
from botocore.exceptions import ClientError

dynamodb = boto3.resource("dynamodb")
table = dynamodb.Table(os.environ["TABLE_NAME"])

MAX_URL_LENGTH = 2048
ALIAS_PATTERN = re.compile(r"^[a-zA-Z0-9-]{3,20}$")
RESERVED_CODES = {"stats"}


def response(status_code, payload):
    return {
        "statusCode": status_code,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps(payload),
    }


def lambda_handler(event, context):
    try:
        body = json.loads(event.get("body") or "{}")
    except json.JSONDecodeError:
        return response(400, {"error": "Invalid JSON request body."})

    long_url = (body.get("url") or "").strip()
    custom_alias = (body.get("alias") or "").strip()

    if not long_url:
        return response(400, {"error": "URL is required."})

    if not (long_url.startswith("http://") or long_url.startswith("https://")):
        return response(400, {"error": "URL must start with http:// or https://."})

    if len(long_url) > MAX_URL_LENGTH:
        return response(400, {"error": f"URL exceeds maximum length of {MAX_URL_LENGTH} characters."})

    parsed = urlparse(long_url)
    if not parsed.netloc:
        return response(400, {"error": "Please enter a valid destination URL."})

    api_domain = event.get("requestContext", {}).get("domainName", "").lower()
    if api_domain and parsed.netloc.lower() == api_domain:
        return response(400, {"error": "Shortening a link that already points to this service is not allowed."})

    if custom_alias:
        if not ALIAS_PATTERN.match(custom_alias):
            return response(400, {
                "error": "Custom alias must be 3-20 characters and contain only letters, numbers, and dashes."
            })
        if custom_alias.lower() in RESERVED_CODES:
            return response(400, {"error": f"The alias '{custom_alias}' is reserved."})

    alphabet = string.ascii_letters + string.digits
    created_at = datetime.now(timezone.utc).isoformat()

    try:
        # Cas 1 : L'utilisateur a fourni un alias personnalisé
        if custom_alias:
            try:
                table.put_item(
                    Item={
                        "code": custom_alias,
                        "longUrl": long_url,
                        "createdAt": created_at,
                        "clicks": 0,
                    },
                    ConditionExpression="attribute_not_exists(code)",
                )
                short_url = f"https://{api_domain}/{custom_alias}" if api_domain else custom_alias
                return response(200, {
                    "code": custom_alias,
                    "shortUrl": short_url,
                    "longUrl": long_url,
                    "createdAt": created_at,
                })
            except ClientError as err:
                if err.response["Error"]["Code"] == "ConditionalCheckFailedException":
                    return response(409, {"error": f"The alias '{custom_alias}' is already taken."})
                raise

        # Cas 2 : Génération aléatoire standard
        for _ in range(5):
            code = "".join(secrets.choice(alphabet) for _ in range(6))
            if code.lower() in RESERVED_CODES:
                continue
            try:
                table.put_item(
                    Item={
                        "code": code,
                        "longUrl": long_url,
                        "createdAt": created_at,
                        "clicks": 0,
                    },
                    ConditionExpression="attribute_not_exists(code)",
                )
                short_url = f"https://{api_domain}/{code}" if api_domain else code
                return response(200, {
                    "code": code,
                    "shortUrl": short_url,
                    "longUrl": long_url,
                    "createdAt": created_at,
                })
            except ClientError as err:
                if err.response["Error"]["Code"] == "ConditionalCheckFailedException":
                    continue
                raise

        return response(503, {"error": "Could not allocate a unique short code. Please try again."})

    except ClientError as err:
        print("DynamoDB ClientError:", err)
        return response(500, {"error": f"Database error: {err.response['Error']['Message']}"})
    except Exception as exc:
        print("Unexpected error:", exc)
        return response(500, {"error": "An unexpected server error occurred."})
