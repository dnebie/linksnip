# 🔗 LinkSnip — Serverless URL Shortener

**LinkSnip** is a fast, lightweight, serverless URL shortener built on AWS (`eu-north-1`) using **Amazon S3**, **API Gateway**, **AWS Lambda**, and **Amazon DynamoDB**, provisioned 100% with **Terraform**.

- **Live Web App:** http://amazonaws.com
- **API Endpoint:** https://amazonaws.com

## 🚀 Project Milestones
- **Week 1 — Static Frontend:** Hosted HTML/CSS/JS on Amazon S3 static website hosting.
- **Week 2 — Serverless API:** Built `POST /shorten` and `GET /{code}` using API Gateway HTTP API and Python 3.12 Lambda functions.
- **Week 3 — Full Persistence & Analytics:** Added Amazon DynamoDB (`PAY_PER_REQUEST`, encryption at rest, PITR), collision-safe code generation, and atomic click tracking.

## 🗄️ Week 3 Demo: End-to-End Persistence (DynamoDB)

![Week 3 LinkSnip UI](screenshots/week3-shorten-ui.png)
![Week 3 DynamoDB Persistence](screenshots/week3-dynamodb-items.png)

## 🏗 Architecture

![LinkSnip Architecture](screenshots/architecture.png)

1. **Frontend (Amazon S3):** Hosts the static web interface.
2. **API Layer (Amazon API Gateway):** Routes `POST /shorten` and `GET /{code}` requests with CORS enabled.
3. **Compute Layer (AWS Lambda):** Generates unique 6-character codes (`attribute_not_exists`) and executes HTTP 302 redirects with atomic click increments.
4. **Database Layer (Amazon DynamoDB):** Persists `short_code` mappings, timestamps, and click counters under least-privilege IAM permissions.

## 🔒 AWS Account Security & Budget

![MFA Setup](screenshots/mfa-setup.png)
![AWS Zero-Spend Budget](screenshots/budget-alert.png)
