# Food-Delivery-Analytics
End-to-end Food Delivery Analytics Project using SQL and Power BI

## Project Overview
This project focuses on analyzing food delivery operations using SQL and Power BI to uncover actionable business insights across customers, restaurants, orders, payments, and delivery operations.
The analysis covers the complete data analytics workflow, including database exploration, data validation, data cleaning, SQL-based business analysis, and interactive dashboard development.
The objective is to understand business performance, identify operational inefficiencies, evaluate customer and restaurant trends, and derive data-driven insights to support better business decisions.

## Dataset Overview
The project uses a relational food delivery dataset consisting of seven interconnected tables containing information about customers, restaurants, riders, orders, order items, deliveries, and payments.
| Table       | Records  | Description                                 |
|-------------|----------|---------------------------------------------|
| Customers   | 500      | Customer demographics and segments          |
| Restaurants | 60       | Restaurant details, cuisines, and ratings   |
| Riders      | 120      | Rider profiles and operational details      |
| Orders      | 4,200    | Order transactions and order status         |
| Order Items | 9,491    | Individual items purchased in each order    |
| Deliveries  | 3,878    | Delivery timings and operational conditions |
| Payments    | 4,200    | Payment methods and transaction status      |

**Total tables:** 7

## SQL Analysis
SQL was used to explore, validate, clean, and analyze the food delivery dataset using MySQL.
The SQL workflow was organized into five scripts:
1. **Database Setup & Exploration** – Database creation, table exploration, schema inspection, and initial data profiling.
2. **Data Validation** – Primary key, foreign key, NULL, duplicate, and data consistency checks.
3. **Data Cleaning** – Identification and correction of data quality issues, including standardization of inconsistent values.
4. **Data Cleaning Report** – Documentation of data quality findings and cleaning activities.
5. **Business Analysis** – Business-focused queries to evaluate customer behavior, restaurant performance, revenue trends, and delivery operations.

### Key SQL Concepts Used
- Aggregate Functions
- GROUP BY and ORDER BY
- Filtering and Conditional Logic
- Joins and Subqueries
- Date and Time Functions
- Data Validation and Cleaning

## Power BI Dashboard
An interactive Power BI report was developed to analyze business performance across three key areas.
### 1. Executive Overview
- Total Orders, Delivered Orders, Total Customers, Average Order Value, and Delivered Revenue.
- Monthly order volume and revenue trends.
- Order status distribution.
- Revenue performance across customer cities.

### 2. Restaurant & Customer Analysis
- Top 10 restaurants by revenue.
- Revenue contribution by cuisine.
- Customer segment distribution.
- Customer distribution across cities.
- Customer spending and ordering performance.

### 3. Delivery & Operations
- Average delivery time and estimated delivery time.
- Delivery performance across traffic and weather conditions.
- Actual vs. estimated delivery time comparison.
- SLA status distribution.
- Top 10 riders by delivery count.

### Dashboard Features
- Interactive slicers and filters.
- Cross-visual interactions.
- KPI cards for key performance indicators.
- Comparative and trend-based visualizations.

## Key Business Insights
- **Order Performance:** Out of 4,200 total orders, 3,750 were delivered, while 322 were cancelled and 128 were refunded.
- **Revenue Performance:** Delivered orders generated approximately $2.29 million in revenue, with an Average Order Value of $610.18.
- **Customer Analysis:** The Regular customer segment represents the largest customer group, followed by Occasional and Gold Member segments.
- **Restaurant Analysis:** North Indian cuisine has the highest number of restaurants in the dataset.
- **Delivery Performance:** Average actual delivery time was 46.24 minutes, compared with an estimated delivery time of 38.60 minutes.
- **Delivery Operations:** Traffic conditions and weather were analyzed to understand their relationship with delivery performance.
- **SLA Performance:** Delivery records were analyzed across On-Time, Minor Delay, and Severe Breach categories.


### Download Power BI Report
The complete interactive Power BI report is available below:
[Download Food Delivery Analytics Dashboard (.pbix)](PowerBI/Food_Delivery_Analytics.pbix)

## Dashboard Screenshots
### 1. Executive Overview

![Executive Overview](Dashboard_Screenshots/01_Exceutive_Overview.png)

### 2. Restaurant & Customer Analysis

![Restaurant & Customer Analysis](Dashboard_Screenshots/02_Restaurants_and_customer_visuals.png)

## 3.Delivery and Operations
![Delivery & Operations](Dashboard_Screenshots/03_Delivery%20and%20Operations.png)

## Tools & Technologies
- **MySQL:** Database creation, data exploration, validation, cleaning, and business analysis.
- **Power BI:** Data modeling, DAX measures, interactive dashboards, and data visualization.
- **Power Query:** Data transformation and preparation.
- **Git & GitHub:** Version control and project documentation.

## Project Structure
```text
Food-Delivery-Analytics/
│
├── SQL_Analysis/
│   ├── 01_Database_Setup_and_Exploration.sql
│   ├── 02_Data_Validation.sql
│   ├── 03_Data_Cleaning.sql
│   ├── 04_Data_Cleaning_Report.sql
│   └── 05_Business_Analysis.sql
│
├── Dashboard_Screenshots/
│   ├── 01_Exceutive_Overview.png
│   ├── 02_Restaurants_and_customer_visuals.png
│   └── 03_Delivery and Operations.png
│
├── PowerBI/
│   └── Food_Delivery_Analytics.pbix
│
└── README.md
```


## Conclusion
This project provided an end-to-end practical application of SQL and Power BI for analyzing food delivery business operations.
By combining data exploration, validation, cleaning, business analysis, and interactive visualization, the project demonstrates how raw transactional data can be transformed into meaningful business insights.
The analysis highlights key performance indicators and operational trends that can help businesses make informed, data-driven decisions.

