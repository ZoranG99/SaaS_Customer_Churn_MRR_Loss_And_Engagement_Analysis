# 📊 SaaS Customer Churn, MRR Loss & Engagement Analysis: SQL & Power BI Project

![Project Showcase](Assets/showcase.gif)

## Table of Contents
1. [Project Overview & Business Case](#-1-project-overview--business-case)
2. [Tools & Technologies](#-2-tools--technologies)
3. [Analytics Pipeline](#-3-analytics-pipeline)
4. [Business Questions, Findings & Insights](#-4-business-questions-findings--insights)
5. [Key Takeaways](#-5-key-takeaways)
6. [Repository Structure & How to Use](#-6-repository-structure--how-to-use)

## 1. Project Overview & Business Case

**Business Case**

RavenStack is a fictional AI-powered collaboration platform operating on a subscription (SaaS) model. In subscription businesses, retaining existing customers matters as much as acquiring new ones — even small increases in churn compound into significant lost recurring revenue. RavenStack's leadership lacks a clear, data-backed view of why customers churn, how much revenue is at risk, and whether product engagement predicts it. This project analyzes account, subscription, and usage data to uncover churn patterns and quantify their business impact.

**Business Problem**

RavenStack does not have a consolidated view connecting customer churn to its underlying drivers — plan tier, revenue impact, and product engagement. Without this, the company cannot prioritize retention efforts effectively or estimate the revenue at stake. The core problem: *Where and why is RavenStack losing customers, and how much revenue is at risk because of it?*

**Audience**

- **Customer Success / Retention team** — needs to know which segments to prioritize for intervention.
- **Product team** — needs to know whether low engagement/usage predicts churn.
- **Finance / Revenue leadership** — needs to quantify MRR/ARR at risk from churn.

## 2. Tools & Technologies

- **Python (pandas)** — initial data inspection (structure, nulls, duplicates, data types) via Jupyter Notebook
- **PostgreSQL** — relational database design, data loading, and all analytical queries
- **pgAdmin 4 / DBeaver** — SQL clients used to build and run the database and query scripts
- **Power BI** — data visualization of SQL query outputs

## 3. Analytics Pipeline

<details>
<summary>👉 Click here to see the Data Model</summary>

<br>

![Data Model](Assets/data_model.png)

*Note: `feature_usage.usage_id` contains 21 duplicate values in the raw data; a surrogate key (`usage_pk`) was added as the actual primary key.*

</details>

<br>

The project follows a four-stage pipeline, repeated for each business question:

1. **Inspect (Python)** — Loaded all 5 raw CSVs with pandas and checked shape, data types, null counts, duplicates, and value distributions to understand the dataset before modeling it.
2. **Model & Load (PostgreSQL)** — Designed the relational schema (5 tables, primary/foreign keys), created the empty database, and loaded the CSVs using `COPY`. Resolved a primary key conflict in `feature_usage` (21 duplicate `usage_id` values) by adding a surrogate key, then validated the load with row counts, column counts, and foreign key orphan checks.
3. **Explore & Answer (SQL)** — For each business question, ran a short exploratory SQL pass to understand the relevant columns and validate assumptions, then wrote a final query to answer the question and exported the result as a CSV.
4. **Visualize (Power BI)** — Imported each query's CSV output into Power BI and built a single, purpose-built visual per question, styled with a custom theme.

Each question's SQL scripts, EDA, and exported CSV live in the [repository structure](#-6-repository-structure--how-to-use) below.

## 4. Business Questions, Findings & Insights

### 1. What is the churn rate by plan tier, and how has it trended over time?

![Monthly Churn Rate by Plan Tier](Assets/q1_churn_by_plan_tier.jpg)

<details>
<summary>👉 Click here to see the Findings and Insights</summary>

<br>

**Findings:**
- Churn rate trends upward across all three plan tiers from mid-2023 through the end of 2024.
- Early 2023 shows volatile spikes (e.g. Pro at ~7% in April) due to very small subscriber counts in those months — not a reliable signal.
- Enterprise and Pro both spike sharply in December 2024 (~6%), which coincides with the last month of data and likely reflects a dataset boundary effect (right-censoring) rather than a genuine seasonal churn event.

**Insight:** Overall churn is trending upward as the business scales, with no single plan tier standing out as consistently worse than the others. This suggests churn drivers may be behavioral or support-related rather than tied to plan tier alone — worth investigating in the following questions.

</details>

### 2. How much MRR/ARR has been lost to churn, and what are the leading churn reasons?

![MRR Lost to Churn by Plan Tier and Leading Churn Reasons](Assets/q2_mrr_arr_lost_by_reason.jpg)

<details>
<summary>👉 Click here to see the Findings and Insights</summary>

<br>

**Findings:**
- Enterprise accounts for the vast majority of MRR lost to churn (~$926K), far exceeding Pro (~$180K) and Basic (~$73K) , even though all three tiers have a similar count of churned subscriptions (172 Enterprise, 162 Pro, and 152 Basic in EDA). Higher contract value on Enterprise means each churned subscription carries a much larger revenue impact.
- No single churn reason dominates — Features (19.0%), Budget and Support (17.3% each), Unknown (15.8%), Competitor (15.3%), and Pricing (15.2%) are all fairly close, suggesting churn is driven by a mix of factors rather than one clear root cause.

**Insight:** While churn rate is similar across plan tiers, the revenue impact is heavily concentrated in Enterprise, making it the highest-priority segment for retention efforts. Since no single churn reason stands out, addressing churn likely requires a multi-pronged approach (product, pricing, and support) rather than a single fix.

</details>

### 3. Is there a relationship between product usage/engagement and the likelihood of churn?

![Usage Engagement vs. Churn per Subscription](Assets/q3_usage_vs_churn.jpg)

<details>
<summary>👉 Click here to see the Findings and Insights</summary>

<br>

**Findings:**
- Average usage count per session is nearly identical for churned and active subscriptions (10.06 vs. 10.02).
- Average error count per session is identical for both groups (0.56 vs. 0.56).
- Usage frequency (total events and distinct active days) is also nearly the same (~4.9 vs. ~5.0).
- The scatter plot shows heavy overlap between churned and active subscriptions, with no visible clustering or separation.

**Insight:** In this dataset, product usage and engagement — whether measured by volume, error rate, or frequency — shows no meaningful relationship with churn. This suggests churn is likely driven by factors outside product usage, such as pricing, budget, or competitive pressure (consistent with the churn reasons found in Q2), rather than by low engagement or a poor in-product experience.

</details>

## 5. Key Takeaways

- **Churn is rising, not tied to a single plan tier.** Churn rate trended upward across Basic, Pro, and Enterprise throughout 2023–2024, with no tier standing out as consistently worse — suggesting churn drivers are behavioral or external rather than plan-specific.
- **Revenue risk is concentrated in Enterprise.** Despite similar churn *counts* across tiers, Enterprise accounted for ~$926K in lost MRR — far more than Pro (~$180K) and Basic (~$73K) — making it the highest-priority segment for retention efforts.
- **Churn reasons are spread across multiple causes.** Features, Budget, Support, Competitor, and Pricing were all cited in a similar range (15–19%), pointing to a multi-pronged retention strategy rather than a single fix.
- **Product engagement does not predict churn.** Usage volume, error rates, and frequency were nearly identical between churned and active subscriptions — ruling out low engagement as a churn driver in this dataset, and reinforcing that pricing, budget, and competitive pressure are more likely culprits.

**Recommendation:** Retention efforts should prioritize Enterprise accounts given their outsized revenue impact, and should focus on pricing/value communication and support quality rather than in-product engagement nudges, since usage data shows no link to churn risk.

## 6. Repository Structure & How to Use

<details>
<summary>👉 Click here to see Repository Structure</summary>

<br>

```text
SaaS_Customer_Churn_MRR_Loss_And_Engagement_Analysis/
│
├── Assets/                                    # Chart exports, Data model, showcase GIF
│   ├── data_model.png
│   ├── q1_churn_by_plan_tier.jpg
│   ├── q2_mrr_arr_lost_by_reason.jpg
│   ├── q3_usage_vs_churn.jpg
│   └── showcase.gif
│
├── Dataset/
│   ├── Raw/                                   # Original Kaggle CSVs (gitignored)
│   │   ├── accounts.csv
│   │   ├── churn_events.csv
│   │   ├── feature_usage.csv
│   │   ├── subscriptions.csv
│   │   └── support_tickets.csv
│   │
│   └── Findings/                              # Query outputs used in Power BI
│       ├── q1_churn_by_plan_tier.csv
│       ├── q2a_mrr_arr_lost_by_reason.csv
│       ├── q2b_mrr_arr_lost_by_reason.csv
│       └── q3_usage_vs_churn.csv
│
├── Python/
│   └── 01_inspection.ipynb                    # Initial data inspection (pandas)
│
├── SQL/
│   ├── 01_database.sql                        # Schema & table creation
│   ├── 02_load_data.sql                       # COPY commands + PK fix + validation
│   ├── 03_eda.sql                             # EDA for each business question
│   ├── 04_q1_churn_by_plan_tier.sql           # Q1 answer query
│   ├── 05_q2_mrr_arr_lost_by_reason.sql       # Q2 answer query
│   └── 06_q3_usage_vs_churn.sql               # Q3 answer query
│
├── PowerBI/
│   ├── ravenstack_churn_analysis.pbix         # Power BI report file
│   └── ravenstack_dark_theme.json             # Custom report theme
│
├── .gitignore
│
└── README.md
```

</details>

<details>
<summary>👉 Click here to see How to Use</summary>

<br>

1. **Get the data**
   - Raw CSVs are not included in this repository. Download them from [Kaggle: SaaS Subscription & Churn Analytics Dataset](https://www.kaggle.com/datasets/rivalytics/saas-subscription-and-churn-analytics-dataset) and place them in `Dataset/Raw/`.

2. **Set up the database**
   - Create a PostgreSQL database and run `SQL/01_database.sql` to create the schema.
   - Update the file paths in `SQL/02_load_data.sql` to point to your local `Dataset/Raw/` folder, then run it to load and validate the data.

3. **Explore the analysis**
   - `SQL/03_eda.sql` contains the exploratory checks run before answering each business question.
   - `SQL/04–06_*.sql` contain the final queries that answer each business question. Run these and export the results as CSV into `Dataset/Findings/`.

4. **View the visuals**
   - Open `PowerBI/ravenstack_churn_analysis.pbix` in Power BI Desktop to explore the visuals interactively, or view the exported chart images in `Assets/`.
   - The custom report theme (`ravenstack_dark_theme.json`) can be reapplied via **View → Themes → Browse for themes**.

5. **Read the findings**
   - See [Section 4](#-4-business-questions-findings--insights) for the full write-up of each business question, its finding, and its business insight.

</details>