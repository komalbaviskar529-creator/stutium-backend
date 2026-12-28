-- Stutium: the 8 database questions, as MySQL 8 queries.
-- Change the SET lines at the top of each question to try other values.
-- @now is "the current time". By default it is NOW(). To test, run  SET @now = '2026-12-14 10:00:00';  before this file.

SET @now = IFNULL(@now, NOW());


-- ============================================================================
-- Q1. Which products belong to the "Mugs" sub-category of "Corporate gifts",
--     and which occasions and recipients are they tagged with?
-- Tables: categories (twice: parent and sub-category), products, product_occasions, occasions,
--         product_recipients, recipients
-- Note: two LEFT JOINs to tag tables multiply rows. DISTINCT inside GROUP_CONCAT stops duplicates.
-- Index used: categories (parent_id, name) unique, products (category_id, is_active, ...)
-- ============================================================================
SET @parent_category = 'Corporate gifts';
SET @sub_category    = 'Mugs';

SELECT p.id,
       p.name,
       GROUP_CONCAT(DISTINCT oc.name ORDER BY oc.name SEPARATOR ', ') AS occasions,
       GROUP_CONCAT(DISTINCT rc.name ORDER BY rc.name SEPARATOR ', ') AS recipients
FROM categories parent
JOIN categories sub          ON sub.parent_id = parent.id
JOIN products p              ON p.category_id = sub.id AND p.is_active = 1
LEFT JOIN product_occasions po   ON po.product_id = p.id
LEFT JOIN occasions oc           ON oc.id = po.occasion_id
LEFT JOIN product_recipients pr  ON pr.product_id = p.id
LEFT JOIN recipients rc          ON rc.id = pr.recipient_id
WHERE parent.name = @parent_category
  AND sub.name    = @sub_category
GROUP BY p.id, p.name
ORDER BY p.name;


-- ============================================================================
-- Q2. What is the unit price of the navy mug at 140 pieces, and what is its MRP?
-- Tables: products, variants, price_tiers
-- The tier is the row where  min_qty <= quantity <= max_qty  (max_qty NULL = no upper limit).
-- Index used: price_tiers unique (variant_id, min_qty)
-- ============================================================================
SET @product_name = 'Ceramic Mug';
SET @colour       = 'Navy';
SET @qty          = 140;

SELECT p.name, v.colour, v.sku, @qty AS quantity,
       pt.unit_price_paise, pt.mrp_paise,
       pt.unit_price_paise * @qty AS line_price_paise
FROM products p
JOIN variants v     ON v.product_id = p.id AND v.is_active = 1
JOIN price_tiers pt ON pt.variant_id = v.id
WHERE p.name   = @product_name
  AND v.colour = @colour
  AND pt.min_qty <= @qty
  AND (pt.max_qty IS NULL OR pt.max_qty >= @qty);


-- ============================================================================
-- Q3. Can pincode 411001 get this product today? If not, what is the earliest date,
--     and what does that slot cost?
-- Tables: products, delivery_rules, delivery_slots, pincodes, pincode_slots, holidays
-- Rules stored in the database (not in code):
--   lead_working_days   delivery_rules   (made_to_order = 2, ready_stock = 0)
--   skip_sundays        delivery_rules
--   cut-off time        delivery_slots.cutoff_time on the same-day slot (12:00)
--   non-working days    holidays
-- How the date is found:
--   1. Start day = today if the time is before the cut-off, else tomorrow.
--   2. List the next 40 days and keep only working days (no holiday, no Sunday if skip_sundays).
--   3. The earliest date is working day number (lead_working_days + 1), counting from the start day.
--   4. If that date is today but same-day is not possible (not allowed for this product,
--      pincode has no same-day slot, or the cut-off passed), move to the next working day.
-- The same logic must be written in DeliveryService in TypeScript later. This query proves
-- that the tables hold everything it needs.
-- ============================================================================
SET @pincode    = '411001';
SET @product_id = 1;

WITH RECURSIVE
cfg AS (
  SELECT r.lead_working_days AS lead_days,
         r.same_day_allowed,
         r.skip_sundays,
         COALESCE((SELECT s.cutoff_time FROM delivery_slots s WHERE s.is_same_day = 1 AND s.is_active = 1 LIMIT 1), '23:59:59') AS cutoff
  FROM products p
  JOIN delivery_rules r ON r.fulfilment = p.fulfilment
  WHERE p.id = @product_id
),
start_day AS (
  SELECT DATE(@now) AS today,
         DATE(@now) + INTERVAL (TIME(@now) >= cfg.cutoff) DAY AS d0
  FROM cfg
),
days AS (
  SELECT d0 AS d, 1 AS n FROM start_day
  UNION ALL
  SELECT d + INTERVAL 1 DAY, n + 1 FROM days WHERE n < 40
),
work_days AS (
  SELECT days.d, ROW_NUMBER() OVER (ORDER BY days.d) AS rn
  FROM days
  CROSS JOIN cfg
  WHERE NOT EXISTS (SELECT 1 FROM holidays h WHERE h.holiday_date = days.d)
    AND NOT (cfg.skip_sundays = 1 AND DAYOFWEEK(days.d) = 1)
),
same_day_possible AS (
  SELECT (    cfg.same_day_allowed = 1
          AND TIME(@now) < cfg.cutoff
          AND EXISTS (SELECT 1 FROM work_days w WHERE w.d = sd.today)
          AND EXISTS (SELECT 1
                      FROM pincodes pc
                      JOIN pincode_slots ps ON ps.pincode_id = pc.id
                      JOIN delivery_slots s ON s.id = ps.slot_id AND s.is_same_day = 1 AND s.is_active = 1
                      WHERE pc.pincode = @pincode)
         ) AS ok
  FROM cfg CROSS JOIN start_day sd
),
first_try AS (
  SELECT w.d FROM work_days w JOIN cfg ON w.rn = cfg.lead_days + 1
),
earliest AS (
  SELECT CASE
           WHEN (SELECT d FROM first_try) = (SELECT today FROM start_day)
                AND (SELECT ok FROM same_day_possible) = 0
             THEN (SELECT w.d FROM work_days w JOIN cfg ON w.rn = cfg.lead_days + 2)
           ELSE (SELECT d FROM first_try)
         END AS d
)
SELECT @pincode                                              AS pincode,
       COALESCE(pc.is_serviceable, 0)                        AS serviceable,
       IF(COALESCE(pc.is_serviceable, 0) = 1, e.d, NULL)     AS earliest_date,
       IF(COALESCE(pc.is_serviceable, 0) = 1, e.d = DATE(@now), NULL) AS can_deliver_today,
       s.code                                                AS slot_code,
       COALESCE(ps.charge_override_paise, s.charge_paise)    AS slot_charge_paise
FROM earliest e
LEFT JOIN pincodes pc ON pc.pincode = @pincode
LEFT JOIN (pincode_slots ps JOIN delivery_slots s ON s.id = ps.slot_id AND s.is_active = 1)
       ON ps.pincode_id = pc.id AND s.is_same_day = (e.d = DATE(@now));


-- ============================================================================
-- Q4. What is in guest cart X: each line's variant, quantity, add-ons, artwork file and message?
-- Tables: carts, cart_items, variants, products, cart_item_addons, addons, uploaded_files
-- Index used: carts unique (session_token), cart_items (cart_id)
-- ============================================================================
SET @session_token = 'guest-token-X';

SELECT ci.id                AS line_id,
       p.name               AS product,
       v.sku, v.colour, v.size,
       ci.quantity,
       ad.addons,
       f.original_name      AS artwork_file,
       f.storage_key        AS artwork_path,
       ci.personal_message  AS message
FROM carts c
JOIN cart_items ci ON ci.cart_id = c.id
JOIN variants v    ON v.id = ci.variant_id
JOIN products p    ON p.id = v.product_id
LEFT JOIN uploaded_files f ON f.id = ci.artwork_file_id
LEFT JOIN (
    SELECT cia.cart_item_id,
           GROUP_CONCAT(CONCAT(a.name, IF(cia.message IS NULL, '', CONCAT(' (', cia.message, ')')))
                        ORDER BY a.name SEPARATOR '; ') AS addons
    FROM cart_item_addons cia
    JOIN addons a ON a.id = cia.addon_id
    GROUP BY cia.cart_item_id
) ad ON ad.cart_item_id = ci.id
WHERE c.session_token = @session_token
ORDER BY ci.id;


-- ============================================================================
-- Q5. Is coupon BULK10 valid today for this cart, and how many times has this user already used it?
-- Tables: coupons, coupon_usages, cart_items, price_tiers
-- Every rule is its own column, so the answer shows WHICH rule failed.
-- The cart subtotal uses the price tier that matches each line's quantity.
-- This query only checks. It does not use the coupon up. The use is written when the order is placed.
-- ============================================================================
SET @coupon_code = 'BULK10';
SET @cart_id     = 1;
SET @user_id     = 2;

SELECT x.*,
       (x.active_and_in_dates AND x.total_limit_ok AND x.user_limit_ok AND x.min_qty_ok AND x.min_order_ok) AS is_valid
FROM (
  SELECT c.code,
         (c.is_active = 1 AND @now BETWEEN c.starts_at AND c.ends_at)              AS active_and_in_dates,
         (c.total_use_limit IS NULL OR c.used_count < c.total_use_limit)            AS total_limit_ok,
         COALESCE(u.times_used, 0)                                                  AS times_used_by_user,
         c.per_user_limit,
         (c.per_user_limit IS NULL OR COALESCE(u.times_used, 0) < c.per_user_limit) AS user_limit_ok,
         cart.qty                                                                   AS cart_qty,
         c.min_qty,
         (c.min_qty IS NULL OR cart.qty >= c.min_qty)                               AS min_qty_ok,
         cart.subtotal_paise                                                        AS cart_subtotal_paise,
         (c.min_order_paise IS NULL OR cart.subtotal_paise >= c.min_order_paise)    AS min_order_ok
  FROM coupons c
  LEFT JOIN (SELECT coupon_id, COUNT(*) AS times_used
             FROM coupon_usages
             WHERE user_id = @user_id
             GROUP BY coupon_id) u ON u.coupon_id = c.id
  CROSS JOIN (SELECT SUM(ci.quantity)                         AS qty,
                     SUM(ci.quantity * pt.unit_price_paise)   AS subtotal_paise
              FROM cart_items ci
              JOIN price_tiers pt ON pt.variant_id = ci.variant_id
                                 AND ci.quantity >= pt.min_qty
                                 AND (pt.max_qty IS NULL OR ci.quantity <= pt.max_qty)
              WHERE ci.cart_id = @cart_id) cart
  WHERE c.code = @coupon_code
) x;


-- ============================================================================
-- Q6. For order ST-2026-12-00031: the address, delivery date, every line with the price paid,
--     the GST, the coupon used, the payment status and every status change with its time.
-- Three result sets: (a) the order header, (b) the lines, (c) the status history.
-- Everything comes from the copies saved on the order, so a later price or address change
-- cannot change what this shows.
-- Index used: orders unique (order_number), order_items (order_id), order_status_history (order_id, created_at)
-- ============================================================================
SET @order_number = 'ST-2026-12-00031';

-- 6a. Header: address, delivery, coupon, totals, payment status
SELECT o.order_number, o.status,
       o.ship_name, o.ship_phone, o.ship_line1, o.ship_line2, o.ship_landmark, o.ship_city, o.ship_state, o.ship_pincode,
       o.billing_company, o.billing_gstin,
       o.delivery_date, o.delivery_slot_name, o.delivery_charge_paise,
       o.coupon_code, o.discount_paise,
       o.subtotal_paise, o.addons_paise, o.gst_paise, o.total_paise,
       pay.status AS payment_status, pay.gateway_txn_id, pay.paid_at
FROM orders o
LEFT JOIN payments pay ON pay.id = (SELECT MAX(p2.id) FROM payments p2 WHERE p2.order_id = o.id)
WHERE o.order_number = @order_number;

-- 6b. Lines: price paid and GST for each line
SELECT oi.id AS line_id, oi.product_name, oi.variant_label, oi.sku, oi.quantity,
       oi.unit_price_paise, oi.line_subtotal_paise, oi.addons_paise, oi.discount_paise,
       oi.taxable_paise, oi.gst_rate_bps, oi.gst_paise, oi.line_total_paise
FROM orders o
JOIN order_items oi ON oi.order_id = o.id
WHERE o.order_number = @order_number
ORDER BY oi.id;

-- 6c. Every status change with its time (changed_by is empty when the system did it)
SELECT h.created_at AS changed_at, h.from_status, h.to_status,
       COALESCE(u.name, 'system') AS changed_by, h.note
FROM orders o
JOIN order_status_history h ON h.order_id = o.id
LEFT JOIN users u ON u.id = h.changed_by_user_id
WHERE o.order_number = @order_number
ORDER BY h.created_at, h.id;


-- ============================================================================
-- Q7. Which orders have artwork still waiting for proof approval?
-- Tables: artwork_proofs, order_items, orders, users
-- Only the latest proof version of each line counts.
-- Index used: artwork_proofs (status, created_at), artwork_proofs unique (order_item_id, version)
-- ============================================================================
SELECT o.order_number, u.name AS customer, oi.product_name,
       ap.version, ap.created_at AS proof_sent_at,
       DATEDIFF(@now, ap.created_at) AS days_waiting
FROM artwork_proofs ap
JOIN order_items oi ON oi.id = ap.order_item_id
JOIN orders o       ON o.id = oi.order_id
JOIN users u        ON u.id = o.user_id
WHERE ap.status = 'sent'
  AND o.status  = 'proof_pending'
  AND ap.version = (SELECT MAX(x.version) FROM artwork_proofs x WHERE x.order_item_id = ap.order_item_id)
ORDER BY ap.created_at;


-- ============================================================================
-- Q8. How much did we sell per category last month?
-- Tables: order_items, orders, categories
-- Counts paid orders only (not pending_payment, not cancelled).
-- Uses the category saved on each order line, so moving a product later does not change old reports.
-- Index used: orders (created_at), orders (status, created_at)
-- ============================================================================
SET @month_start = DATE_FORMAT(@now - INTERVAL 1 MONTH, '%Y-%m-01');
SET @month_end   = DATE_FORMAT(@now, '%Y-%m-01');

SELECT c.name AS category,
       parent.name AS parent_category,
       SUM(oi.quantity)         AS pieces,
       SUM(oi.taxable_paise)    AS sales_before_gst_paise,
       SUM(oi.line_total_paise) AS sales_with_gst_paise
FROM order_items oi
JOIN orders o          ON o.id = oi.order_id
JOIN categories c      ON c.id = oi.category_id
LEFT JOIN categories parent ON parent.id = c.parent_id
WHERE o.created_at >= @month_start
  AND o.created_at <  @month_end
  AND o.status NOT IN ('pending_payment', 'cancelled')
GROUP BY c.id, c.name, parent.name
ORDER BY sales_before_gst_paise DESC;
