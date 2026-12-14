import pandas as pd

df = pd.read_csv("data/telco.csv")
df.columns = df.columns.str.lower()

print(df.shape)
print("Duplicate IDs:", df["customerid"].duplicated().sum())

df["totalcharges"] = pd.to_numeric(df["totalcharges"], errors="coerce").fillna(0)
df["churn_flag"] = (df["churn"] == "Yes").astype(int)

df[["customerid", "gender", "seniorcitizen", "partner", "dependents",
    "tenure", "churn_flag"]].to_csv("data/customers.csv", index=False)
df[["customerid", "phoneservice", "internetservice", "onlinesecurity",
    "techsupport", "streamingtv"]].to_csv("data/services.csv", index=False)
df[["customerid", "contract", "paperlessbilling", "paymentmethod",
    "monthlycharges", "totalcharges"]].to_csv("data/billing.csv", index=False)

print("Files created successfully")