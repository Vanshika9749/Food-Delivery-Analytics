# Food Delivery Analytics — Data Cleaning Report

/* ## 1. Project Overview

This document describes the data cleaning, transformation, and validation process performed on the 
Food Delivery Analytics dataset using MySQL.

 The dataset consists of seven relational tables:
	1. `customers`
	2. `restaurants`
	3. `riders`
	4. `orders`
	5. `order_items`
	6. `deliveries`
	7. `payments`

-- The objective of this phase was to assess data quality, investigate inconsistencies, standardise 
data types where required, preserve valid business information, and verify the reliability of the 
dataset before proceeding to Exploratory Data Analysis (EDA).

## 2. Initial Data Assessment
The dataset was inspected to understand its structure, record counts, column names, data types, missing values, and relationships between tables.
The initial assessment covered:
- Verification of table structures and column data types.
- Inspection of row counts across all seven tables.
- Identification of date and timestamp columns imported as text.
- Investigation of missing values, duplicate records, and invalid references.
- Assessment of numerical ranges and categorical consistency.
- Investigation of cross-table business-rule consistency.
The initial assessment identified date and timestamp columns stored as `TEXT`, along with certain delivery timestamp and duration inconsistencies that required further investigation.

## 3. Data Cleaning and Transformations
### 3.1 Date and Timestamp Data Type Conversion
Several date and timestamp columns were originally imported as `TEXT`, which could limit date-based analysis and chronological operations.
After validating the source formats and confirming that all values could be converted successfully, the following data type changes were applied:
| Table     | Column             | Original Data Type | Final Data Type |
|-----------|--------------------|--------------------|-----------------|
| customers | signup_date        | TEXT               | DATE.           |
| riders.   | joining_date       | TEXT               | DATE.           |
| orders.   | order_date         | TEXT               | DATE            |
| orders    | order_time         | TEXT               | TIME            |
| orders    | order_timestamp    | TEXT               | DATETIME        |
| deliveries| pickup_timestamp.  | TEXT               | DATETIME        |
| deliveries| delivery_timestamp | TEXT               | DATETIME        |
| payments  | payment_timestamp. | TEXT               | DATETIME        |
All eight conversions were successful. Post-conversion checks confirmed that the original date ranges were preserved.

### 3.2 Other Cleaning Operations
- No numerical values required correction or replacement.
- No categorical standardisation was necessary.
- No missing values required imputation.
- No duplicate records were deleted.
- No invalid foreign key references were found.
- No source values were modified merely to eliminate unexplained inconsistencies.
The original data was preserved wherever there was insufficient evidence to justify a change.

## 4. Data Quality Findings and Analytical Decisions
### 4.1 Delivery Timestamp Inconsistencies
During the investigation of delivery timestamps, 21 records were identified where `delivery_timestamp` 
occurred before `pickup_timestamp`, with differences ranging from 1 to 4 minutes.
These records were retained without modification because the correct timestamps could not be established from the available data.
### 4.2 Delivery Duration Mismatch
The duration calculated using `pickup_timestamp` and `delivery_timestamp` did not match the recorded `actual_delivery_mins`.
For the 3,857 records with valid timestamp sequences:
- Average timestamp-derived duration: approximately 29.33 minutes.
- Average recorded actual delivery duration across all 3,878 records: approximately 46.24 minutes.
- Average difference between recorded and timestamp-derived duration for valid sequences: approximately 17.06 minutes.
No values were overwritten because the source of this discrepancy could not be established.
### 4.3 SLA Classification Investigation
An initial comparison of actual delivery duration against estimated delivery duration identified 690 mismatches with the existing 
`sla_status` labels.
Further investigation found that the classifications matched when a 3-minute grace period was considered:
- On-Time: actual duration ≤ estimated duration + 3 minutes.
- Minor Delay: delay greater than 3 minutes and up to 15 minutes.
- Severe Breach: delay greater than 15 minutes.
This is an inferred rule based on the dataset, not a confirmed official business policy. The original SLA labels were retained.
### 4.4 Order Status and Delivery Records
The relationship between order status and delivery records was investigated:
- 3,750 Delivered orders had delivery records.
- 128 Refunded orders had delivery records.
- 322 Cancelled orders had no delivery records.
- Among the cancelled orders, 122 had `rider_id = 'UNASSIGNED'`, while 200 had an assigned rider ID.
These records were retained because their existence alone does not establish a data error.
### 4.5 Restaurant Commission Scenario
A hypothetical commission calculation was performed using the restaurant commission rate.
The analysis showed that calculating commission after discounts rather than before discounts would reduce hypothetical total commission by approximately ₹45,612.21.
However, the actual commission policy was not available. Therefore, no changes were made to the source data or commission calculations.
### 4.6 Other Findings
- `cancellation_reason` contained `N/A` for 3,750 delivered orders. These values were retained rather than converted to NULL.
- `delivery

## 5. Cross-Table and Business Rule Validation
The following validations were performed to assess the consistency of records across related tables and verify important business calculations.
| Validation                                | Records Checked        | Mismatches |
|-------------------------------------------|------------------------|------------|
| Order total reconciliation                | 4,200                  | 0          |
| Order item total reconciliation           | 9,491                  | 0          |
| Payment amount vs order total             | 4,200                  | 0          |
| Order customer references                 | 4,200                  | 0          |
| Order restaurant references               | 4,200                  | 0          |
| Assigned order rider references           | Assigned rider records | 0          |
| Order item references                     | 9,491                  | 0          |
| Delivery order references.                | 3,878                  | 0          |
| Delivery rider references                 | 3,878                  | 0          |
| Payment order references.                 | 4,200                  | 0          |
| Order rider vs delivery rider consistency | 3,878                  | 0          |
All tested relationships and calculations were consistent.
The 122 `UNASSIGNED` rider values in cancelled orders were excluded from the invalid assigned-rider reference check.
### 5.1 Business Calculation Formulas
The following calculations were validated:
**Order Total**
`subtotal_amount - discount_amount + delivery_fee + platform_fee + tax_amount`
**Order Item Total**
`quantity × unit_price`
**Payment Amount**
`payments.amount_paid = orders.total_amount`

## 6. Final Post-Cleaning Verification
After completing the cleaning and transformation process, a final verification was performed to ensure 
that the dataset remained consistent and suitable for analysis.
### 6.1 Row Count Verification
All seven tables retained their original record counts.
| Table       | Final Records |
|-------------|---------------|
| customers   | 500           |
| restaurants | 60            |
| riders      | 120           |
| orders      | 4,200         |
| order_items | 9,491         |
| deliveries  | 3,878         |
| payments    | 4,200         |
### 6.2 Primary Key Verification
All seven primary key columns were verified for uniqueness and NULL values.
- Duplicate primary key values: 0
- NULL primary key values: 0
### 6.3 Foreign Key Verification
All tested foreign key relationships were verified.
- Invalid customer references: 0
- Invalid restaurant references: 0
- Invalid assigned rider references: 0
- Invalid order item references: 0
- Invalid delivery order references: 0
- Invalid delivery rider references: 0
- Invalid payment order references: 0
### 6.4 NULL Value Verification
All columns across the seven tables were checked for NULL values.
**Total NULL values detected: 0**
### 6.5 Business Calculation Reverification
All three critical business calculations were rechecked after the transformations.
- Order total mismatches: 0
- Order item total mismatches: 0
- Payment-to-order amount mismatches: 0
### 6.6 Final Outcome
The final verification confirmed that all seven tables retained their original row counts, primary keys 
remained unique and non-NULL, tested foreign key relationships remained valid, and critical business calculations 
reconciled successfully.
The eight date/time data type conversions were completed successfully, with original date ranges preserved.
The dataset is ready to proceed to Exploratory Data Analysis (EDA).
*/