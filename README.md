# Food Delivery Order Analysis with SQL

## Objective
To find out where and when orders are cancelled, and how monthly revenue changes.

## Data and Tools
- Database: Oracle SQL
- Tables: `raw_orders`, `raw_restaurants`, `raw_couriers`, `raw_customers`
- Period: January – 26 November 2026
- 1,000 orders: 921 delivered, 79 cancelled (7.9%)

## Data Cleaning
- Dates were converted to a single format.
- 10 orders had unusually large amounts (1,132 – 5,172). They were divided by 100.
  **Assumption:** the decimal point was lost. This should be confirmed with the original source.

## Key Findings

### Revenue
- Revenue from delivered orders: **29,331.61**
- Value of cancelled orders: **2,333.97**
- March was the highest month (3,261.29) and April the lowest (2,038.33). April also had the highest cancellation rate (13.33%).
- November is incomplete. Based on daily revenue, it is about 18% lower than October.

### Cancellations by Time of Day
| Time | Orders | Cancellation rate |
|---|---|---|
| 11:00–14:00 | 374 | 10.16% |
| 17:00–22:00 | 626 | 6.55% |

### Cancellations by Restaurant
- Restaurant 32: 6 of 38 orders were cancelled, with 246.04 in lost value.
- Between 11:00 and 14:00, 5 of its 14 orders were cancelled. This needs a closer look.

### Vehicle Type and Delivery Time
- The highest cancellation rate was for Bike during the day (12.07%) and Motorcycle in the evening (9.33%). No clear relationship was found.
- Average delivery time was 38.0 minutes during the day and 39.4 in the evening. It does not explain the higher daytime cancellation rate.

## Limitations
- Cancellation reasons were not used, so the cause could not be identified.
- Some restaurant and vehicle groups have few orders.

## Recommendations
1. Record the reason and time of each cancellation.
2. Review Restaurant 32's daytime orders.
3. Add a check for unusually large values when amounts are entered.
