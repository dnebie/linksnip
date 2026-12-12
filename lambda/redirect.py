import os
import boto3
from botocore.exceptions import ClientError

dynamodb = boto3.resource("dynamodb")
table = dynamodb.Table(os.environ["TABLE_NAME"])

FALLBACK_URLS = {
    "abc123": "https://amazon.com",
    "tfdocs": "https://terraform.io",
    "github": "https://github.com"
}

def lambda_handler(event, context):
    path_params = event.get("pathParameters") or {}
    code = path_params.get("code", "").strip()

    if not code:
        return {
            "statusCode": 400,
            "headers": {"Content-Type": "text/plain"},
            "body": "Short code is required."
        }

    try:
        res = table.get_item(Key={"code": code})
        item = res.get("Item")
    except ClientError:
        return {
            "statusCode": 500,
            "headers": {"Content-Type": "text/plain"},
            "body": "Service temporarily unavailable while resolving link."
        }

    if item and "longUrl" in item:
        return {
            "statusCode": 302,
            "headers": {
                "Location": item["longUrl"],
                "Cache-Control": "no-store"
            }
        }

    if code in FALLBACK_URLS:
        return {
            "statusCode": 302,
            "headers": {"Location": FALLBACK_URLS[code]}
        }

    return {
        "statusCode": 404,
        "headers": {"Content-Type": "text/plain"},
        "body": f"Short code '{code}' not found."
    }
