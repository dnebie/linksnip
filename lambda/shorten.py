import json
import secrets
import string

def lambda_handler(event, context):
    try:
        body = json.loads(event.get("body") or "{}")
        long_url = body.get("url", "").strip()

        if not long_url:
            return {
                "statusCode": 400,
                "headers": {"Content-Type": "application/json"},
                "body": json.dumps({"error": "URL is required"})
            }

        alphabet = string.ascii_letters + string.digits
        code = "".join(secrets.choice(alphabet) for _ in range(6))

        domain = event.get("requestContext", {}).get("domainName", "")
        short_url = f"https://{domain}/{code}" if domain else code

        return {
            "statusCode": 200,
            "headers": {"Content-Type": "application/json"},
            "body": json.dumps({
                "code": code,
                "shortUrl": short_url,
                "longUrl": long_url
            })
        }
    except Exception as e:
        return {
            "statusCode": 500,
            "headers": {"Content-Type": "application/json"},
            "body": json.dumps({"error": str(e)})
        }
