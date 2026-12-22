Note 4: Prisma

What it is. Prisma is an ORM. I describe tables as models in schema.prisma, and it creates the tables (migrations) and gives me a typed client. Model = table, field = column.

Useful pieces. @id, @default(autoincrement()), @unique, @@unique([a, b]), @@index([a]), @relation(fields:, references:). One side holds the FK field and the other side holds the list.

Commands. npx prisma migrate dev --name init generates SQL and applies it. npx prisma studio shows the data.

Example: price tiers (navy mug at 140 pieces)

prisma
model Variant {
  id         BigInt      @id @default(autoincrement())
  productId  BigInt
  product    Product     @relation(fields: [productId], references: [id])
  colour     String
  sku        String      @unique
  priceTiers PriceTier[]
  createdAt  DateTime    @default(now())
  updatedAt  DateTime    @updatedAt
  @@index([productId])
}

model PriceTier {
  id             BigInt   @id @default(autoincrement())
  variantId      BigInt
  variant        Variant  @relation(fields: [variantId], references: [id])
  minQty         Int
  maxQty         Int?
  unitPricePaise Int
  mrpPaise       Int
  createdAt      DateTime @default(now())
  updatedAt      DateTime @updatedAt
  @@unique([variantId, minQty])
  @@index([variantId])
}
Variant holds the list and PriceTier holds the FK.
@@unique([variantId, minQty]) is a business rule: no two tiers can start at the same quantity.
For 140 pieces: minQty <= 140 AND (maxQty >= 140 OR maxQty IS NULL).
Money is an Int in paise, so ₹169.00 is 16900.

