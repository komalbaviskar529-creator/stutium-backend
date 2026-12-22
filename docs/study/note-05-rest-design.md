Note 5: REST API design

Rules. Resources are plural nouns (/products, /orders) and the HTTP verb is the action: GET reads, POST creates, PATCH updates part, PUT replaces, DELETE removes. All paths start with /api/v1. Lists are paginated and errors share one format.

Example: cart endpoints

Action	Endpoint	Success
Get my cart	GET /api/v1/cart	200
Add item	POST /api/v1/cart/items	201
Change quantity	PATCH /api/v1/cart/items/501	200
Remove item	DELETE /api/v1/cart/items/501	204
Apply coupon	POST /api/v1/cart/coupon	200

List response for GET /api/v1/products?category=mugs&sort=price_asc&page=1&pageSize=12:

json
{ "data": [ { "id": 7, "name": "Navy Mug", "fromPricePaise": 16900 } ],
  "page": 1, "pageSize": 12, "total": 38 }

Error response (invalid coupon):

json
{ "code": "COUPON_MIN_QTY_NOT_MET",
  "message": "BULK10 needs at least 100 pieces",
  "details": { "required": 100, "current": 60 } }

Applying a coupon is POST because it creates a coupon application on the cart. I should be ready to defend that choice. Pick one status code for validation errors (400 is Nest's default) and use it everywhere.


 