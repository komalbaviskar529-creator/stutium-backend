Note 1: How a backend fits with the frontend

Answer these in your own words:

What happens, step by step, when a customer opens a product page? Follow it from the browser to the server and back: request → controller → service → database → response.
What does the JSON that goes over the wire look like? Write one real example for your Ceramic Mug.
What does your frontend do today instead? (Hint: it reads data/products.json through lib/products.ts.) What would change when a real backend exists, and what could stay the same?
Which data must the server calculate, and which can the browser calculate? Think about the price, GST, coupon and delivery date.

Add one diagram of the request flow. Your tracker's example review note asks for it. Draw it with draw.io, Excalidraw or a clear hand drawing, and save the image in the same folder.

Small example: one request and one response, written out, for GET /api/v1/products/ceramic-mug.