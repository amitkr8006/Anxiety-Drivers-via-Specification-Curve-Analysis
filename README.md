# Anxiety Drivers via Specification Curve Analysis

## Overview
This project investigates how lifestyle and social factors relate to anxiety levels using a robust modeling approach called **Specification Curve Analysis (SCA)**. Instead of trusting one regression model, SCA runs many reasonable model specifications and compares the stability of results across them. The goal is to understand whether **sleep duration**, **physical activity**, and **social support** consistently predict **anxiety**—and how conclusions change under different modeling choices.

## Research Question
**To what extent do sleep duration, physical activity, and social support influence anxiety levels in adults?**

## Dataset
The analysis uses the public **“Anxiety and Depression Data”** dataset (1,200 observations, 21 variables) covering:
- Demographics (e.g., age, gender, education, employment)
- Health & habits (e.g., sleep, meditation, therapy, medication use)
- Mental metrics (e.g., anxiety score, depression score, stress level)
- Lifestyle/social indicators (e.g., physical activity hours, social support)
- Subjective wellbeing scores (e.g., life satisfaction, loneliness, self-esteem)

## Variables Used
### Outcome (Dependent Variable)
- **Anxiety_Score** (numeric measure of anxiety)

### Main Predictors
- **Sleep_Hours** (average sleep per day)
- **Physical_Activity_Hrs** (daily physical activity hours)
- **Social_Support_Score** (perceived support level)

### Controls
- **Age**
- **Gender**
- **Financial_Stress**

### Subgroup Variable
- **Meditation** (Yes/No) — used to compare results for meditators vs non-meditators.

## Methods
### 1) Specification Curve Analysis (SCA)
- Implemented in **R** using the **specr** package.
- Runs multiple model specifications to test how coefficient estimates behave across different reasonable modeling choices.
- Visualized through a specification curve, where each point represents a coefficient from one specification.

### 2) Subgroup Robustness Check
- The SCA is also examined by splitting the sample based on **Meditation** practice to see whether relationships differ across subgroups.

### 3) Decision Tree Interpretation
- A decision tree is used as a simple, interpretable model to explain how key predictors split the population into groups with different average anxiety levels.

## Key Findings
### Robust patterns across specifications
- **Social support** shows the **most consistent negative relationship** with anxiety (higher support → lower anxiety).
- **Sleep** generally shows a **small negative effect** (more sleep → slightly lower anxiety), but the effect is weaker/less consistent than social support.
- **Physical activity** shows a **positive relationship** with anxiety in this dataset across many specifications (median coefficient ≈ 0.258; mean ≈ 0.379; max ≈ 1.44). A reasonable interpretation is that anxious individuals may exercise more as a coping mechanism rather than exercise causing anxiety.

### Decision tree insights
- **Sleep** is the most important splitter in the tree.
- Low standardized sleep (< 0.62) corresponds to the highest average anxiety (~10).
- Among higher-sleep individuals, **financial stress** becomes a major driver of higher anxiety.
- With sufficient sleep and lower financial stress, activity and gender further separate outcomes, with some groups reaching lower predicted anxiety (down to ~5.6).

## Practical Takeaways
- The most reliable levers associated with lower anxiety in this dataset are **stronger social support** and **healthier sleep**.
- Physical activity appears context-dependent in this dataset and should be interpreted carefully (possible reverse causality / coping behavior).

## Notes on GenAI Use
This work also documents a GenAI-assisted workflow used to:
- confirm dataset suitability for SCA,
- generate and refine R code for specr-based analysis,
- troubleshoot package installation issues on Mac (e.g., igraph dependency),
- improve visual interpretation and decision-tree explanation.

## Limitations
- Results are observational and do not prove causality.
- Some effects (especially activity) may reflect reverse causality or unmeasured confounding.
- Coefficients may shift across specifications, reinforcing the value of the specification-curve approach.
