URLS = {
    "abc123": "https://amazon.com",
    "tfdocs": "https://terraform.io",
    "github": "https://github.com"
}

def lambda_handler(event, context):
    path_params = event.get("pathParameters") or {}
    code = path_params.get("code", "")

    long_url = URLS.get(code)
    if not long_url:
        return {
            "statusCode": 404,
            "headers": {"Content-Type": "text/plain"},
            "body": f"Short code '{code}' not found."
        }

    return {
        "statusCode": 302,
        "headers": {
            "Location": long_url
        }
    }
