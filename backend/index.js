const express = require('express');
const cors = require('cors');
const app = express();
const port = 3001;

app.use(cors());
app.use(express.json());

app.get('/', (req, res) => {
    res.json({ message: 'Hello from Backend!' });
});

app.get('/api/data', (req, res) => {
    res.json({ data: ['Item 1', 'Item 2', 'Item 3'] });
});

app.listen(port, () => {
    console.log(`Backend running on port ${port}`);
});
