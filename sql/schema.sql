DROP TABLE IF EXISTS transactions;

CREATE TABLE transactions (
    transaction_id INTEGER PRIMARY KEY,
    transaction_date DATE NOT NULL,
    customer_id INTEGER NOT NULL,
    market TEXT NOT NULL,
    product TEXT NOT NULL,
    acquisition_channel TEXT NOT NULL,
    transaction_value_gbp REAL NOT NULL,
    fee_revenue_gbp REAL NOT NULL,
    direct_cost_gbp REAL NOT NULL,
    status TEXT NOT NULL
);
