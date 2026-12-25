ERP Sales & Credit Note Reconciliation Pipeline

• Business Goal: Unified gross sales, invoice returns, and credit notes across two distribution hubs to calculate accurate Net Sales and return rates for November 2026.
• Schema Discovery: Reverse-engineered an undocumented 160-table MariaDB ERP reporting hierarchy (STReport, SVoucher, SVoucherDetail, VoucherType, Location).
• Data Quality Fixes: Resolved silent row drops caused by NULL reversal flags (COALESCE) and strict INNER JOINs on unassigned customers.
• Scale & Output: Extracted and reconciled 106,475 item-level rows across 5,842 posted vouchers (AR Invoice, AR Invoice Return, AR Credit Note, AR Credit Note Reversal).
• Tech Stack: MariaDB / MySQL, SQL (CASE, COALESCE, multi-table joins, schema profiling), Excel / Power BI / Python.

📌 Business Context & Problem

Standard built-in ERP reports lacked flexible multi-parameter filtering across accounting voucher types and regional distribution warehouses. Finance and operations teams needed a single, auditable dataset to reconcile Gross Sales against Invoice Returns and Credit Notes across two major hubs (Hub A and Hub B) for November 2026.

🗄️ ERP Architecture & Schema Discovery

Using INFORMATION_SCHEMA metadata profiling, I mapped two core layers of the ERP database:
1. Report Metadata Engine: STReport → STReportDiv → STReportTable → STReportDataset + STReportParameter
2. Transactional Sales & Master Tables:
	• SVoucher (Voucher headers: date, location, customer, voucher type, posting status)
	• SVoucherDetail (Line-item SKU quantities, unit sale prices, and net amounts)
	• VoucherType, Location, Customer, Item, ItemClass, BRAND, and Project

🛠️ Key Engineering Challenges Solved

• Preventing Silent NULL Filtering Drops: The legacy report query filtered with SVoucherIsReversed = 0, which silently excluded valid vouchers where the reversal column was NULL. Replaced with COALESCE(SVoucherIsReversed, 0) = 0 and scoped strictly to posted vouchers (SVoucherIsPost = 1).
• Preserving Unassigned / Walk-In Records: Converted INNER JOIN Customer to LEFT JOIN Customer so valid vouchers without a linked customer ID were retained instead of dropped.
• Capturing Full Return & Reversal Activity: Audited staging vs. production database snapshots and confirmed full coverage across all four accounting voucher types:

Voucher Type	Posted Vouchers	Item Line Rows	Share of Rows
AR Invoice
	5,158	99,715	93.65%
AR Credit Note
	661	6,026	5.66%
AR Invoice Return
	16	694	0.65%
AR Credit Note Reversal
	7	40	0.04%
Total
	5,842	106,475	100.00%

🛠️ Key Engineering Challenges SolvedExport to Sheets
• BI-Ready Output Formatting: Replaced print-style ROW_NUMBER() dash masking (-------) with explicit voucher numbers on every row so the dataset loads cleanly into Excel, Power BI, and Python without forward-filling.

📂 Repository Structure

Show Code
Download diagram SVG

🚀 How to Use

1. Open sql/02_net_sales_extract.sql in any MariaDB or MySQL client.
2. Update the date window (SVoucherDate) and hub IDs (SVoucherLocationId) to match your target reporting period.
3. Export the result set to CSV for downstream KPI modeling in Power BI, Excel, or Python (pandas).

🔒 Data Privacy Note

All proprietary company names, branch identifiers, customer records, and commercial pricing figures have been anonymized or omitted to maintain strict data confidentiality.
