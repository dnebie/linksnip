# 🔗 LinkSnip — Serverless URL Shortener

**LinkSnip** is a fast, lightweight, serverless URL shortener built on AWS using **Amazon S3**, **API Gateway**, **AWS Lambda**, and **Amazon DynamoDB**, provisioned with **Terraform**.

- **Live Demo:** [LinkSnip on Amazon S3](http://linksnip-nebie-cloud-portfolio-2026.s3-website.eu-north-1.amazonaws.com)

![LinkSnip Preview](./screenshots/landing-page.png)

---
## ⚡ Week 2: Serverless Backend (Lambda + API Gateway)
- **API Endpoint:** `https://amazonaws.com`
![Week 2 API Demo](screenshots/week2-demo.png)

### ⚠️ Note on Current Limitations (Week 2)
Newly generated short codes (such as `/xq5suo`) do not redirect yet because **the `shorten` and `redirect` Lambda functions are stateless and do not share memory**. Currently, `redirect` only resolves hardcoded sample codes (`/abc123`, `/tfdocs`, `/github`). Persistent storage will be added in **Week 3** using **Amazon DynamoDB**.


## 🏗️ Architecture

![LinkSnip Architecture](./screenshots/architecture.png)

1. **Frontend (Amazon S3):** Hosts the static HTML, CSS, and JavaScript web application.
2. **API Layer (Amazon API Gateway):** Receives `POST /shorten` requests from the browser and forwards `GET /{code}` redirection requests.
3. **Compute Layer (AWS Lambda):** Generates a unique short code for new URLs and looks up original URLs on redirect.
4. **Database Layer (Amazon DynamoDB):** Stores mappings between short codes and original URLs.

## 🔒 AWS Account Security & Budget
![MFA Setup](screenshots/mfa-setup.png)
![AWS Zero-Spend Budget](screenshots/budget-alert.png)
