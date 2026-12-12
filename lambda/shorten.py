import json
import os
import secrets
import string
from datetime import datetime, timezone
import boto3
from botocore.exceptions import ClientError

dynamodb = boto3.resource("dynamodb")
table = dynamodb.Table(os.environ["TABLE_NAME"])

def lambda_handler(event, context):
    try:
        body = json.loads(event.get("body") or "{}")
        long_url = body.get("url", "").strip()

        if not long_url or not (long_url.startswith("http://") or long_url.startswith("https://")):
            return {
                "statusCode": 400,
                "headers": {"Content-Type": "application/json"},
                "body": json.dumps({"error": "Valid URL starting with http:// or https:// is required"})
            }

        alphabet = string.ascii_letters + string.digits
        created_at = datetime.now(timezone.utc).isoformat()

        # Génère un code unique de 6 caractères et garantit l'absence de collision dans DynamoDB
        code = None
        for _ in range(5):
            candidate = "".join(secrets.choice(alphabet) for _ in range(6))
            try:
                table.put_item(
                    Item={
                        "short_code": candidate,
                        "long_url": long_url,
                        "created_at": created_at,
                        "clicks": 0
                    },
                    ConditionExpression="attribute_not_exists(short_code)"
                )
                code = candidate
                break
            except ClientError as err:
                if err.response["Error"]["Code"] != "ConditionalCheckFailedException":
                    raise

        if not code:
            return {
                "statusCode": 500,
                "headers": {"Content-Type": "application/json"},
                "body": json.dumps({"error": "Failed to generate a unique short code"})
            }

        domain = event.get("requestContext", {}).get("domainName", "")
        short_url = f"https://{domain}/{code}" if domain else code

        return {
            "statusCode": 200,
            "headers": {"Content-Type": "application/json"},
            "body": json.dumps({
                "code": code,
                "shortUrl": short_url,
                "longUrl": long_url,
                "createdAt": created_at
            })
        }
    except Exception as e:
        return {
            "statusCode": 500,
            "headers": {"Content-Type": "application/json"},
            "body": json.dumps({"error": str(e)})
        }
