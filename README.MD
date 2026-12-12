# 🔗 LinkSnip — Serverless URL Shortener

**LinkSnip** is a fast, lightweight, serverless URL shortener built on AWS (`eu-north-1`) using **Amazon S3**, **API Gateway**, **AWS Lambda**, and **Amazon DynamoDB**, provisioned with **Terraform**.

- **Live Web App:** http://linksnip-nebie-cloud-portfolio-2026.s3-website.eu-north-1.amazonaws.com
- **API Endpoint:** https://s5bgykwe6i.execute-api.eu-north-1.amazonaws.com

## 🚀 Project Milestones
- **Week 1 — Safe AWS Setup & Landing Page on S3:** Hosted HTML/CSS/JS on Amazon S3 static website hosting.
- **Week 2 — Shorten & Redirect with Lambda and API Gateway:** Built `POST /shorten` and `GET /{code}` endpoints with API Gateway and Python Lambda handlers.
- **Week 3 — Store Links in DynamoDB & Handle Bad Input:** Added an on-demand DynamoDB links table with function-scoped IAM (PutItem/GetItem), collision-safe conditional writes (attribute_not_exists), and strict HTTP 400/500 validation.

## 🗄️ Week 3 Demo: End-to-End Persistence (DynamoDB)

![Week 3 LinkSnip UI](screenshots/week3-shorten-ui.png)
![Week 3 DynamoDB Persistence](screenshots/week3-dynamodb-items.png)

## 🏗 Architecture

![LinkSnip Architecture](screenshots/architecture.png)

1. **Frontend (Amazon S3):** Hosts the static web interface.
2. **API Layer (Amazon API Gateway):** Routes `POST /shorten` and `GET /{code}` requests with CORS enabled.
3. **Compute Layer (AWS Lambda):** Generates unique 6-character codes (attribute_not_exists(code)) and executes HTTP 302 redirects with strict URL validation.
4. **Database Layer (Amazon DynamoDB):** Persists code, longUrl, and createdAt items in the links table under function-scoped IAM permissions (PutItemvs.GetItem).

## 🔒 AWS Account Security & Budget

![MFA Setup](screenshots/mfa-setup.png)
![AWS Zero-Spend Budget](screenshots/budget-alert.png)
