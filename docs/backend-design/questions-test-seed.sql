-- Small TEST data to prove questions.sql returns correct rows.
-- This is NOT the Day 7 seed script. The Day 7 seed must match your frontend mock data
-- (16 products, 20 pincodes, 3 coupons).
-- Every insert gives created_at and updated_at, because Prisma does not set a database default for updated_at.

SET @t = '2026-12-01 09:00:00';

INSERT INTO users (id, email, phone, name, password_hash, role, status, created_at, updated_at) VALUES
 (1, 'admin@stutium.test', NULL,         'Stutium Admin', REPEAT('a', 60), 'admin',    'active', @t, @t),
 (2, 'rahul@example.com',  '9800000001', 'Rahul Mehta',   REPEAT('b', 60), 'customer', 'active', @t, @t),
 (3, 'komal@example.com',  '9800000002', 'Komal',         REPEAT('c', 60), 'customer', 'active', @t, @t);

INSERT INTO addresses (id, user_id, recipient_name, phone, line1, line2, landmark, city, state, pincode, is_default, company_name, gstin, created_at, updated_at) VALUES
 (1, 2, 'Rahul Mehta', '9800000001', '12 MG Road', NULL, 'Near Camp', 'Pune', 'Maharashtra', '411001', 1, 'Acme Pvt Ltd', '27ABCDE1234F1Z5', @t, @t);

INSERT INTO tax_rates (id, name, rate_bps, hsn_code, created_at, updated_at) VALUES (1, 'GST 18%', 1800, '6912', @t, @t);

INSERT INTO categories (id, parent_id, name, slug, sort_order, is_active, created_at, updated_at) VALUES
 (1, NULL, 'Corporate gifts', 'corporate-gifts', 1, 1, @t, @t),
 (2, 1,    'Mugs',            'mugs',            1, 1, @t, @t),
 (3, 1,    'Bottles',         'bottles',         2, 1, @t, @t),
 (4, NULL, 'Home decor',      'home-decor',      2, 1, @t, @t);

INSERT INTO occasions (id, name, slug, sort_order, created_at, updated_at) VALUES
 (1, 'Diwali', 'diwali', 1, @t, @t), (2, 'Birthday', 'birthday', 2, @t, @t), (3, 'Corporate events', 'corporate-events', 3, @t, @t);
INSERT INTO recipients (id, name, slug, sort_order, created_at, updated_at) VALUES
 (1, 'Colleagues', 'colleagues', 1, @t, @t), (2, 'Clients', 'clients', 2, @t, @t), (3, 'Friends', 'friends', 3, @t, @t);

INSERT INTO products (id, category_id, tax_rate_id, name, slug, description, fulfilment, from_price_paise, is_featured, is_active, created_at, updated_at) VALUES
 (1, 2, 1, 'Ceramic Mug', 'ceramic-mug', 'Personalised ceramic mug', 'made_to_order', 14900, 1, 1, @t, @t),
 (2, 3, 1, 'Steel Bottle', 'steel-bottle', 'Insulated steel bottle',  'ready_stock',   34900, 0, 1, @t, @t),
 (3, 4, 1, 'Photo Frame',  'photo-frame',  'Wooden photo frame',      'made_to_order', 49900, 0, 1, @t, @t);

INSERT INTO variants (id, product_id, sku, colour, size, stock_qty, is_active, created_at, updated_at) VALUES
 (1, 1, 'MUG-NAVY',     'Navy',   '350ml', NULL, 1, @t, @t),
 (2, 1, 'MUG-WHITE',    'White',  '350ml', NULL, 1, @t, @t),
 (3, 2, 'BOTTLE-STEEL', 'Steel',  '750ml', 500,  1, @t, @t),
 (4, 3, 'FRAME-A4',     'Walnut', 'A4',    NULL, 1, @t, @t);

INSERT INTO product_occasions (id, product_id, occasion_id, created_at, updated_at) VALUES
 (1, 1, 1, @t, @t), (2, 1, 3, @t, @t), (3, 2, 3, @t, @t), (4, 3, 2, @t, @t);
INSERT INTO product_recipients (id, product_id, recipient_id, created_at, updated_at) VALUES
 (1, 1, 1, @t, @t), (2, 1, 2, @t, @t), (3, 2, 1, @t, @t), (4, 3, 3, @t, @t);

INSERT INTO addons (id, name, type, price_paise, needs_text, is_active, created_at, updated_at) VALUES
 (1, 'Gift wrap',    'gift_wrap',    5000, 0, 1, @t, @t),
 (2, 'Message card', 'message_card', 3000, 1, 1, @t, @t);
INSERT INTO product_addons (id, product_id, addon_id, created_at, updated_at) VALUES (1, 1, 1, @t, @t), (2, 1, 2, @t, @t), (3, 2, 1, @t, @t);

INSERT INTO price_tiers (id, variant_id, min_qty, max_qty, unit_price_paise, mrp_paise, created_at, updated_at) VALUES
 (1, 1, 50,  99,   18900, 24900, @t, @t),
 (2, 1, 100, 199,  16900, 24900, @t, @t),
 (3, 1, 200, NULL, 14900, 24900, @t, @t),
 (4, 3, 1,   NULL, 34900, 44900, @t, @t);

INSERT INTO pincodes (id, pincode, city, state, is_serviceable, created_at, updated_at) VALUES
 (1, '411001', 'Pune',   'Maharashtra', 1, @t, @t),
 (2, '400001', 'Mumbai', 'Maharashtra', 1, @t, @t),
 (3, '999999', 'Remote', 'Unknown',     0, @t, @t);
INSERT INTO delivery_slots (id, code, name, charge_paise, is_same_day, cutoff_time, is_active, created_at, updated_at) VALUES
 (1, 'STANDARD', 'Standard delivery', 9900,  0, NULL,       1, @t, @t),
 (2, 'SAME_DAY', 'Same-day delivery', 29900, 1, '12:00:00', 1, @t, @t);
INSERT INTO pincode_slots (id, pincode_id, slot_id, charge_override_paise, created_at, updated_at) VALUES
 (1, 1, 1, NULL, @t, @t), (2, 1, 2, NULL, @t, @t), (3, 2, 1, NULL, @t, @t);
INSERT INTO delivery_rules (id, fulfilment, lead_working_days, same_day_allowed, skip_sundays, created_at, updated_at) VALUES
 (1, 'ready_stock',   0, 1, 0, @t, @t),
 (2, 'made_to_order', 2, 0, 1, @t, @t);
INSERT INTO holidays (id, holiday_date, name, created_at, updated_at) VALUES (1, '2026-12-16', 'Test holiday', @t, @t);

INSERT INTO uploaded_files (id, owner_user_id, owner_session_token, storage_key, original_name, mime_type, size_bytes, purpose, status, created_at, updated_at) VALUES
 (1, NULL, 'guest-token-X', 'artwork/guest/a1.png',  'acme-logo.png',  'image/png', 120000, 'artwork', 'temp',     @t, @t),
 (2, 1,    NULL,            'proof/o31/v1.png',      'proof-v1.png',   'image/png', 150000, 'proof',   'attached', @t, @t),
 (3, 2,    NULL,            'artwork/rahul/b2.png',  'acme-logo-2.png','image/png', 110000, 'artwork', 'attached', @t, @t);

INSERT INTO coupons (id, code, description, percent_off, flat_off_paise, max_discount_paise, min_qty, min_order_paise, starts_at, ends_at, total_use_limit, per_user_limit, used_count, is_active, created_at, updated_at) VALUES
 (1, 'BULK10', '10% off for 100 pieces or more', 10, NULL, NULL, 100, NULL, '2026-12-01 00:00:00', '2026-12-31 23:59:59', 100, 2, 3, 1, @t, @t);

INSERT INTO carts (id, user_id, session_token, coupon_id, delivery_pincode, delivery_date, delivery_slot_id, last_activity_at, created_at, updated_at) VALUES
 (1, NULL, 'guest-token-X', NULL, NULL, NULL, NULL, @t, @t, @t),
 (2, 2,    NULL,            NULL, NULL, NULL, NULL, @t, @t, @t);
INSERT INTO cart_items (id, cart_id, variant_id, quantity, artwork_file_id, personal_message, created_at, updated_at) VALUES
 (1, 1, 1, 140, 1,    'Happy Diwali, Team Acme', @t, @t),
 (2, 1, 3, 10,  NULL, NULL,                      @t, @t),
 (3, 2, 1, 60,  NULL, NULL,                      @t, @t);
INSERT INTO cart_item_addons (id, cart_item_id, addon_id, message, created_at, updated_at) VALUES
 (1, 1, 1, NULL, @t, @t),
 (2, 1, 2, 'From all of us at Acme', @t, @t);

-- ---------- orders ----------
INSERT INTO order_counters (id, month_key, last_number, created_at, updated_at) VALUES (1, '2026-12', 31, @t, @t), (2, '2026-11', 14, @t, @t);

INSERT INTO orders (id, order_number, user_id, status, address_id, ship_name, ship_phone, ship_line1, ship_line2, ship_landmark, ship_city, ship_state, ship_pincode,
                    billing_company, billing_gstin, delivery_date, delivery_slot_id, delivery_slot_name, delivery_charge_paise, coupon_id, coupon_code,
                    subtotal_paise, addons_paise, discount_paise, gst_paise, total_paise, created_at, updated_at) VALUES
 (1, 'ST-2026-12-00031', 2, 'proof_pending', 1, 'Rahul Mehta', '9800000001', '12 MG Road', NULL, 'Near Camp', 'Pune', 'Maharashtra', '411001',
     'Acme Pvt Ltd', '27ABCDE1234F1Z5', '2026-12-18', 1, 'Standard delivery', 9900, 1, 'BULK10',
     1690000, 5000, 169000, 274680, 1810580, '2026-12-02 11:30:00', '2026-12-03 10:00:00'),
 (2, 'ST-2026-11-00012', 2, 'delivered', 1, 'Rahul Mehta', '9800000001', '12 MG Road', NULL, 'Near Camp', 'Pune', 'Maharashtra', '411001',
     NULL, NULL, '2026-11-14', 1, 'Standard delivery', 0, NULL, NULL,
     1745000, 0, 0, 314100, 2059100, '2026-11-10 14:00:00', '2026-11-14 18:00:00'),
 (3, 'ST-2026-11-00013', 3, 'delivered', NULL, 'Komal', '9800000002', '5 FC Road', NULL, NULL, 'Pune', 'Maharashtra', '411001',
     NULL, NULL, '2026-11-24', 1, 'Standard delivery', 0, NULL, NULL,
     1690000, 0, 0, 304200, 1994200, '2026-11-20 09:00:00', '2026-11-24 18:00:00'),
 (4, 'ST-2026-11-00014', 3, 'cancelled', NULL, 'Komal', '9800000002', '5 FC Road', NULL, NULL, 'Pune', 'Maharashtra', '411001',
     NULL, NULL, '2026-11-30', 1, 'Standard delivery', 0, NULL, NULL,
     349000, 0, 0, 62820, 411820, '2026-11-25 09:00:00', '2026-11-25 09:30:00');

INSERT INTO order_items (id, order_id, variant_id, category_id, product_name, variant_label, sku, quantity, unit_price_paise, mrp_paise, line_subtotal_paise,
                         addons_paise, discount_paise, taxable_paise, gst_rate_bps, gst_paise, line_total_paise, artwork_file_id, personal_message, created_at, updated_at) VALUES
 (1, 1, 1, 2, 'Ceramic Mug',  'Navy / 350ml',  'MUG-NAVY',     100, 16900, 24900, 1690000, 5000, 169000, 1526000, 1800, 274680, 1800680, 3, 'Happy Diwali, Team Acme', '2026-12-02 11:30:00', '2026-12-02 11:30:00'),
 (2, 2, 3, 3, 'Steel Bottle', 'Steel / 750ml', 'BOTTLE-STEEL',  50, 34900, 44900, 1745000, 0, 0, 1745000, 1800, 314100, 2059100, NULL, NULL, '2026-11-10 14:00:00', '2026-11-10 14:00:00'),
 (3, 3, 1, 2, 'Ceramic Mug',  'Navy / 350ml',  'MUG-NAVY',     100, 16900, 24900, 1690000, 0, 0, 1690000, 1800, 304200, 1994200, NULL, NULL, '2026-11-20 09:00:00', '2026-11-20 09:00:00'),
 (4, 4, 3, 3, 'Steel Bottle', 'Steel / 750ml', 'BOTTLE-STEEL',  10, 34900, 44900,  349000, 0, 0,  349000, 1800,  62820,  411820, NULL, NULL, '2026-11-25 09:00:00', '2026-11-25 09:00:00');

INSERT INTO order_item_addons (id, order_item_id, addon_id, addon_name, price_paise, message, created_at, updated_at) VALUES
 (1, 1, 1, 'Gift wrap', 5000, NULL, '2026-12-02 11:30:00', '2026-12-02 11:30:00');

INSERT INTO order_status_history (id, order_id, from_status, to_status, changed_by_user_id, note, created_at, updated_at) VALUES
 (1, 1, NULL,              'pending_payment', NULL, 'Order placed',      '2026-12-02 11:30:00', '2026-12-02 11:30:00'),
 (2, 1, 'pending_payment', 'paid',            NULL, 'Payment confirmed', '2026-12-02 11:35:10', '2026-12-02 11:35:10'),
 (3, 1, 'paid',            'proof_pending',   1,    'Proof sent',        '2026-12-03 10:00:00', '2026-12-03 10:00:00');

INSERT INTO payments (id, order_id, gateway, gateway_order_id, gateway_txn_id, status, amount_paise, refunded_paise, method, failure_reason, paid_at, webhook_payload, created_at, updated_at) VALUES
 (1, 1, 'razorpay', 'order_TEST1', 'txn_9XK21', 'success', 1810580, 0, 'upi', NULL, '2026-12-02 11:35:10', NULL, '2026-12-02 11:31:00', '2026-12-02 11:35:10');

INSERT INTO artwork_proofs (id, order_item_id, version, file_id, status, customer_comment, sent_by_user_id, responded_at, created_at, updated_at) VALUES
 (1, 1, 1, 2, 'sent', NULL, 1, NULL, '2026-12-03 10:00:00', '2026-12-03 10:00:00');

INSERT INTO coupon_usages (id, coupon_id, user_id, order_id, created_at, updated_at) VALUES (1, 1, 2, 1, '2026-12-02 11:30:00', '2026-12-02 11:30:00');
