
Note 7: E-commerce specifics and order flow

1. Price snapshot. Rahul orders 100 mugs at ₹169, so order_items stores unit_price_paise = 16900, gst_paise and product_name. Next week the price becomes ₹189. The live price_tiers row changes, but the old order doesn't. If order lines only stored variant_id and joined to the price table, old orders would silently change. That would be a bug in invoices and accounts.

2. Stock vs made-to-order. A stock item, like a plain bottle, has a stock count that drops when ordered. A personalised mug is made to order, so it has no stock count but a lead time of 2 working days, which feeds the delivery date.

3. Idempotent payment callback. The gateway may send "payment successful" twice for txn_9XK21. payments.gateway_txn_id is unique, and the handler checks "already confirmed" and returns 200 without acting again. Otherwise the customer gets two emails and the order moves twice.

Order flow for ST-2026-12-00031

Step	Who	Stored or changed	What can go wrong
Check delivery	Customer	Nothing stored, reads pincode rules	411001 not serviceable
Personalise	Customer	Artwork file and message on cart item	Wrong file type or size
Coupon	Customer	Coupon checked, not yet consumed	Expired, minimum quantity not met
Checkout	Customer	orders, order_items with price snapshot	Price changed since cart
Payment	Gateway/system	payments row, order status → PAID	Duplicate webhook
Proof	Admin, then customer	artwork_proofs, status APPROVED	Customer never approves
Printing, dispatch	Admin	A order_status_history row each time	Delay, missed delivery date
Delivered	Admin/system	Status DELIVERED, history row	Wrong address, return

Every status change adds a timestamped history row, so I can answer "every status change with its time" for any order.