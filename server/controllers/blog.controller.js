const { PrismaClient } = require('@prisma/client');

const prisma = new PrismaClient();

/**
 * Create a new blog post
 * POST /api/posts
 */
const createPost = async (req, res) => {
  try {
    const { title, content, published } = req.body;
    const authorId = req.user.id;

    // Validate required fields
    if (!title || !content) {
      return res.status(400).json({
        error: 'Title and content are required'
      });
    }

    // Create blog post
    const post = await prisma.blogPost.create({
      data: {
        title,
        content,
        published: published || false,
        authorId
      },
      include: {
        author: {
          select: {
            id: true,
            name: true,
            email: true
          }
        }
      }
    });

    res.status(201).json({
      message: 'Blog post created successfully',
      post
    });

  } catch (error) {
    console.error('Create post error:', error);
    res.status(500).json({
      error: 'Error creating blog post. Please try again.'
    });
  }
};

/**
 * Get all published blog posts
 * GET /api/posts
 */
const getAllPosts = async (req, res) => {
  try {
    const posts = await prisma.blogPost.findMany({
      where: {
        published: true
      },
      include: {
        author: {
          select: {
            id: true,
            name: true,
            email: true
          }
        }
      },
      orderBy: {
        createdAt: 'desc'
      }
    });

    res.json({
      count: posts.length,
      posts
    });

  } catch (error) {
    console.error('Get all posts error:', error);
    res.status(500).json({
      error: 'Error fetching blog posts. Please try again.'
    });
  }
};

/**
 * Get a single blog post by ID
 * GET /api/posts/:id
 */
const getPostById = async (req, res) => {
  try {
    const { id } = req.params;

    const post = await prisma.blogPost.findUnique({
      where: { id },
      include: {
        author: {
          select: {
            id: true,
            name: true,
            email: true
          }
        }
      }
    });

    if (!post) {
      return res.status(404).json({
        error: 'Blog post not found'
      });
    }

    // Only show published posts to non-authors
    if (!post.published && (!req.user || req.user.id !== post.authorId)) {
      return res.status(404).json({
        error: 'Blog post not found'
      });
    }

    res.json({ post });

  } catch (error) {
    console.error('Get post by ID error:', error);
    res.status(500).json({
      error: 'Error fetching blog post. Please try again.'
    });
  }
};

/**
 * Get all posts by the authenticated user
 * GET /api/posts/my/posts
 */
const getMyPosts = async (req, res) => {
  try {
    const authorId = req.user.id;

    const posts = await prisma.blogPost.findMany({
      where: {
        authorId
      },
      include: {
        author: {
          select: {
            id: true,
            name: true,
            email: true
          }
        }
      },
      orderBy: {
        createdAt: 'desc'
      }
    });

    res.json({
      count: posts.length,
      posts
    });

  } catch (error) {
    console.error('Get my posts error:', error);
    res.status(500).json({
      error: 'Error fetching your blog posts. Please try again.'
    });
  }
};

/**
 * Update a blog post
 * PUT /api/posts/:id
 */
const updatePost = async (req, res) => {
  try {
    const { id } = req.params;
    const { title, content, published } = req.body;
    const userId = req.user.id;

    // Check if post exists
    const existingPost = await prisma.blogPost.findUnique({
      where: { id }
    });

    if (!existingPost) {
      return res.status(404).json({
        error: 'Blog post not found'
      });
    }

    // Check if user is the author
    if (existingPost.authorId !== userId) {
      return res.status(403).json({
        error: 'You are not authorized to update this post'
      });
    }

    // Update post
    const updatedPost = await prisma.blogPost.update({
      where: { id },
      data: {
        ...(title && { title }),
        ...(content && { content }),
        ...(published !== undefined && { published })
      },
      include: {
        author: {
          select: {
            id: true,
            name: true,
            email: true
          }
        }
      }
    });

    res.json({
      message: 'Blog post updated successfully',
      post: updatedPost
    });

  } catch (error) {
    console.error('Update post error:', error);
    res.status(500).json({
      error: 'Error updating blog post. Please try again.'
    });
  }
};

/**
 * Delete a blog post
 * DELETE /api/posts/:id
 */
const deletePost = async (req, res) => {
  try {
    const { id } = req.params;
    const userId = req.user.id;

    // Check if post exists
    const existingPost = await prisma.blogPost.findUnique({
      where: { id }
    });

    if (!existingPost) {
      return res.status(404).json({
        error: 'Blog post not found'
      });
    }

    // Check if user is the author
    if (existingPost.authorId !== userId) {
      return res.status(403).json({
        error: 'You are not authorized to delete this post'
      });
    }

    // Delete post
    await prisma.blogPost.delete({
      where: { id }
    });

    res.json({
      message: 'Blog post deleted successfully'
    });

  } catch (error) {
    console.error('Delete post error:', error);
    res.status(500).json({
      error: 'Error deleting blog post. Please try again.'
    });
  }
};

module.exports = {
  createPost,
  getAllPosts,
  getPostById,
  getMyPosts,
  updatePost,
  deletePost
};
