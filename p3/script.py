import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
from sklearn.model_selection import train_test_split
from sklearn.linear_model import LinearRegression
from sklearn.ensemble import RandomForestRegressor
from sklearn.metrics import r2_score, mean_squared_error, mean_absolute_error

df = pd.read_csv("insurance.csv")

df_encoded = pd.get_dummies(df, columns=["sex", "smoker", "region"], drop_first=True)

X = df_encoded.drop(columns=["charges"])
y = df_encoded["charges"]

X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.2, random_state=42
)

lr_model = LinearRegression()
lr_model.fit(X_train, y_train)
lr_preds = lr_model.predict(X_test)

rf_model = RandomForestRegressor(n_estimators=200, max_depth=6, random_state=42)
rf_model.fit(X_train, y_train)
rf_preds = rf_model.predict(X_test)

def evaluate(name, y_true, y_pred):
    r2 = r2_score(y_true, y_pred)
    rmse = np.sqrt(mean_squared_error(y_true, y_pred))
    mae = mean_absolute_error(y_true, y_pred)
    return {"Model": name, "R2": round(r2, 4), "RMSE ($)": round(rmse, 2), "MAE ($)": round(mae, 2)}

results = pd.DataFrame([
    evaluate("Linear Regression (Baseline)", y_test, lr_preds),
    evaluate("Random Forest Regressor", y_test, rf_preds),
])

print("\n=== Model Performance Comparison ===")
print(results.to_string(index=False))

importances = pd.Series(rf_model.feature_importances_, index=X.columns).sort_values()

plt.figure(figsize=(8, 5))
importances.plot(kind="barh", color="#2b5c8f")
plt.title("Random Forest Feature Importance for Predicted Annual Charges")
plt.xlabel("Relative Importance")
plt.tight_layout()
plt.savefig("feature_importance.png", dpi=300)
plt.close()

plt.figure(figsize=(7, 6))
plt.scatter(y_test, rf_preds, alpha=0.6, color="#2b5c8f", edgecolors="k", linewidth=0.4)
max_val = max(y_test.max(), rf_preds.max())
plt.plot([0, max_val], [0, max_val], color="red", linestyle="--", linewidth=1.5, label="Perfect Prediction")
plt.title("Actual vs. Predicted Annual Medical Charges (Random Forest)")
plt.xlabel("Actual Charges ($)")
plt.ylabel("Predicted Charges ($)")
plt.legend()
plt.tight_layout()
plt.savefig("actual_vs_predicted.png", dpi=300)
plt.close()

print("\nSaved 'feature_importance.png' and 'actual_vs_predicted.png'.")
