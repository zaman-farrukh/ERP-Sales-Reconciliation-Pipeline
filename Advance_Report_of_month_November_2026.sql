-- ============================================================================
-- ERP Item-Level Sales & Credit Note Reconciliation Extract
-- Engine: MariaDB / MySQL
-- Description: Extracts posted AR Invoices, Returns, and Credit Notes across
--              primary distribution hubs while preventing NULL reversal drops.
-- ============================================================================

SELECT 
    STReportId, 
    STReportName, 
    STReportQueryText, 
    STReportJS
FROM STReport 
WHERE STReportId = 13;

-- Checking for reportParameter Table Name 
SELECT TABLE_NAME, COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = DATABASE()
  AND (TABLE_NAME LIKE 'STReport%' OR COLUMN_NAME LIKE '%STReportId%');


-- *********************************************************************************
SELECT
    COALESCE(C.CustomerName, 'Walk-in / Unassigned') AS CustomerName,
    S.SVoucherDate,
    CASE 
        WHEN VT.VoucherTypeId = 211 THEN 'AR Invoice'
        WHEN VT.VoucherTypeId = 221 THEN 'AR Invoice Return'
        WHEN VT.VoucherTypeId = 225 THEN 'AR Credit Note'
        WHEN VT.VoucherTypeId = 228 THEN 'Ar Credit Note Reverse'
    END AS VoucherType,
    CASE 
        WHEN S.SVoucherLocationId = 1604 OR LC.LocationName LIKE '%Arfa%' THEN 'Arfa'
        WHEN S.SVoucherLocationId = 1628 OR LC.LocationName LIKE '%Humak%' THEN 'Humak'
    END AS Location,
    SD.SVoucherDetailItemCode,
    I.ItemName,
    IC.ItemClassName,
    B.BrandName,
    S.SVoucherComments,
    SD.SVoucherDetailItemParticulars,
    ROUND(SD.SVoucherDetailQTY, 0) AS SVoucherDetailQTY,
    ROUND(SD.SVoucherDetailSalePrice, 3) AS SVoucherDetailSalePrice,
    ROUND(SD.SVoucherDetailNetAmount, 3) AS SVoucherDetailNetAmount,
    S.SVoucherNo,
    P.ProjectName
FROM SVoucher S
INNER JOIN SVoucherDetail SD 
    ON S.SVoucherId = SD.SVoucherDetailSVoucherId
INNER JOIN VoucherType VT  
    ON VT.VoucherTypeId = S.SVoucherVoucherTypeId
INNER JOIN Location LC 
    ON S.SVoucherLocationId = LC.LocationId
LEFT JOIN Customer C  
    ON S.SVoucherCustomerId = C.CustomerId
LEFT JOIN Item I  
    ON SD.SVoucherDetailItemCode = I.ItemCode
LEFT JOIN ItemClass IC  
    ON I.ItemItemClassId = IC.ItemClassId
LEFT JOIN BRAND B   
    ON B.BrandId = COALESCE(SD.SVoucherDetailBrandId, I.ItemBrandId)
LEFT JOIN Project P 
    ON I.ItemProjectId = P.ProjectId
WHERE
    S.SVoucherDate >= '2026-11-01'
    AND S.SVoucherDate < '2026-12-01'
    AND S.SVoucherIsPost = 1
    AND VT.VoucherTypeId IN (211, 221, 225, 228)
    AND (
        S.SVoucherLocationId IN (1604, 1628)
        OR LC.LocationName LIKE '%Humak%'
        OR LC.LocationName LIKE '%Arfa%'
    )
ORDER BY S.SVoucherDate ASC, S.SVoucherNo;



