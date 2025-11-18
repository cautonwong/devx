// backend/nodejs/03-full-api/server.js
const express = require('express');
const app = express();
const port = 3002; // Another different port

app.use(express.json());

let products = [
  { id: 1, name: 'Laptop', price: 1200, description: 'Powerful laptop' },
  { id: 2, name: 'Mouse', price: 25, description: 'Wireless mouse' },
  { id: 3, name: 'Keyboard', price: 75, description: 'Mechanical keyboard' },
];

// Routes
app.get('/', (req, res) => {
  res.send('Hello from Node.js Full API!');
});

// Get all products
app.get('/products', (req, res) => {
  res.json(products);
});

// Get product by ID
app.get('/products/:id', (req, res) => {
  const id = parseInt(req.params.id);
  const product = products.find(p => p.id === id);
  if (product) {
    res.json(product);
  } else {
    res.status(404).send('Product not found');
  }
});

// Add a new product
app.post('/products', (req, res) => {
  const newProduct = {
    id: products.length > 0 ? Math.max(...products.map(p => p.id)) + 1 : 1,
    name: req.body.name,
    price: req.body.price,
    description: req.body.description,
  };
  products.push(newProduct);
  res.status(201).json(newProduct);
});

// Update a product
app.put('/products/:id', (req, res) => {
  const id = parseInt(req.params.id);
  const index = products.findIndex(p => p.id === id);
  if (index !== -1) {
    products[index] = { ...products[index], ...req.body, id: id };
    res.json(products[index]);
  } else {
    res.status(404).send('Product not found');
  }
});

// Delete a product
app.delete('/products/:id', (req, res) => {
  const id = parseInt(req.params.id);
  const initialLength = products.length;
  products = products.filter(p => p.id !== id);
  if (products.length < initialLength) {
    res.status(204).send(); // No Content
  } else {
    res.status(404).send('Product not found');
  }
});

app.listen(port, () => {
  console.log(`Full API server listening at http://localhost:${port}`);
});
