import os
import boto3

dynamodb = boto3.resource("dynamodb")
table = dynamodb.Table(os.environ["TABLE_NAME"])

# Fallback rétrocompatible pour les exemples de démonstration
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
            "body": "Missing short code."
        }

    # 1. Recherche dans DynamoDB et incrémentation atomique du compteur de clics
    response = table.get_item(Key={"short_code": code})
    item = response.get("Item")

    if item and "long_url" in item:
        table.update_item(
            Key={"short_code": code},
            UpdateExpression="SET clicks = if_not_exists(clicks, :zero) + :inc",
            ExpressionAttributeValues={":zero": 0, ":inc": 1}
        )
        return {
            "statusCode": 302,
            "headers": {
                "Location": item["long_url"],
                "Cache-Control": "no-store"
            }
        }

    # 2. Fallback sur les codes de démonstration statiques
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
