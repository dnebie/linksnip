# 🔗 LinkSnip — Serverless URL Shortener

**LinkSnip** is a fast, lightweight, serverless URL shortener built on AWS (`eu-north-1`) using **Amazon S3**, **API Gateway**, **AWS Lambda**, and **Amazon DynamoDB**, provisioned with **Terraform**.

- **Live Web App:** http://linksnip-nebie-cloud-portfolio-2026.s3-website.eu-north-1.amazonaws.com
- **API Endpoint:** https://s5bgykwe6i.execute-api.eu-north-1.amazonaws.com

## 🚀 Project Milestones

- **Week 1 — Safe AWS Setup & Landing Page on S3:** Hosted HTML/CSS/JS on Amazon S3 static website hosting.
- **Week 2 — Shorten & Redirect with Lambda and API Gateway:** Built `POST /shorten` and `GET /{code}` endpoints with API Gateway and Python Lambda handlers.
- **Week 3 — Store Links in DynamoDB & Handle Bad Input:** Added an on-demand DynamoDB `links` table with function-scoped IAM (`PutItem`/`GetItem`), collision-safe conditional writes (`attribute_not_exists`), and strict HTTP 400/500 validation.
- **Week 4 — Click Tracking, Link Statistics & Custom Aliases:** Upgraded `redirect` with atomic `UpdateItem` click counters (`ADD clicks :one`), added `GET /stats/{code}` endpoint and UI section, and implemented optional 3–20 character custom aliases with conflict detection (`HTTP 409`).

## 🗄️ Week 3 Demo: End-to-End Persistence (DynamoDB)

![Week 3 LinkSnip UI](screenshots/week3-shorten-ui.png)
![Week 3 DynamoDB Persistence](screenshots/week3-dynamodb-items.png)

## 🏗 Architecture

![LinkSnip Architecture](screenshots/architecture.png)

```text
[Browser]
   ├──► [Amazon S3] (Static Web Hosting: index.html, style.css, app.js)
   └──► [Amazon API Gateway] (HTTP API v2 + CORS)
           ├── POST /shorten     ──► [Lambda: shorten]  ──► [DynamoDB: PutItem]
           ├── GET /{code}       ──► [Lambda: redirect] ──► [DynamoDB: UpdateItem (+1 click)]
           └── GET /stats/{code} ──► [Lambda: stats]    ──► [DynamoDB: GetItem]
```

1. **Frontend (Amazon S3):** Hosts the static web interface with URL shortening, custom alias input, and a real-time link statistics lookup section.
2. **API Layer (Amazon API Gateway):** Routes `POST /shorten`, `GET /{code}`, and `GET /stats/{code}` requests with CORS enabled.
3. **Compute Layer (AWS Lambda):**
   - `linksnip-shorten`: Validates URLs and optional custom aliases (`^[a-zA-Z0-9-]{3,20}$`), prevents collisions via `attribute_not_exists(code)`, and initializes `clicks = 0`.
   - `linksnip-redirect`: Atomically increments `clicks` using `ADD clicks :one` and executes HTTP 302 redirects.
   - `linksnip-stats`: Fetches `longUrl`, `createdAt`, and `clicks` for any valid short code or alias.
4. **Database Layer (Amazon DynamoDB):** Persists `code`, `longUrl`, `createdAt`, and `clicks` items in the `links` table under least-privilege, function-scoped IAM policies (`PutItem`, `UpdateItem`, `GetItem`).

## 🔌 API Routes

| Method | Route | Description | Status Codes |
| :--- | :--- | :--- | :--- |
| `POST` | `/shorten` | Creates a short link from `{"url": "...", "alias": "..."}` (`alias` optional). | `200`, `400`, `409`, `500` |
| `GET` | `/{code}` | Atomically increments `clicks` by 1 and redirects to `longUrl`. | `302`, `400`, `404`, `500` |
| `GET` | `/stats/{code}` | Returns JSON with `code`, `longUrl`, `createdAt`, and `clicks`. | `200`, `400`, `404`, `500` |

## 🛠️ Setup & Deployment

1. **Clone the repository:**
   ```bash
   git clone https://github.com/dnebie/linksnip.git
   cd linksnip
   ```
2. **Initialize and deploy AWS resources with Terraform:**
   ```bash
   terraform init
   terraform apply
   ```
3. **Verify outputs:** Terraform provisions the S3 static website, DynamoDB table, IAM roles/policies, Lambda functions, and API Gateway HTTP routes automatically.

## 🔒 AWS Account Security & Budget

![MFA Setup](screenshots/mfa-setup.png)
![AWS Zero-Spend Budget](screenshots/budget-alert.png)

## 🧹 Cleanup (End of Internship)

Once the internship evaluation is complete, delete all provisioned AWS resources to avoid any unexpected charges:

1. **Destroy all Terraform-managed infrastructure** (S3 bucket & objects, API Gateway HTTP API, Lambda functions `shorten`/`redirect`/`stats`, IAM roles & policies, and DynamoDB `links` table):
   ```bash
   terraform destroy
   ```
   *(If S3 bucket deletion fails due to non-empty versioning, run `aws s3 rm s3://linksnip-nebie-cloud-portfolio-2026 --recursive` first, then re-run `terraform destroy`.)*
2. **Verify deletion in AWS Console:** Confirm that the API Gateway API, 3 Lambda functions, DynamoDB table, and S3 bucket are completely removed.
3. **Check AWS Billing:** Open **AWS Billing & Cost Management** to confirm zero unexpected charges and ensure your Zero-Spend Budget alert remains active.
