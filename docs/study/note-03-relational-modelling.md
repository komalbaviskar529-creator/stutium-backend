Note 3: Relational modelling

Basics. A table holds one kind of thing, a row is one item and a column is one fact. A primary key (PK) identifies a row and a foreign key (FK) points to another table's PK.

Relationships

One-to-many: one category has many products, so products.category_id is the FK on the "many" side.
Many-to-many: products and occasions need a join table, product_occasions (product_id, occasion_id), with a unique key on the pair.
Self-reference: categories.parent_id (nullable) lets "Mugs" sit under "Corporate gifts".

Normal forms. 1NF: one value per cell, no lists like "red,blue". 2NF: every column depends on the whole key. 3NF: non-key columns depend only on the key, not on each other.

Example: splitting a messy table

order_id	customer_name	phone	product_name	price	category
31	Rahul	98xxxx	Navy Mug	169	Corporate gifts
31	Rahul	98xxxx	Steel Bottle	349	Corporate gifts

Problem: Rahul's phone and the category name repeat, so one edit can leave rows disagreeing. After splitting I get users, categories, products, orders and order_items. category_name must not sit in products, because it depends on category_id, not on the product (a 3NF violation).

When to split: when data repeats across rows, or a column describes something other than the row's key.


