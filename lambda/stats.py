import json
import os
from decimal import Decimal
import boto3
from botocore.exceptions import ClientError

dynamodb = boto3.resource("dynamodb")
table = dynamodb.Table(os.environ["TABLE_NAME"])


def response(status_code, payload):
    return {
        "statusCode": status_code,
        "headers": {
            "Content-Type": "application/json",
            "Cache-Control": "no-store",
        },
        "body": json.dumps(
            payload,
            default=lambda v: int(v) if isinstance(v, Decimal) else str(v),
        ),
    }


def lambda_handler(event, context):
    path_params = event.get("pathParameters") or {}
    code = path_params.get("code", "").strip()

    if not code:
        return response(400, {"error": "Short code is required."})

    try:
        res = table.get_item(Key={"code": code})
        item = res.get("Item")
    except ClientError as err:
        print("DynamoDB ClientError:", err)
        return response(500, {"error": "Database error while retrieving stats."})

    if not item:
        return response(404, {"error": f"No stats found for short code '{code}'."})

    return response(200, {
        "code": item["code"],
        "longUrl": item["longUrl"],
        "createdAt": item.get("createdAt"),
        "clicks": int(item.get("clicks", 0)),
    })

