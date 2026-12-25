import numpy as np
import pandas as pd

NUMERIC_FEATURES = ["PS", "PV", "RE", "SE", "RC", "eWOM", "PR", "PPR", "OA"]
CATEGORICAL_FEATURES = ["AS"]
FEATURE_COLUMNS = NUMERIC_FEATURES + CATEGORICAL_FEATURES
TARGET_COLUMN = "protective_behavior"

FEATURE_DISPLAY_NAMES = {
    "PS": "Perceived Severity (PS)",
    "PV": "Perceived Vulnerability (PV)",
    "RE": "Response Efficacy (RE)",
    "SE": "Self-Efficacy (SE)",
    "RC": "Response Cost (RC)",
    "eWOM": "Electronic Word-of-Mouth (eWOM)",
    "PR": "Permission Request Depth (PR)",
    "PPR": "Privacy Policy Readability (PPR)",
    "OA": "Other App Characteristics (OA)",
    "AS": "App Sensitivity / Data Type (AS)",
}

SENSITIVITY_MAP = {"low": 1.0, "medium": 2.0, "high": 3.0, "critical": 4.0}


def generate_demo_dataset(n_samples: int = 987, seed: int = 42) -> pd.DataFrame:
    """
    Generate a clearly labeled DEMONSTRATION synthetic dataset matching the
    Protection Motivation Theory (PMT) and App-Context feature schema.

    NOTE: This is synthetic demonstration data used only when the original
    anonymized survey dataset is unavailable. It must never be presented as
    reproduced empirical results from the research paper.
    """
    rng = np.random.default_rng(seed)

    ps = rng.integers(1, 8, size=n_samples).astype(float)
    pv = rng.integers(1, 8, size=n_samples).astype(float)
    re_ = rng.integers(1, 8, size=n_samples).astype(float)
    se = rng.integers(1, 8, size=n_samples).astype(float)
    rc = rng.integers(1, 8, size=n_samples).astype(float)
    ewom = rng.integers(1, 8, size=n_samples).astype(float)
    pr = rng.integers(0, 13, size=n_samples).astype(float)
    ppr = rng.integers(1, 8, size=n_samples).astype(float)
    oa = rng.integers(1, 8, size=n_samples).astype(float)
    as_cat = rng.choice(["low", "medium", "high", "critical"], size=n_samples, p=[0.2, 0.35, 0.3, 0.15])
    as_num = np.array([SENSITIVITY_MAP[c] for c in as_cat])

    # Latent Protection Motivation logit with realistic non-linear & interaction terms
    logit = (
        0.55 * (ps - 4.0)
        + 0.48 * (pv - 4.0)
        + 0.42 * (re_ - 4.0)
        + 0.38 * (se - 4.0)
        - 0.45 * (rc - 4.0)
        + 0.22 * (ewom - 4.0)
        + 0.18 * (pr - 5.0)
        + 0.20 * (ppr - 4.0)
        + 0.16 * (oa - 4.0)
        + 0.35 * (as_num - 2.0)
        + 0.12 * ((ps - 4.0) * (pv - 4.0))
        + rng.normal(0.0, 0.85, size=n_samples)
    )
    prob = 1.0 / (1.0 + np.exp(-logit))
    target = (prob >= 0.5).astype(int)

    return pd.DataFrame(
        {
            "PS": ps,
            "PV": pv,
            "RE": re_,
            "SE": se,
            "RC": rc,
            "eWOM": ewom,
            "PR": pr,
            "PPR": ppr,
            "OA": oa,
            "AS": as_cat,
            TARGET_COLUMN: target,
        }
    )


def validate_dataset_df(df: pd.DataFrame) -> dict:
    """Validate an uploaded survey CSV against the required PMT + App-Context schema."""
    missing_cols = [c for c in FEATURE_COLUMNS + [TARGET_COLUMN] if c not in df.columns]
    if missing_cols:
        return {
            "valid": False,
            "errors": [f"Missing required columns: {', '.join(missing_cols)}"],
            "rows": len(df),
        }

    errors = []
    if len(df) < 50:
        errors.append("Dataset must contain at least 50 rows for stratified training.")

    unique_targets = set(df[TARGET_COLUMN].dropna().unique().tolist())
    if not unique_targets.issubset({0, 1}):
        errors.append(f"Target column '{TARGET_COLUMN}' must be binary (0 and 1). Found: {sorted(unique_targets)}")

    missing_rates = df[FEATURE_COLUMNS + [TARGET_COLUMN]].isna().mean().to_dict()
    class_counts = df[TARGET_COLUMN].value_counts().to_dict()

    return {
        "valid": len(errors) == 0,
        "errors": errors,
        "rows": int(len(df)),
        "missing_rates": {k: round(float(v), 4) for k, v in missing_rates.items()},
        "class_distribution": {str(k): int(v) for k, v in class_counts.items()},
    }
