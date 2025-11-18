// backend/nodejs/02-postgres-api/server.js
const express = require('express');
const { Pool } = require('pg');
const app = express();
const port = 3001; // Different port for this example

app.use(express.json());

const pool = new Pool({
  user: process.env.DB_USER || 'devuser',
  host: process.env.DB_HOST || 'postgresql', // Service name in docker-compose
  database: process.env.DB_NAME || 'devdb',
  password: process.env.DB_PASSWORD || 'devpassword',
  port: process.env.DB_PORT || 5432,
});

// Test database connection
pool.query('SELECT NOW()', (err, res) => {
  if (err) {
    console.error('Error connecting to PostgreSQL:', err);
  } else {
    console.log('Connected to PostgreSQL at:', res.rows[0].now);
  }
});

// Routes
app.get('/', (req, res) => {
  res.send('Hello from Node.js PostgreSQL API!');
});

app.get('/users', async (req, res) => {
  try {
    const result = await pool.query('SELECT * FROM users');
    res.json(result.rows);
  } catch (err) {
    console.error(err);
    res.status(500).send('Error fetching users');
  }
});

app.post('/users', async (req, res) => {
  const { name, email } = req.body;
  try {
    const result = await pool.query(
      'INSERT INTO users (name, email) VALUES ($1, $2) RETURNING *',
      [name, email]
    );
    res.status(201).json(result.rows[0]);
  } catch (err) {
    console.error(err);
    res.status(500).send('Error creating user');
  }
});

app.listen(port, () => {
  console.log(`PostgreSQL API server listening at http://localhost:${port}`);
});

// Initialize database schema (run once)
async function initDb() {
  try {
    await pool.query(`
      CREATE TABLE IF NOT EXISTS users (
        id SERIAL PRIMARY KEY,
        name VARCHAR(100) NOT NULL,
        email VARCHAR(100) UNIQUE NOT NULL
      );
    `);
    console.log('Database schema initialized.');
  } catch (err) {
    console.error('Error initializing database schema:', err);
  }
}
initDb();
