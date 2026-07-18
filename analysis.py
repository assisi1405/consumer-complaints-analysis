"""
Consumer Complaints Analysis
Dataset: CFPB Consumer Complaints (2017-2023)
Tools: Python (Pandas), MS Excel for source data

Answers:
  1. Do consumer complaints show any seasonal pattern?
  2. Which products generate the most complaints, and what are their
     most common issues?
  3. How are complaints typically resolved?
  4. What can be learned from complaints with untimely responses?
"""

import pandas as pd

# ---------------------------------------------------------------------------
# 1. Load and clean data
# ---------------------------------------------------------------------------
df = pd.read_excel("data/Consumer_Complaints.xlsx")
df["Date received"] = pd.to_datetime(df["Date received"])
df["year"] = df["Date received"].dt.year
df["month"] = df["Date received"].dt.month

# ---------------------------------------------------------------------------
# Q1: Seasonality (use only complete calendar years to avoid partial-year bias)
# ---------------------------------------------------------------------------
full_years = df[df["year"].between(2018, 2022)]
monthly_pattern = full_years.groupby("month").size().rename("complaint_count")

print("=== Complaints by Month (2018-2022, full years only) ===")
print(monthly_pattern)
print(f"Peak month: {monthly_pattern.idxmax()}  |  Lowest month: {monthly_pattern.idxmin()}\n")

# ---------------------------------------------------------------------------
# Q2: Top products and their most common issues
# ---------------------------------------------------------------------------
top_products = df["Product"].value_counts()
print("=== Complaint Volume by Product ===")
print(top_products, "\n")

top_product = top_products.idxmax()
top_issues = df.loc[df["Product"] == top_product, "Issue"].value_counts().head(5)
print(f"=== Top Issues for '{top_product}' ===")
print(top_issues, "\n")

# ---------------------------------------------------------------------------
# Q3: How complaints are typically resolved
# ---------------------------------------------------------------------------
resolution = df["Company response to consumer"].value_counts()
resolution_pct = (resolution / resolution.sum() * 100).round(2)
print("=== Company Response to Consumer (%) ===")
print(resolution_pct, "\n")

# ---------------------------------------------------------------------------
# Q4: What untimely responses reveal
# ---------------------------------------------------------------------------
known = df[df["Timely response?"].notna()].copy()
known["is_untimely"] = (known["Timely response?"] == "No").astype(int)

# 4a. Untimely rate by product
untimely_by_product = known.groupby("Product")["is_untimely"].agg(
    total="count", untimely="sum"
)
untimely_by_product["untimely_pct"] = (
    untimely_by_product["untimely"] / untimely_by_product["total"] * 100
).round(2)
untimely_by_product = untimely_by_product.sort_values("untimely_pct", ascending=False)
print("=== Untimely Response Rate by Product ===")
print(untimely_by_product, "\n")

# 4b. Outcome comparison: timely vs. untimely
known["got_monetary_relief"] = (
    known["Company response to consumer"] == "Closed with monetary relief"
).astype(int)
outcome_comparison = known.groupby("is_untimely")["got_monetary_relief"].mean() * 100
print("=== % Closed with Monetary Relief: Timely (0) vs Untimely (1) ===")
print(outcome_comparison.round(2), "\n")

# 4c. Submission channel for untimely responses
untimely_channel = known.loc[known["is_untimely"] == 1, "Submitted via"].value_counts()
print("=== Untimely Responses by Submission Channel ===")
print(untimely_channel)
