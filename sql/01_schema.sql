CREATE TABLE raw_orders (
    order_id TEXT, buyer TEXT, order_date TEXT, amount INTEGER, status TEXT
);
CREATE VIEW audited AS
WITH marked AS (
    SELECT *, COUNT(*) OVER (PARTITION BY order_id) AS occurrences
    FROM raw_orders
)
SELECT *, CASE
    WHEN order_id IS NULL OR trim(order_id) = '' THEN 'missing_order'
    WHEN occurrences > 1 THEN 'duplicate_order'
    WHEN buyer IS NULL OR trim(buyer) = '' THEN 'missing_buyer'
    WHEN date(order_date, '+0 days') IS NOT order_date OR order_date IS NULL THEN 'invalid_date'
    WHEN typeof(amount) <> 'integer' OR amount <= 0 THEN 'invalid_amount'
    WHEN status IS NULL OR status NOT IN ('paid','cancelled') THEN 'invalid_status'
    ELSE 'valid' END AS quality
FROM marked;
CREATE VIEW paid AS
SELECT *, substr(order_date,1,7) AS month FROM audited
WHERE quality='valid' AND status='paid';
