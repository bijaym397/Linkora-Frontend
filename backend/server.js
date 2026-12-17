const express = require('express');
const cors = require('cors');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { v4: uuidv4 } = require('uuid');

const app = express();
const PORT = process.env.PORT || 3000;
const JWT_SECRET = 'linkora_jwt_secret_key_change_in_prod';
const JWT_REFRESH_SECRET = 'linkora_jwt_refresh_secret_key_change_in_prod';

app.use(cors());
app.use(express.json());

// In-memory data stores
const users = []; // { id, email, passwordHash, name, phone, createdAt }
const refreshTokens = new Set(); // store valid refresh tokens
const items = []; // { id, userId, title, description, category, status, price, location, createdAt, updatedAt }

// Middleware: Authenticate Token
const authenticateToken = (req, res, next) => {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1];
  if (!token) return res.status(401).json({ error: 'Access token required' });

  jwt.verify(token, JWT_SECRET, (err, user) => {
    if (err) return res.status(403).json({ error: 'Invalid or expired access token' });
    req.user = user;
    next();
  });
};

// 1. Health Check
app.get('/health', (req, res) => {
  res.status(200).json({ status: 'UP', timestamp: new Date().toISOString() });
});

// 2. Auth: Register
app.post('/api/v1/auth/register', async (req, res) => {
  try {
    const { email, password, name, phone } = req.body;
    if (!email || !password || !name) {
      return res.status(400).json({ error: 'Email, password, and name are required' });
    }

    const existingUser = users.find(u => u.email === email);
    if (existingUser) {
      return res.status(409).json({ error: 'Email already registered' });
    }

    const passwordHash = await bcrypt.hash(password, 10);
    const newUser = {
      id: uuidv4(),
      email,
      passwordHash,
      name,
      phone: phone || '',
      createdAt: new Date().toISOString()
    };

    users.push(newUser);

    const accessToken = jwt.sign({ id: newUser.id, email: newUser.email }, JWT_SECRET, { expiresIn: '15m' });
    const refreshToken = jwt.sign({ id: newUser.id, email: newUser.email }, JWT_REFRESH_SECRET, { expiresIn: '7d' });
    refreshTokens.add(refreshToken);

    res.status(201).json({
      message: 'User registered successfully',
      accessToken,
      refreshToken,
      user: { id: newUser.id, email: newUser.email, name: newUser.name, phone: newUser.phone }
    });
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

// 3. Auth: Login
app.post('/api/v1/auth/login', async (req, res) => {
  try {
    const { email, password } = req.body;
    const user = users.find(u => u.email === email);
    if (!user || !(await bcrypt.compare(password, user.passwordHash))) {
      return res.status(401).json({ error: 'Invalid email or password' });
    }

    const accessToken = jwt.sign({ id: user.id, email: user.email }, JWT_SECRET, { expiresIn: '15m' });
    const refreshToken = jwt.sign({ id: user.id, email: user.email }, JWT_REFRESH_SECRET, { expiresIn: '7d' });
    refreshTokens.add(refreshToken);

    res.status(200).json({
      accessToken,
      refreshToken,
      user: { id: user.id, email: user.email, name: user.name, phone: user.phone }
    });
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

// 4. Auth: Refresh Token
app.post('/api/v1/auth/refresh', (req, res) => {
  const { refreshToken } = req.body;
  if (!refreshToken) return res.status(400).json({ error: 'Refresh token required' });
  if (!refreshTokens.has(refreshToken)) return res.status(403).json({ error: 'Invalid refresh token' });

  jwt.verify(refreshToken, JWT_REFRESH_SECRET, (err, user) => {
    if (err) return res.status(403).json({ error: 'Expired or invalid refresh token' });
    const accessToken = jwt.sign({ id: user.id, email: user.email }, JWT_SECRET, { expiresIn: '15m' });
    res.status(200).json({ accessToken });
  });
});

// 5. Auth: Logout
app.post('/api/v1/auth/logout', (req, res) => {
  const { refreshToken } = req.body;
  if (refreshToken) {
    refreshTokens.delete(refreshToken);
  }
  res.status(200).json({ message: 'Logged out successfully' });
});

// 6. Profile: Get Me
app.get('/api/v1/profile/me', authenticateToken, (req, res) => {
  const user = users.find(u => u.id === req.user.id);
  if (!user) return res.status(404).json({ error: 'User not found' });
  res.status(200).json({ id: user.id, email: user.email, name: user.name, phone: user.phone, createdAt: user.createdAt });
});

// 7. Profile: Update Me
app.put('/api/v1/profile/me', authenticateToken, (req, res) => {
  const user = users.find(u => u.id === req.user.id);
  if (!user) return res.status(404).json({ error: 'User not found' });

  const { name, phone } = req.body;
  if (name) user.name = name;
  if (phone !== undefined) user.phone = phone;

  res.status(200).json({ message: 'Profile updated successfully', user: { id: user.id, email: user.email, name: user.name, phone: user.phone } });
});

// 8. Profile: Update Password
app.put('/api/v1/profile/me/password', authenticateToken, async (req, res) => {
  try {
    const { currentPassword, newPassword } = req.body;
    const user = users.find(u => u.id === req.user.id);
    if (!user) return res.status(404).json({ error: 'User not found' });

    const isMatch = await bcrypt.compare(currentPassword, user.passwordHash);
    if (!isMatch) return res.status(400).json({ error: 'Current password is incorrect' });

    user.passwordHash = await bcrypt.hash(newPassword, 10);
    res.status(200).json({ message: 'Password updated successfully' });
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

// 9. Items: Get All (with filters: page, limit, q, category, status, sort)
app.get('/api/v1/items', (req, res) => {
  let { page = 1, limit = 10, q, category, status, sort = 'createdAt:desc' } = req.query;
  page = parseInt(page);
  limit = parseInt(limit);

  let results = [...items];

  if (category) {
    results = results.filter(item => item.category.toLowerCase() === category.toLowerCase());
  }
  if (status) {
    results = results.filter(item => item.status.toLowerCase() === status.toLowerCase());
  }
  if (q) {
    const query = q.toLowerCase();
    results = results.filter(item =>
      item.title.toLowerCase().includes(query) || item.description.toLowerCase().includes(query)
    );
  }

  // Sorting
  const [sortField, sortOrder] = sort.split(':');
  results.sort((a, b) => {
    let valA = a[sortField] || '';
    let valB = b[sortField] || '';
    if (valA < valB) return sortOrder === 'asc' ? -1 : 1;
    if (valA > valB) return sortOrder === 'asc' ? 1 : -1;
    return 0;
  });

  const total = results.length;
  const startIndex = (page - 1) * limit;
  const paginatedItems = results.slice(startIndex, startIndex + limit);

  res.status(200).json({
    page,
    limit,
    total,
    totalPages: Math.ceil(total / limit),
    items: paginatedItems
  });
});

// 10. Items: Get By ID
app.get('/api/v1/items/:id', (req, res) => {
  const item = items.find(i => i.id === req.params.id);
  if (!item) return res.status(404).json({ error: 'Item not found' });
  res.status(200).json(item);
});

// 11. Items: Create
app.post('/api/v1/items', authenticateToken, (req, res) => {
  const { title, description, category, price, location, status = 'active' } = req.body;
  if (!title || !category) {
    return res.status(400).json({ error: 'Title and category are required' });
  }

  const newItem = {
    id: uuidv4(),
    userId: req.user.id,
    title,
    description: description || '',
    category,
    status,
    price: price || 0,
    location: location || {},
    createdAt: new Date().toISOString(),
    updatedAt: new Date().toISOString()
  };

  items.push(newItem);
  res.status(201).json({ message: 'Item created successfully', item: newItem });
});

// 12. Items: Update (Owner only)
app.put('/api/v1/items/:id', authenticateToken, (req, res) => {
  const item = items.find(i => i.id === req.params.id);
  if (!item) return res.status(404).json({ error: 'Item not found' });
  if (item.userId !== req.user.id) return res.status(403).json({ error: 'Forbidden: You are not the owner of this item' });

  const { title, description, category, price, location, status } = req.body;
  if (title) item.title = title;
  if (description !== undefined) item.description = description;
  if (category) item.category = category;
  if (price !== undefined) item.price = price;
  if (location) item.location = location;
  if (status) item.status = status;
  item.updatedAt = new Date().toISOString();

  res.status(200).json({ message: 'Item updated successfully', item });
});

// 13. Items: Delete (Owner only)
app.delete('/api/v1/items/:id', authenticateToken, (req, res) => {
  const index = items.findIndex(i => i.id === req.params.id);
  if (index === -1) return res.status(404).json({ error: 'Item not found' });
  if (items[index].userId !== req.user.id) return res.status(403).json({ error: 'Forbidden: You are not the owner of this item' });

  items.splice(index, 1);
  res.status(200).json({ message: 'Item deleted successfully' });
});

app.listen(PORT, () => {
  console.log(`Linkora backend API server running on port ${PORT}`);
});
