const express = require('express');
const {
  createPost,
  getAllPosts,
  getPostById,
  getMyPosts,
  updatePost,
  deletePost
} = require('../controllers/blog.controller');
const { verifyToken, optionalAuth } = require('../middleware/auth.middleware');

const router = express.Router();

/**
 * @route   GET /api/posts
 * @desc    Get all published blog posts
 * @access  Public
 */
router.get('/', getAllPosts);

/**
 * @route   GET /api/posts/my/posts
 * @desc    Get all posts by the authenticated user
 * @access  Private
 */
router.get('/my/posts', verifyToken, getMyPosts);

/**
 * @route   GET /api/posts/:id
 * @desc    Get a single blog post by ID
 * @access  Public (but with optional auth to show unpublished posts to author)
 */
router.get('/:id', optionalAuth, getPostById);

/**
 * @route   POST /api/posts
 * @desc    Create a new blog post
 * @access  Private
 */
router.post('/', verifyToken, createPost);

/**
 * @route   PUT /api/posts/:id
 * @desc    Update a blog post
 * @access  Private
 */
router.put('/:id', verifyToken, updatePost);

/**
 * @route   DELETE /api/posts/:id
 * @desc    Delete a blog post
 * @access  Private
 */
router.delete('/:id', verifyToken, deletePost);

module.exports = router;
