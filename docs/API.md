# API Documentation - DreamBigTechnologies.com Blog

> Complete REST API reference for the DreamBigTechnologies.com blog application.

**Base URL (Development):** `http://localhost:5001/api`  
**Base URL (Production):** `https://dreambigtechnologies.com/api`  
**API Version:** 1.0  
**Last Updated:** November 18, 2025

---

## 📋 Table of Contents

1. [Authentication](#authentication)
2. [Blog Posts](#blog-posts)
3. [Error Handling](#error-handling)
4. [Status Codes](#status-codes)
5. [Rate Limiting](#rate-limiting)

---

## 🔐 Authentication

All protected endpoints require a valid JWT token in the Authorization header.

### Format

```http
Authorization: Bearer <your-jwt-token>
```

### Token Lifetime

- **Development:** 7 days
- **Production:** 7 days
- Tokens include: `userId`, `email`, `iat` (issued at), `exp` (expiration)

---

## 📝 Endpoints

### Base Endpoint

#### GET /api

Health check endpoint.

**Response:**

```json
{
  "message": "Welcome to DreamBigTechnologies.com Blog API"
}
```

---

## 🔑 Authentication Endpoints

### Register User

Create a new user account.

**Endpoint:** `POST /api/auth/register`  
**Access:** Public  
**Content-Type:** `application/json`

#### Request Body

```json
{
  "email": "user@example.com",
  "password": "securepassword123",
  "name": "John Doe",
  "bio": "Optional bio text"
}
```

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| email | string | Yes | Valid email address |
| password | string | Yes | Minimum 6 characters |
| name | string | Yes | User's full name |
| bio | string | No | User biography |

#### Success Response (201 Created)

```json
{
  "message": "User registered successfully",
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": "08512e72-d7a8-4edb-a87d-1c272f595912",
    "email": "user@example.com",
    "name": "John Doe",
    "bio": "Optional bio text",
    "createdAt": "2025-11-18T18:15:11.420Z"
  }
}
```

#### Error Responses

**400 Bad Request** - Validation error
```json
{
  "error": "Email already exists"
}
```

**400 Bad Request** - Missing fields
```json
{
  "error": "Email, password, and name are required"
}
```

**500 Internal Server Error**
```json
{
  "error": "Failed to register user"
}
```

#### Example Request (curl)

```bash
curl -X POST http://localhost:5001/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "john@example.com",
    "password": "password123",
    "name": "John Doe"
  }'
```

---

### Login

Authenticate user and receive JWT token.

**Endpoint:** `POST /api/auth/login`  
**Access:** Public  
**Content-Type:** `application/json`

#### Request Body

```json
{
  "email": "user@example.com",
  "password": "securepassword123"
}
```

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| email | string | Yes | User's email address |
| password | string | Yes | User's password |

#### Success Response (200 OK)

```json
{
  "message": "Login successful",
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": "08512e72-d7a8-4edb-a87d-1c272f595912",
    "email": "user@example.com",
    "name": "John Doe",
    "bio": "Optional bio text",
    "createdAt": "2025-11-18T18:15:11.420Z",
    "updatedAt": "2025-11-18T18:15:11.420Z"
  }
}
```

#### Error Responses

**400 Bad Request** - Missing fields
```json
{
  "error": "Email and password are required"
}
```

**401 Unauthorized** - Invalid credentials
```json
{
  "error": "Invalid email or password"
}
```

**500 Internal Server Error**
```json
{
  "error": "Login failed"
}
```

#### Example Request (curl)

```bash
curl -X POST http://localhost:5001/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "john@example.com",
    "password": "password123"
  }'
```

---

## 📝 Blog Post Endpoints

### Get All Posts

Retrieve all published blog posts.

**Endpoint:** `GET /api/posts`  
**Access:** Public  
**Query Parameters:** None

#### Success Response (200 OK)

```json
{
  "count": 2,
  "posts": [
    {
      "id": "dc566410-b247-4874-8399-a3a2c30f9f41",
      "title": "Welcome to DreamBigTechnologies.com",
      "content": "This is our first blog post! We are excited...",
      "published": true,
      "createdAt": "2025-11-18T18:58:03.839Z",
      "updatedAt": "2025-11-18T18:59:28.797Z",
      "authorId": "08512e72-d7a8-4edb-a87d-1c272f595912",
      "author": {
        "id": "08512e72-d7a8-4edb-a87d-1c272f595912",
        "name": "Admin User",
        "email": "admin@dreambigtechnologies.com"
      }
    }
  ]
}
```

#### Empty Response (200 OK)

```json
{
  "count": 0,
  "posts": []
}
```

#### Example Request (curl)

```bash
curl http://localhost:5001/api/posts
```

---

### Get Single Post

Retrieve a specific blog post by ID.

**Endpoint:** `GET /api/posts/:id`  
**Access:** Public  
**URL Parameters:** `id` (string, required) - Post UUID

#### Success Response (200 OK)

```json
{
  "post": {
    "id": "dc566410-b247-4874-8399-a3a2c30f9f41",
    "title": "Welcome to DreamBigTechnologies.com",
    "content": "This is our first blog post! We are excited...",
    "published": true,
    "createdAt": "2025-11-18T18:58:03.839Z",
    "updatedAt": "2025-11-18T18:59:28.797Z",
    "authorId": "08512e72-d7a8-4edb-a87d-1c272f595912",
    "author": {
      "id": "08512e72-d7a8-4edb-a87d-1c272f595912",
      "name": "Admin User",
      "email": "admin@dreambigtechnologies.com"
    }
  }
}
```

#### Error Responses

**404 Not Found**
```json
{
  "error": "Blog post not found"
}
```

**500 Internal Server Error**
```json
{
  "error": "Failed to fetch blog post"
}
```

#### Example Request (curl)

```bash
curl http://localhost:5001/api/posts/dc566410-b247-4874-8399-a3a2c30f9f41
```

---

### Create Post

Create a new blog post (requires authentication).

**Endpoint:** `POST /api/posts`  
**Access:** Protected (JWT required)  
**Content-Type:** `application/json`

#### Request Headers

```http
Authorization: Bearer <your-jwt-token>
Content-Type: application/json
```

#### Request Body

```json
{
  "title": "My New Blog Post",
  "content": "This is the content of my blog post...",
  "published": true
}
```

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| title | string | Yes | Post title |
| content | string | Yes | Post content (can be long text) |
| published | boolean | No | Publish status (default: false) |

#### Success Response (201 Created)

```json
{
  "message": "Blog post created successfully",
  "post": {
    "id": "9fe2121e-6df7-4ccd-a8a5-dc147e774912",
    "title": "My New Blog Post",
    "content": "This is the content of my blog post...",
    "published": true,
    "createdAt": "2025-11-18T19:06:45.934Z",
    "updatedAt": "2025-11-18T19:06:45.934Z",
    "authorId": "08512e72-d7a8-4edb-a87d-1c272f595912",
    "author": {
      "id": "08512e72-d7a8-4edb-a87d-1c272f595912",
      "name": "Admin User",
      "email": "admin@dreambigtechnologies.com"
    }
  }
}
```

#### Error Responses

**400 Bad Request** - Missing required fields
```json
{
  "error": "Title and content are required"
}
```

**401 Unauthorized** - Missing or invalid token
```json
{
  "error": "Authentication required"
}
```

**500 Internal Server Error**
```json
{
  "error": "Failed to create blog post"
}
```

#### Example Request (curl)

```bash
curl -X POST http://localhost:5001/api/posts \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..." \
  -d '{
    "title": "My New Blog Post",
    "content": "This is the content of my blog post...",
    "published": true
  }'
```

---

### Get My Posts

Retrieve all posts created by the authenticated user.

**Endpoint:** `GET /api/posts/my/posts`  
**Access:** Protected (JWT required)

#### Request Headers

```http
Authorization: Bearer <your-jwt-token>
```

#### Success Response (200 OK)

```json
{
  "count": 3,
  "posts": [
    {
      "id": "9fe2121e-6df7-4ccd-a8a5-dc147e774912",
      "title": "My New Blog Post",
      "content": "This is the content...",
      "published": true,
      "createdAt": "2025-11-18T19:06:45.934Z",
      "updatedAt": "2025-11-18T19:06:45.934Z",
      "authorId": "08512e72-d7a8-4edb-a87d-1c272f595912",
      "author": {
        "id": "08512e72-d7a8-4edb-a87d-1c272f595912",
        "name": "Admin User",
        "email": "admin@dreambigtechnologies.com"
      }
    }
  ]
}
```

**Note:** Includes both published and unpublished posts.

#### Error Responses

**401 Unauthorized**
```json
{
  "error": "Authentication required"
}
```

**500 Internal Server Error**
```json
{
  "error": "Failed to fetch your posts"
}
```

#### Example Request (curl)

```bash
curl http://localhost:5001/api/posts/my/posts \
  -H "Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
```

---

### Update Post

Update an existing blog post (author only).

**Endpoint:** `PUT /api/posts/:id`  
**Access:** Protected (JWT required, author only)  
**URL Parameters:** `id` (string, required) - Post UUID  
**Content-Type:** `application/json`

#### Request Headers

```http
Authorization: Bearer <your-jwt-token>
Content-Type: application/json
```

#### Request Body

All fields are optional. Only include fields you want to update.

```json
{
  "title": "Updated Title",
  "content": "Updated content...",
  "published": false
}
```

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| title | string | No | Updated post title |
| content | string | No | Updated post content |
| published | boolean | No | Updated publish status |

#### Success Response (200 OK)

```json
{
  "message": "Blog post updated successfully",
  "post": {
    "id": "9fe2121e-6df7-4ccd-a8a5-dc147e774912",
    "title": "Updated Title",
    "content": "Updated content...",
    "published": false,
    "createdAt": "2025-11-18T19:06:45.934Z",
    "updatedAt": "2025-11-18T19:20:15.123Z",
    "authorId": "08512e72-d7a8-4edb-a87d-1c272f595912",
    "author": {
      "id": "08512e72-d7a8-4edb-a87d-1c272f595912",
      "name": "Admin User",
      "email": "admin@dreambigtechnologies.com"
    }
  }
}
```

**Note:** `updatedAt` timestamp is automatically updated.

#### Error Responses

**401 Unauthorized** - Missing or invalid token
```json
{
  "error": "Authentication required"
}
```

**403 Forbidden** - User is not the author
```json
{
  "error": "You can only update your own posts"
}
```

**404 Not Found** - Post doesn't exist
```json
{
  "error": "Blog post not found"
}
```

**500 Internal Server Error**
```json
{
  "error": "Failed to update blog post"
}
```

#### Example Request (curl)

```bash
curl -X PUT http://localhost:5001/api/posts/9fe2121e-6df7-4ccd-a8a5-dc147e774912 \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..." \
  -d '{
    "title": "Updated Title",
    "published": false
  }'
```

---

### Delete Post

Delete a blog post (author only).

**Endpoint:** `DELETE /api/posts/:id`  
**Access:** Protected (JWT required, author only)  
**URL Parameters:** `id` (string, required) - Post UUID

#### Request Headers

```http
Authorization: Bearer <your-jwt-token>
```

#### Success Response (200 OK)

```json
{
  "message": "Blog post deleted successfully"
}
```

#### Error Responses

**401 Unauthorized** - Missing or invalid token
```json
{
  "error": "Authentication required"
}
```

**403 Forbidden** - User is not the author
```json
{
  "error": "You can only delete your own posts"
}
```

**404 Not Found** - Post doesn't exist
```json
{
  "error": "Blog post not found"
}
```

**500 Internal Server Error**
```json
{
  "error": "Failed to delete blog post"
}
```

#### Example Request (curl)

```bash
curl -X DELETE http://localhost:5001/api/posts/9fe2121e-6df7-4ccd-a8a5-dc147e774912 \
  -H "Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
```

---

## ⚠️ Error Handling

### Error Response Format

All errors follow a consistent format:

```json
{
  "error": "Human-readable error message"
}
```

### Common Error Scenarios

#### Authentication Errors

**Missing Token:**
```http
GET /api/posts/my/posts
# No Authorization header

Response: 401 Unauthorized
{
  "error": "Authentication required"
}
```

**Invalid Token:**
```http
GET /api/posts/my/posts
Authorization: Bearer invalid-token

Response: 401 Unauthorized
{
  "error": "Invalid token."
}
```

**Expired Token:**
```http
GET /api/posts/my/posts
Authorization: Bearer expired-jwt-token

Response: 401 Unauthorized
{
  "error": "Token expired."
}
```

#### Validation Errors

**Missing Required Fields:**
```http
POST /api/auth/register
{
  "email": "user@example.com"
  # Missing password and name
}

Response: 400 Bad Request
{
  "error": "Email, password, and name are required"
}
```

**Invalid Email Format:**
```http
POST /api/auth/register
{
  "email": "invalid-email",
  "password": "password123",
  "name": "John Doe"
}

Response: 400 Bad Request
{
  "error": "Invalid email format"
}
```

#### Authorization Errors

**Editing Another User's Post:**
```http
PUT /api/posts/other-user-post-id
Authorization: Bearer your-valid-token

Response: 403 Forbidden
{
  "error": "You can only update your own posts"
}
```

---

## 📊 Status Codes

| Code | Description | When Used |
|------|-------------|-----------|
| 200 | OK | Successful GET, PUT, DELETE requests |
| 201 | Created | Successful POST request (resource created) |
| 400 | Bad Request | Invalid input, missing required fields |
| 401 | Unauthorized | Missing or invalid authentication token |
| 403 | Forbidden | Valid token but insufficient permissions |
| 404 | Not Found | Resource doesn't exist |
| 500 | Internal Server Error | Server-side error |

---

## 🚦 Rate Limiting

**Current Status:** Not implemented (Phase 1)  
**Planned:** Phase 4

**Planned Limits:**
- Auth endpoints: 5 requests per minute per IP
- Blog endpoints: 100 requests per minute per user
- Public endpoints: 100 requests per minute per IP

---

## 📝 API Workflow Examples

### Complete User Journey

#### 1. Register New User

```bash
curl -X POST http://localhost:5001/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "jane@example.com",
    "password": "securepass123",
    "name": "Jane Smith"
  }'

# Save the token from response
TOKEN="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
```

#### 2. Create First Blog Post

```bash
curl -X POST http://localhost:5001/api/posts \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "title": "My First Post",
    "content": "Hello world! This is my first blog post.",
    "published": true
  }'

# Save the post ID from response
POST_ID="9fe2121e-6df7-4ccd-a8a5-dc147e774912"
```

#### 3. View All Posts

```bash
curl http://localhost:5001/api/posts
```

#### 4. Edit Your Post

```bash
curl -X PUT http://localhost:5001/api/posts/$POST_ID \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "title": "My Updated First Post",
    "content": "I updated my first blog post!"
  }'
```

#### 5. View Your Posts

```bash
curl http://localhost:5001/api/posts/my/posts \
  -H "Authorization: Bearer $TOKEN"
```

#### 6. Delete Your Post

```bash
curl -X DELETE http://localhost:5001/api/posts/$POST_ID \
  -H "Authorization: Bearer $TOKEN"
```

---

## 🔧 Testing Tips

### Using curl

**Save token to environment variable:**
```bash
# Login and extract token
TOKEN=$(curl -s -X POST http://localhost:5001/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"user@example.com","password":"password"}' | \
  jq -r '.token')

# Use token in subsequent requests
curl http://localhost:5001/api/posts/my/posts \
  -H "Authorization: Bearer $TOKEN"
```

**Pretty print JSON responses:**
```bash
curl http://localhost:5001/api/posts | jq '.'
```

### Using Postman

1. **Import Collection:** Create new collection with all endpoints
2. **Set Environment Variable:**
   - Variable: `base_url`
   - Value: `http://localhost:5001/api`
3. **Set Auth Token:**
   - Login request → Tests tab → Add:
   ```javascript
   pm.environment.set("token", pm.response.json().token);
   ```
4. **Use Token in Requests:**
   - Authorization tab → Bearer Token → `{{token}}`

### Using JavaScript (Axios)

```javascript
const axios = require('axios');

const API_URL = 'http://localhost:5001/api';

// Login
const login = async () => {
  const response = await axios.post(`${API_URL}/auth/login`, {
    email: 'user@example.com',
    password: 'password123'
  });
  return response.data.token;
};

// Create post
const createPost = async (token) => {
  const response = await axios.post(
    `${API_URL}/posts`,
    {
      title: 'New Post',
      content: 'Post content',
      published: true
    },
    {
      headers: {
        Authorization: `Bearer ${token}`
      }
    }
  );
  return response.data.post;
};

// Usage
(async () => {
  const token = await login();
  const post = await createPost(token);
  console.log('Created post:', post);
})();
```

---

## 🔮 Future API Enhancements (Phase 2+)

**Planned Features:**

- [ ] Pagination for post listings
- [ ] Search and filtering
- [ ] Comments endpoints
- [ ] User profile endpoints
- [ ] Image upload endpoints
- [ ] Categories and tags
- [ ] Post analytics
- [ ] Rate limiting
- [ ] API versioning (/api/v1, /api/v2)

---

## 📞 API Support

**Issues:** Check GitHub issues or create new issue  
**Documentation Updates:** Submit PR with changes to this file  
**Questions:** Contact development team

---

**API Version:** 1.0  
**Last Updated:** November 18, 2025  
**Status:** Phase 1 Complete - Production Ready
