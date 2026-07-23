from pathlib import Path
import sqlite3
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
db_path = ROOT / "data" / "financial_operations.db"
sql_path = ROOT / "sql" / "analysis.sql"

with sqlite3.connect(db_path) as connection:
    monthly = pd.read_sql_query(
        """
        SELECT strftime('%Y-%m', transaction_date) month,
               ROUND(SUM(fee_revenue_gbp), 2) fee_revenue_gbp,
               ROUND(SUM(fee_revenue_gbp-direct_cost_gbp), 2) contribution_gbp,
               COUNT(*) transactions
        FROM transactions
        GROUP BY 1
        ORDER BY 1
        """,
        connection,
    )
    market = pd.read_sql_query(
        """
        SELECT market,
               COUNT(*) transactions,
               ROUND(SUM(fee_revenue_gbp-direct_cost_gbp), 2) contribution_gbp
        FROM transactions
        GROUP BY market
        ORDER BY contribution_gbp DESC
        """,
        connection,
    )

print("Latest monthly results")
print(monthly.tail().to_string(index=False))
print("\nMarket contribution")
print(market.to_string(index=False))
print("\nOpen sql/analysis.sql for the full set of queries.")
