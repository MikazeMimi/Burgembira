# Burgembira 🍔🥤

Burgembira is a mobile restaurant ordering system developed for the DevOps Essentials course project. The system allows customers to browse menu items, place orders, track order status, and view order history, while administrators manage customers, incoming orders, and order completion.

---

# Team Members

| Role | Responsibility |
|--------|----------------|
| Wan Afiq | Flutter Mobile Application |
| Nazmi | FastAPI Backend & PostgreSQL Database |
| Husain | Docker & Docker Compose |
| Syahmi | GitHub Actions CI/CD |
| Nabil Irfan | Testing, Documentation & Verification |

---

# Technology Stack

## Frontend

- Flutter
- Provider State Management

## Backend

- FastAPI
- Python 3.13

## Database

- PostgreSQL

## DevOps

- Docker
- Docker Compose
- GitHub Actions
- GitHub

---

# Project Structure

```text
Burgembira
│
├── burgembira
│   └── Flutter Application
│
├── backend
│   ├── app
│   │   ├── main.py
│   │   ├── db.py
│   │   ├── config.py
│   │   └── __init__.py
│   │
│   ├── Dockerfile
│   ├── requirements.txt
│   ├── schema.sql
│   ├── .env
│   └── .env.example
│
├── docker-compose.yml
│
└── .github
    └── workflows
        └── ci.yml
```

---

# Features

## Customer

- Register Account
- Login
- View Menu
- Add Items To Cart
- Checkout Order
- View Active Orders
- View Order History
- Track Order Status
- Logout

## Admin / Kitchen

- Login
- View Customer Accounts
- View Active Orders
- Mark Order Ready For Pickup
- Mark Order Completed
- View Order History
- Logout

---

# Order Workflow

```text
Customer Places Order
          ↓
Preparing
          ↓
Ready To Pick Up
          ↓
Completed
```

---

# Environment Variables

Create a `.env` file inside the backend folder.

Example:

```env
DATABASE_URL=postgresql://syahmi:041024@db:5432/burgembira
```

---

# Running Backend Locally

## Backend

```bash
cd backend

python -m venv .venv

.venv\Scripts\activate

python -m pip install -r requirements.txt

uvicorn app.main:app --reload
```

Backend URL:

```text
http://127.0.0.1:8000
```

Swagger Documentation:

```text
http://127.0.0.1:8000/docs
```

---

# Running With Docker Compose

From the project root:

```bash
docker compose up --build
```

Stop containers:

```bash
docker compose down
```

Remove containers and volumes:

```bash
docker compose down -v
```

---

# Health Check

Backend health endpoint:

```text
GET /health
```

Response:

```json
{
  "status": "ok",
  "database": "connected"
}
```

---

# CI/CD

GitHub Actions automatically runs when:

- Code is pushed
- Pull Requests are created

Checks include:

- Dependency installation
- FastAPI validation
- Backend build verification

---

# Database Schema

Main tables:

- users
- menu
- orders
- order_items

Default data inserted:

- Admin Account
- Burger Ayam Special
- Burger Daging Cheese
- Iced Lemon Tea
- Chocolate Milkshake

---

# Verification Scenarios

The following scenarios were tested:

- Docker Compose startup
- PostgreSQL health check
- FastAPI health endpoint
- Customer order creation
- Admin order processing
- Container persistence
- GitHub Actions workflow execution

---

# Known Limitations

- Local payment simulation only
- No JWT authentication
- No email notifications
- No real payment gateway integration

---

# License

Developed for educational purposes under the DevOps Essentials course project.