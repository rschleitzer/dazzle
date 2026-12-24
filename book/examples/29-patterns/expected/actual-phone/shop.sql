-- Generated from the schema shop. Do not edit.

-- Someone who buys.
CREATE TABLE customer (
    id INTEGER PRIMARY KEY,
    full_name TEXT NOT NULL,
    email TEXT NOT NULL,
    phone_number TEXT,
    greeting TEXT DEFAULT 'Dear "valued" customer'
);

-- What a customer ordered on one day.
CREATE TABLE purchase_order (
    id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customer (id),
    state TEXT DEFAULT 'open' CHECK (state IN ('open', 'paid', 'shipped')),
    placed_on DATE NOT NULL
);

-- Something the shop sells.
CREATE TABLE article (
    id INTEGER PRIMARY KEY,
    title TEXT NOT NULL,
    "group" TEXT,
    price_cents INTEGER NOT NULL
);

-- One article of an order.
CREATE TABLE order_line (
    id INTEGER PRIMARY KEY,
    purchase_order_id INTEGER NOT NULL REFERENCES purchase_order (id),
    article_id INTEGER NOT NULL REFERENCES article (id),
    quantity INTEGER DEFAULT 1,
    unit_price_cents INTEGER NOT NULL
);
