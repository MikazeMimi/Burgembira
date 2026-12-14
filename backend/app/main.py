from decimal import Decimal
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, Field
from app.db import get_connection
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI(title="Burgembira Order API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # For local testing; tighten this for production
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

class OrderItemInput(BaseModel):
    menu_id: int = Field(gt=0)
    quantity: int = Field(gt=0)


class CreateOrderRequest(BaseModel):
    user_id: int = Field(gt=0)
    estimated_time: int = Field(default=15, ge=1, le=240)
    items: list[OrderItemInput] = Field(min_length=1)


class UpdateStatusRequest(BaseModel):
    status: str = Field(min_length=1, max_length=30)


class MenuAvailabilityRequest(BaseModel):
    is_available: bool
    stock: int | None = Field(default=None, ge=0)


class LoginRequest(BaseModel):
    email: str = Field(min_length=3, max_length=120)
    password: str = Field(min_length=1, max_length=120)


class RegisterRequest(BaseModel):
    name: str = Field(min_length=1, max_length=100)
    email: str = Field(min_length=3, max_length=120)
    password: str = Field(min_length=4, max_length=120)


@app.get("/health")
def health_check():
    try:
        with get_connection() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT 1;")
                cur.fetchone()
        return {"status": "ok", "database": "connected"}
    except Exception as exc:
        raise HTTPException(status_code=503, detail=f"Database unavailable: {exc}")


@app.post("/auth/login")
def login_user(payload: LoginRequest):
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute(
                """
                SELECT id, name, email, role
                FROM users
                WHERE email = %s AND password = %s;
                """,
                (payload.email.strip(), payload.password),
            )
            user = cur.fetchone()
            if not user:
                raise HTTPException(status_code=401, detail="Invalid email or password")
            return user


@app.post("/auth/register", status_code=201)
def register_user(payload: RegisterRequest):
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT id FROM users WHERE email = %s;", (payload.email.strip(),))
            if cur.fetchone():
                raise HTTPException(status_code=409, detail="Email already registered")

            cur.execute(
                """
                INSERT INTO users (name, email, password, role)
                VALUES (%s, %s, %s, 'customer')
                RETURNING id, name, email, role;
                """,
                (payload.name.strip(), payload.email.strip(), payload.password),
            )
            user = cur.fetchone()
            conn.commit()
            return user

@app.get("/users")
def list_users(role: str | None = "customer"):
    with get_connection() as conn:
        with conn.cursor() as cur:
            if role:
                cur.execute(
                    "SELECT id, name, email, role FROM users WHERE role = %s ORDER BY id DESC;",
                    (role,),
                )
            else:
                cur.execute("SELECT id, name, email, role FROM users ORDER BY id DESC;")
            return cur.fetchall()

@app.get("/menu")
def get_menu():
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT * FROM menu ORDER BY id;")
            return cur.fetchall()


@app.patch("/menu/{menu_id}/availability")
def update_availability(menu_id: int, payload: MenuAvailabilityRequest):
    with get_connection() as conn:
        with conn.cursor() as cur:
            if payload.stock is not None:
                cur.execute(
                    """
                    UPDATE menu
                    SET is_available = %s, stock = %s
                    WHERE id = %s
                    RETURNING *;
                    """,
                    (payload.is_available, payload.stock, menu_id),
                )
            else:
                cur.execute(
                    """
                    UPDATE menu
                    SET is_available = %s
                    WHERE id = %s
                    RETURNING *;
                    """,
                    (payload.is_available, menu_id),
                )
            row = cur.fetchone()
            if not row:
                raise HTTPException(status_code=404, detail="Menu item not found")
            conn.commit()
            return row


@app.post("/orders", status_code=201)
def create_order(payload: CreateOrderRequest):
    with get_connection() as conn:
        with conn.cursor() as cur:
            try:
                total = Decimal("0.00")
                resolved_items = []

                for item in payload.items:
                    cur.execute(
                        """
                        UPDATE menu
                        SET stock = stock - %s,
                            is_available = CASE WHEN stock - %s <= 0 THEN FALSE ELSE is_available END
                        WHERE id = %s AND is_available = TRUE AND stock >= %s
                        RETURNING id, price, stock;
                        """,
                        (item.quantity, item.quantity, item.menu_id, item.quantity),
                    )
                    updated = cur.fetchone()
                    if not updated:
                        conn.rollback()
                        raise HTTPException(
                            status_code=409,
                            detail=f"Menu item {item.menu_id} is sold out or has insufficient stock",
                        )
                    unit_price = Decimal(str(updated["price"]))
                    subtotal = unit_price * item.quantity
                    total += subtotal
                    resolved_items.append((item.menu_id, item.quantity, subtotal))

                cur.execute(
                    """
                    INSERT INTO orders (user_id, total, status, estimated_time)
                    VALUES (%s, %s, 'Preparing', %s)
                    RETURNING *;
                    """,
                    (payload.user_id, total, payload.estimated_time),
                )
                order = cur.fetchone()

                for menu_id, quantity, subtotal in resolved_items:
                    cur.execute(
                        """
                        INSERT INTO order_items (order_id, menu_id, quantity, subtotal)
                        VALUES (%s, %s, %s, %s);
                        """,
                        (order["id"], menu_id, quantity, subtotal),
                    )

                conn.commit()
                return {**order, "items_count": len(resolved_items)}
            except HTTPException:
                raise
            except Exception as exc:
                conn.rollback()
                raise HTTPException(status_code=400, detail=str(exc))


@app.get("/orders")
def list_orders(status: str | None = None, user_id: int | None = None):
    query = "SELECT * FROM orders WHERE 1=1"
    params = []
    if status:
        query += " AND status = %s"
        params.append(status)
    if user_id is not None:
        query += " AND user_id = %s"
        params.append(user_id)
    query += " ORDER BY id DESC;"

    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute(query, params)
            return cur.fetchall()


@app.patch("/orders/{order_id}/status")
def update_order_status(order_id: int, payload: UpdateStatusRequest):
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute(
                """
                UPDATE orders
                SET status = %s
                WHERE id = %s
                RETURNING *;
                """,
                (payload.status, order_id),
            )
            row = cur.fetchone()
            if not row:
                raise HTTPException(status_code=404, detail="Order not found")
            conn.commit()
            return row