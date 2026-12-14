-- USERS

CREATE TABLE IF NOT EXISTS users (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(120) UNIQUE NOT NULL,
    password VARCHAR(120) NOT NULL,
    role VARCHAR(20) NOT NULL
);

-- MENU

CREATE TABLE IF NOT EXISTS menu (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price NUMERIC(10,2) NOT NULL,
    category VARCHAR(20) NOT NULL,
    is_available BOOLEAN DEFAULT TRUE,
    stock INTEGER DEFAULT 100
);

-- ORDERS

CREATE TABLE IF NOT EXISTS orders (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL,
    total NUMERIC(10,2) NOT NULL,
    status VARCHAR(30) DEFAULT 'Preparing',
    estimated_time INTEGER DEFAULT 15,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_orders_user
    FOREIGN KEY (user_id)
    REFERENCES users(id)
);

-- ORDER ITEMS

CREATE TABLE IF NOT EXISTS order_items (
    id SERIAL PRIMARY KEY,
    order_id INTEGER NOT NULL,
    menu_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL,
    subtotal NUMERIC(10,2) NOT NULL,

    CONSTRAINT fk_order_items_order
    FOREIGN KEY (order_id)
    REFERENCES orders(id),

    CONSTRAINT fk_order_items_menu
    FOREIGN KEY (menu_id)
    REFERENCES menu(id)
);

-- DEFAULT ADMIN

INSERT INTO users (
    name,
    email,
    password,
    role
)
VALUES (
    'Admin',
    'admin@burgembira.com',
    '123456',
    'admin'
)
ON CONFLICT (email) DO NOTHING;

-- DEFAULT MENU

INSERT INTO menu (
    name,
    price,
    category,
    stock
)
VALUES
(
    'Burger Ayam Special',
    12.00,
    'Food',
    100
),
(
    'Burger Daging Cheese',
    15.00,
    'Food',
    100
),
(
    'Iced Lemon Tea',
    4.00,
    'Drink',
    100
),
(
    'Chocolate Milkshake',
    7.00,
    'Drink',
    100
)
ON CONFLICT DO NOTHING;
