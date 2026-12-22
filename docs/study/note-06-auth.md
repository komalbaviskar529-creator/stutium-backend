Note 6: Auth (bcrypt, JWT, roles)

Authentication vs authorization. Authentication is who you are. Authorization is what you may do.

Hashing vs encryption. Hashing is one-way, encryption can be reversed. Passwords are hashed. bcrypt adds a salt and is deliberately slow, which resists brute force. Only the hash is stored.

JWT. A signed token (header.payload.signature) holding the user id, role and expiry. The server recomputes the signature with its secret and keeps no session.

Example: login flow

Komal registers. The server stores bcrypt.hash(password, 10), never the password.
She calls POST /api/v1/auth/login.
The server finds the user and runs bcrypt.compare(password, hash).
It returns { "accessToken": "eyJhbGciOi...", "expiresIn": 900 }.
The token payload is { "sub": 42, "role": "customer", "exp": ... }.
Later requests send Authorization: Bearer <token>.

Roles with a guard

ts
@Post()
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles('admin')
createProduct(@Body() dto: CreateProductDto) { ... }

A customer token gets 403, and no token gets 401.

Data-level authorization. GET /orders/ST-2026-12-00031 must also check that the order belongs to the logged-in user. A valid token alone is not enough.

Token storage trade-off. localStorage is exposed to XSS. httpOnly cookies are exposed to CSRF (needs protection).

