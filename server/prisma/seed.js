// Database Seed Script
// Run with: npm run seed
// Creates initial admin user and sample blog posts

const { PrismaClient } = require('@prisma/client');
const bcrypt = require('bcryptjs');

const prisma = new PrismaClient();

async function main() {
  console.log('🌱 Starting database seed...\n');

  // Create Admin User
  console.log('👤 Creating admin user...');
  const adminPassword = await bcrypt.hash('AdminPass123!', 10);
  
  const admin = await prisma.user.upsert({
    where: { email: 'admin@dreambigtechnologies.com' },
    update: {},
    create: {
      email: 'admin@dreambigtechnologies.com',
      password: adminPassword,
      name: 'Admin User',
    },
  });
  console.log(`✅ Admin created: ${admin.email}`);

  // Create Sample User
  console.log('\n👤 Creating sample user...');
  const userPassword = await bcrypt.hash('User123!', 10);
  
  const user = await prisma.user.upsert({
    where: { email: 'john@example.com' },
    update: {},
    create: {
      email: 'john@example.com',
      password: userPassword,
      name: 'John Smith',
    },
  });
  console.log(`✅ User created: ${user.email}`);

  // Create Sample Blog Posts
  console.log('\n📝 Creating sample blog posts...');
  
  const posts = [
    {
      title: 'Welcome to DreamBigTechnologies',
      content: `# Welcome to DreamBigTechnologies

We're excited to launch our new blog platform! This is a space where we'll share insights about technology, innovation, and building great products.

## What to Expect

- Technical tutorials and guides
- Product development insights
- Industry analysis and trends
- Team updates and milestones

Stay tuned for more content!`,
      published: true,
      authorId: admin.id,
    },
    {
      title: 'Building Modern Web Applications',
      content: `# Building Modern Web Applications

In this post, we'll explore the key principles of building scalable, maintainable web applications in 2025.

## Key Technologies

- **React 18**: For building interactive user interfaces
- **Node.js**: For scalable backend services
- **PostgreSQL**: For reliable data storage
- **Prisma**: For type-safe database access

## Best Practices

1. Start with a solid architecture
2. Write tests early and often
3. Focus on user experience
4. Optimize for performance
5. Document everything

More detailed tutorials coming soon!`,
      published: true,
      authorId: admin.id,
    },
    {
      title: 'The Future of AI and Development',
      content: `# The Future of AI and Development

AI is transforming how we build software. Here's what we're seeing:

## Trends

- **AI-Assisted Coding**: Tools like Claude Code are changing the development workflow
- **Automated Testing**: AI-powered test generation and bug detection
- **Natural Language Interfaces**: Building applications through conversation
- **Code Review Automation**: AI assistants helping maintain code quality

## What This Means

The role of developers is evolving. We're becoming more like architects and problem solvers, with AI handling the repetitive tasks.

What are your thoughts on AI in development? Let us know!`,
      published: true,
      authorId: user.id,
    },
    {
      title: 'Draft: Upcoming Features',
      content: `# Upcoming Features

This is a draft post about features we're planning to add:

- Comments system
- Image uploads
- Rich text editor
- User profiles
- Dark mode
- Search functionality

Still working on the details...`,
      published: false,
      authorId: admin.id,
    },
  ];

  for (const postData of posts) {
    const post = await prisma.blogPost.create({
      data: postData,
    });
    console.log(`✅ Post created: "${post.title}" (${post.published ? 'Published' : 'Draft'})`);
  }

  // Summary
  console.log('\n📊 Seed Summary:');
  console.log('================');
  const userCount = await prisma.user.count();
  const postCount = await prisma.blogPost.count();
  const publishedCount = await prisma.blogPost.count({ where: { published: true } });
  
  console.log(`Users: ${userCount}`);
  console.log(`Total Posts: ${postCount}`);
  console.log(`Published Posts: ${publishedCount}`);
  console.log(`Draft Posts: ${postCount - publishedCount}`);

  console.log('\n✅ Database seed completed successfully!');
  console.log('\n📧 Login Credentials:');
  console.log('Admin: admin@dreambigtechnologies.com / AdminPass123!');
  console.log('User: john@example.com / User123!');
}

main()
  .catch((e) => {
    console.error('❌ Seeding failed:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
