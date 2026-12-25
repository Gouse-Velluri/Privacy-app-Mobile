def generate_recommendations(
    construct_scores: dict,
    predicted_label: int,
    shap_contributions: list[dict],
) -> list[dict]:
    """
    Personalized Privacy Assistant combining user assessment answers,
    predicted behavior, actual SHAP contributions, and a curated privacy
    guidance knowledge base.

    Note: Recommendations are educational guidance and are never presented as
    guaranteed to change a model prediction.
    """
    recs = []
    shap_map = {c["feature"]: c for c in shap_contributions}

    pr_val = float(construct_scores.get("PR", 0))
    ppr_val = float(construct_scores.get("PPR", 4))
    se_val = float(construct_scores.get("SE", 4))
    rc_val = float(construct_scores.get("RC", 4))
    ps_val = float(construct_scores.get("PS", 4))
    pv_val = float(construct_scores.get("PV", 4))
    as_val = str(construct_scores.get("AS", "medium")).lower()

    # 1. Permission Request Depth
    if pr_val >= 5 or shap_map.get("PR", {}).get("shap_value", 0) < 0:
        recs.append(
            {
                "title": "Review unnecessary app permissions",
                "reason": (
                    f"You reported {int(pr_val)} sensitive permissions requested "
                    f"(SHAP contribution: {shap_map.get('PR', {}).get('shap_value', 0):+.3f})."
                ),
                "suggested_action": (
                    "Open your device Settings → Apps → Permissions and revoke Location, Contacts, "
                    "Camera, or Microphone access that is not strictly required for core features."
                ),
                "priority": "high" if pr_val >= 7 or predicted_label == 0 else "medium",
                "category": "permissions",
            }
        )

    # 2. Privacy Policy Readability
    if ppr_val <= 4 or shap_map.get("PPR", {}).get("shap_value", 0) < 0:
        recs.append(
            {
                "title": "Improve understanding of privacy policies",
                "reason": (
                    f"Privacy Policy Readability was rated {ppr_val:.1f}/7, making data-sharing terms harder to evaluate."
                ),
                "suggested_action": (
                    "Check the app store's Data Safety / Privacy Nutrition Label before granting data access, "
                    "focusing on third-party sharing and retention sections."
                ),
                "priority": "medium",
                "category": "policy",
            }
        )

    # 3. Self-Efficacy / Authentication
    if se_val <= 4 or predicted_label == 0:
        recs.append(
            {
                "title": "Use available authentication protection",
                "reason": (
                    f"Self-Efficacy score ({se_val:.1f}/7) suggests strengthening step-by-step account security habits."
                ),
                "suggested_action": (
                    "Enable Two-Factor Authentication (2FA) or biometric app lock and review connected third-party logins."
                ),
                "priority": "high" if predicted_label == 0 else "medium",
                "category": "authentication",
            }
        )

    # 4. App Sensitivity / Data Handling
    if as_val in ("high", "critical"):
        recs.append(
            {
                "title": "Understand how sensitive personal data is handled",
                "reason": f"This application handles '{as_val}' sensitivity personal data.",
                "suggested_action": (
                    "Limit background data collection, disable personalized ad tracking, and verify whether "
                    "the developer offers in-app data export or deletion."
                ),
                "priority": "high",
                "category": "settings",
            }
        )

    # 5. Response Cost / Perceived Threat balance
    if rc_val >= 4.5 or ps_val <= 4 or pv_val <= 4:
        recs.append(
            {
                "title": "Schedule a 5-minute weekly privacy settings review",
                "reason": (
                    f"Response Cost ({rc_val:.1f}/7) or threat appraisal (PS={ps_val:.1f}, PV={pv_val:.1f}) "
                    "indicates friction in maintaining ongoing privacy checks."
                ),
                "suggested_action": (
                    "Use a lightweight weekly checklist to audit one app at a time rather than all apps at once."
                ),
                "priority": "low" if predicted_label == 1 else "medium",
                "category": "awareness",
            }
        )

    # Always ensure at least 3 actionable recommendations
    if len(recs) < 3:
        recs.append(
            {
                "title": "Review app data-sharing choices",
                "reason": "Ongoing periodic checks help maintain protective mobile privacy habits.",
                "suggested_action": (
                    "Inspect in-app analytics, telemetry, and marketing opt-out toggles in the app's privacy menu."
                ),
                "priority": "low",
                "category": "settings",
            }
        )

    return recs
