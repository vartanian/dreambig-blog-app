#!/bin/bash
# API Testing Script
# Tests all API endpoints to ensure they're working correctly

set -e

API_URL="http://localhost:5001/api"
TEST_EMAIL="test_$(date +%s)@example.com"
TEST_PASSWORD="TestPass123!"
TEST_NAME="Test User"
TOKEN=""
POST_ID=""

# Color codes
GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}🧪 DreamBigTechnologies.com - API Test Suite${NC}"
echo "=============================================="
echo ""

TESTS_RUN=0
TESTS_PASSED=0
TESTS_FAILED=0

# Test function
test_endpoint() {
    TESTS_RUN=$((TESTS_RUN + 1))
    echo -n "Test $TESTS_RUN: $1... "
}

test_pass() {
    TESTS_PASSED=$((TESTS_PASSED + 1))
    echo -e "${GREEN}✅ PASS${NC}"
}

test_fail() {
    TESTS_FAILED=$((TESTS_FAILED + 1))
    echo -e "${RED}❌ FAIL${NC}"
    echo "  Error: $1"
}

# 1. Test Health Endpoint
test_endpoint "Health check endpoint"
RESPONSE=$(curl -s $API_URL)
if [[ $RESPONSE == *"Welcome"* ]]; then
    test_pass
else
    test_fail "Health endpoint not responding"
    exit 1
fi

# 2. Test Register
test_endpoint "User registration"
RESPONSE=$(curl -s -X POST $API_URL/auth/register \
    -H "Content-Type: application/json" \
    -d "{\"email\":\"$TEST_EMAIL\",\"password\":\"$TEST_PASSWORD\",\"name\":\"$TEST_NAME\"}")

if [[ $RESPONSE == *"token"* ]]; then
    TOKEN=$(echo $RESPONSE | grep -o '"token":"[^"]*' | sed 's/"token":"//')
    test_pass
else
    test_fail "Registration failed: $RESPONSE"
    exit 1
fi

# 3. Test Login
test_endpoint "User login"
RESPONSE=$(curl -s -X POST $API_URL/auth/login \
    -H "Content-Type: application/json" \
    -d "{\"email\":\"$TEST_EMAIL\",\"password\":\"$TEST_PASSWORD\"}")

if [[ $RESPONSE == *"token"* ]]; then
    TOKEN=$(echo $RESPONSE | grep -o '"token":"[^"]*' | sed 's/"token":"//')
    test_pass
else
    test_fail "Login failed: $RESPONSE"
fi

# 4. Test Invalid Login
test_endpoint "Invalid login (should fail)"
RESPONSE=$(curl -s -X POST $API_URL/auth/login \
    -H "Content-Type: application/json" \
    -d "{\"email\":\"$TEST_EMAIL\",\"password\":\"wrongpassword\"}")

if [[ $RESPONSE == *"error"* ]]; then
    test_pass
else
    test_fail "Should have failed with wrong password"
fi

# 5. Test Get All Posts
test_endpoint "Get all posts (public)"
RESPONSE=$(curl -s -X GET $API_URL/posts)

if [[ $RESPONSE == *"posts"* ]]; then
    test_pass
else
    test_fail "Failed to get posts: $RESPONSE"
fi

# 6. Test Create Post (Protected)
test_endpoint "Create blog post (authenticated)"
RESPONSE=$(curl -s -X POST $API_URL/posts \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $TOKEN" \
    -d '{"title":"Test Post","content":"This is a test post content","published":true}')

if [[ $RESPONSE == *"id"* ]]; then
    POST_ID=$(echo $RESPONSE | grep -o '"id":"[^"]*' | sed 's/"id":"//' | head -1)
    test_pass
else
    test_fail "Failed to create post: $RESPONSE"
fi

# 7. Test Create Post Without Auth
test_endpoint "Create post without auth (should fail)"
RESPONSE=$(curl -s -X POST $API_URL/posts \
    -H "Content-Type: application/json" \
    -d '{"title":"Test","content":"Test"}')

if [[ $RESPONSE == *"error"* ]] || [[ $RESPONSE == *"Authentication"* ]]; then
    test_pass
else
    test_fail "Should have failed without authentication"
fi

# 8. Test Get Single Post
if [ -n "$POST_ID" ]; then
    test_endpoint "Get single post by ID"
    RESPONSE=$(curl -s -X GET $API_URL/posts/$POST_ID)
    
    if [[ $RESPONSE == *"Test Post"* ]]; then
        test_pass
    else
        test_fail "Failed to get post: $RESPONSE"
    fi
fi

# 9. Test Get My Posts
test_endpoint "Get my posts (authenticated)"
RESPONSE=$(curl -s -X GET $API_URL/posts/my/posts \
    -H "Authorization: Bearer $TOKEN")

if [[ $RESPONSE == *"posts"* ]]; then
    test_pass
else
    test_fail "Failed to get my posts: $RESPONSE"
fi

# 10. Test Update Post
if [ -n "$POST_ID" ]; then
    test_endpoint "Update blog post"
    RESPONSE=$(curl -s -X PUT $API_URL/posts/$POST_ID \
        -H "Content-Type: application/json" \
        -H "Authorization: Bearer $TOKEN" \
        -d '{"title":"Updated Test Post","content":"Updated content"}')
    
    if [[ $RESPONSE == *"Updated Test Post"* ]]; then
        test_pass
    else
        test_fail "Failed to update post: $RESPONSE"
    fi
fi

# 11. Test Update Post Without Auth
if [ -n "$POST_ID" ]; then
    test_endpoint "Update post without auth (should fail)"
    RESPONSE=$(curl -s -X PUT $API_URL/posts/$POST_ID \
        -H "Content-Type: application/json" \
        -d '{"title":"Hacked"}')
    
    if [[ $RESPONSE == *"error"* ]] || [[ $RESPONSE == *"Authentication"* ]]; then
        test_pass
    else
        test_fail "Should have failed without authentication"
    fi
fi

# 12. Test Delete Post
if [ -n "$POST_ID" ]; then
    test_endpoint "Delete blog post"
    RESPONSE=$(curl -s -X DELETE $API_URL/posts/$POST_ID \
        -H "Authorization: Bearer $TOKEN")
    
    if [[ $RESPONSE == *"success"* ]] || [[ $RESPONSE == *"deleted"* ]]; then
        test_pass
    else
        test_fail "Failed to delete post: $RESPONSE"
    fi
fi

# 13. Test Get Deleted Post (should 404)
if [ -n "$POST_ID" ]; then
    test_endpoint "Get deleted post (should fail)"
    RESPONSE=$(curl -s -X GET $API_URL/posts/$POST_ID)
    
    if [[ $RESPONSE == *"not found"* ]] || [[ $RESPONSE == *"error"* ]]; then
        test_pass
    else
        test_fail "Deleted post should not be found"
    fi
fi

# Summary
echo ""
echo "=============================================="
echo "Test Results:"
echo "  Total:  $TESTS_RUN"
echo -e "  ${GREEN}Passed: $TESTS_PASSED${NC}"
echo -e "  ${RED}Failed: $TESTS_FAILED${NC}"
echo ""

if [ $TESTS_FAILED -eq 0 ]; then
    echo -e "${GREEN}✅ All tests passed!${NC}"
    exit 0
else
    echo -e "${RED}❌ Some tests failed!${NC}"
    exit 1
fi
