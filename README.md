# DreamBigTechnologies.com 
# (CLAUDE cli co-pilot build - Blog Application)

A modern full-stack blog application built for DreamBigTechnologies.com, featuring a React frontend and Node.js/Express backend with Prisma ORM.

## Project Structure

```
dreambig-blog-app/
├── client/                 # React frontend application
│   ├── public/            # Static assets
│   └── src/
│       ├── components/    # Reusable React components
│       ├── pages/         # Page components
│       ├── contexts/      # React context providers
│       ├── services/      # API service functions
│       ├── styles/        # CSS/styling files
│       └── utils/         # Utility functions
│
└── server/                # Node.js/Express backend
    ├── routes/           # API route definitions
    ├── controllers/      # Route controllers
    ├── middleware/       # Custom middleware
    ├── config/          # Configuration files
    └── prisma/          # Prisma schema and migrations
```

## Tech Stack

### Frontend
- React 18
- Vite (build tool)
- React Router (navigation)
- Context API (state management)

### Backend
- Node.js
- Express.js
- Prisma ORM
- PostgreSQL (database)

## Getting Started

### Prerequisites
- Node.js (v18 or higher)
- npm or yarn
- PostgreSQL database

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd dreambig-blog-app
```

2. Install client dependencies:
```bash
cd client
npm install
```

3. Install server dependencies:
```bash
cd ../server
npm install
```

4. Set up environment variables:
```bash
# In the server directory
cp .env.example .env
# Edit .env with your database credentials
```

5. Run database migrations:
```bash
cd server
npx prisma migrate dev
```

### Running the Application

#### Development Mode

Start the backend server:
```bash
cd server
npm run dev
```

Start the frontend development server:
```bash
cd client
npm run dev
```

The frontend will be available at `http://localhost:5173`
The backend API will be available at `http://localhost:5000`

#### Production Mode

Build the frontend:
```bash
cd client
npm run build
```

Start the backend server:
```bash
cd server
npm start
```

## Features

- User authentication and authorization
- Create, read, update, and delete blog posts
- Comment system
- User profiles
- Rich text editor for blog posts
- Responsive design
- SEO optimization

## API Endpoints

API documentation coming soon...

## Contributing

Please read CONTRIBUTING.md for details on our code of conduct and the process for submitting pull requests.

## License

This project is licensed under the ISC License.

## Contact

DreamBigTechnologies.com - Your trusted technology partner
