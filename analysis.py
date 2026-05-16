from sqlalchemy import create_engine
import pandas as pd
import matplotlib.pyplot as plt
from dotenv import load_dotenv
import os

load_dotenv()

DB_USER = os.getenv("DB_USER")
DB_PASSWORD = os.getenv("DB_PASSWORD")
DB_HOST = os.getenv("DB_HOST")
DB_PORT = os.getenv("DB_PORT")
DB_NAME = os.getenv("DB_NAME")

engine = create_engine(
    f"postgresql+psycopg2://{DB_USER}:{DB_PASSWORD}@{DB_HOST}:{DB_PORT}/{DB_NAME}"
)
query_top_sellers = """
SELECT
    LEFT(seller_id, 6) AS seller_short,
    ROUND(SUM(price + shipping_charges)::numeric, 2) AS total_revenue
FROM order_items
GROUP BY seller_id
ORDER BY total_revenue DESC
LIMIT 10;
"""

top_sellers = pd.read_sql(query_top_sellers, engine)

print(top_sellers.to_string(index=False))

top_sellers.plot(
    kind="bar",
    x="seller_short",
    y="total_revenue",
    legend=False,
    figsize=(10, 6)
)

plt.title("Top 10 Sellers by Revenue", fontsize=16)
plt.xlabel("Seller ID", fontsize=12)
plt.ylabel("Revenue ($)", fontsize=12)
plt.xticks(rotation=45)

plt.tight_layout()
plt.savefig("images/top_sellers_revenue.png", dpi=300)
plt.show()

query_products = """
SELECT
    LEFT(product_id, 6) AS product_short,

    ROUND(SUM(price + shipping_charges)::numeric, 2) AS total_revenue

FROM order_items

GROUP BY product_id

ORDER BY total_revenue DESC

LIMIT 10;
"""

top_products = pd.read_sql(query_products, engine)

top_products.plot(
    kind='bar',
    x='product_short',
    y='total_revenue',
    legend=False,
    figsize=(10,6)
)

plt.title("Top 10 Products by Revenue", fontsize=16)
plt.xlabel("Product ID", fontsize=12)
plt.ylabel("Revenue ($)", fontsize=12)

plt.xticks(rotation=45)

plt.tight_layout()

plt.savefig("images/top_products_revenue.png")

plt.show()

query_shipping = """
SELECT
    LEFT(product_id, 6) AS product_short,

    ROUND(AVG(shipping_charges)::numeric, 2) AS avg_shipping

FROM order_items

GROUP BY product_id

HAVING COUNT(*) >= 3

ORDER BY avg_shipping DESC

LIMIT 10;
"""

shipping_costs = pd.read_sql(query_shipping, engine)

shipping_costs.plot(
    kind='bar',
    x='product_short',
    y='avg_shipping',
    legend=False,
    figsize=(10,6)
)

plt.title("Products with Highest Average Shipping Cost", fontsize=16)
plt.xlabel("Product ID", fontsize=12)
plt.ylabel("Average Shipping Cost ($)", fontsize=12)

plt.xticks(rotation=45)

plt.tight_layout()

plt.savefig("images/high_shipping_products.png")

plt.show()

query_prices = """
SELECT price
FROM order_items
WHERE price IS NOT NULL;
"""

prices = pd.read_sql(query_prices, engine)

prices.plot(
    kind='hist',
    y='price',
    bins=30,
    figsize=(10,6),
    legend=False
)

plt.title("Distribution of Product Prices", fontsize=16)
plt.xlabel("Price ($)", fontsize=12)

plt.tight_layout()

plt.savefig("images/price_distribution.png")

plt.show()