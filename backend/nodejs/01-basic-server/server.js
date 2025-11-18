// backend/nodejs/01-basic-server/server.js
const express = require('express');
const { capitalize } = require('@devx/ts-utils');
const app = express();
const port = 3000;

app.get('/', (req, res) => {
  const message = 'hello from node.js basic server!';
  res.send(capitalize(message));
});

app.listen(port, () => {
  console.log(`Basic server listening at http://localhost:${port}`);
});
