const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const multer = require('multer');
const fs = require('fs');
const { DatabaseSync } = require('node:sqlite');

const { JWT_SECRET, ADMIN_EMAIL, ADMIN_PASSWORD, PORT = 3000 } = process.env;
if (!JWT_SECRET) throw new Error('Set JWT_SECRET first');

const db = new DatabaseSync('bluewell.db');
db.exec(`
CREATE TABLE IF NOT EXISTS users(id INTEGER PRIMARY KEY, name TEXT, email TEXT UNIQUE, hash TEXT,
  role TEXT DEFAULT 'user', ver INTEGER DEFAULT 0, profile TEXT DEFAULT '{}',
  waterGoal INTEGER DEFAULT 2000, calorieGoal INTEGER DEFAULT 2000, stepGoal INTEGER DEFAULT 8000);
CREATE TABLE IF NOT EXISTS water(id INTEGER PRIMARY KEY, userId INTEGER, clientEntryId TEXT,
  amountMl INTEGER, loggedAt TEXT, UNIQUE(userId, clientEntryId));
CREATE TABLE IF NOT EXISTS meals(id INTEGER PRIMARY KEY, userId INTEGER, clientEntryId TEXT,
  mealName TEXT, type TEXT, caloriesKcal INTEGER, loggedAt TEXT, notes TEXT, photoId TEXT,
  UNIQUE(userId, clientEntryId));
CREATE TABLE IF NOT EXISTS places(id INTEGER PRIMARY KEY, name TEXT, category TEXT, detail TEXT, lat REAL, lng REAL);
`);
const one = (s, ...a) => db.prepare(s).get(...a);
const all = (s, ...a) => db.prepare(s).all(...a);
const run = (s, ...a) => db.prepare(s).run(...a);

if (ADMIN_EMAIL && ADMIN_PASSWORD && !one('SELECT 1 FROM users WHERE email=?', ADMIN_EMAIL.toLowerCase()))
  run("INSERT INTO users(name,email,hash,role) VALUES('Admin',?,?,'admin')",
    ADMIN_EMAIL.toLowerCase(), bcrypt.hashSync(ADMIN_PASSWORD, 10));

const app = express();
app.use(express.json());
app.use(express.static('public'));

const fail = (res, code, error) => res.status(code).json({ error });
const isInt = (n, min, max) => Number.isInteger(n) && n >= min && n <= max;
const text = (s, max = 100) => typeof s === 'string' && s.trim().length > 0 && s.length <= max;
const isTime = s => typeof s === 'string' && /^\d{4}-\d\d-\d\dT/.test(s) && !isNaN(Date.parse(s));
const session = u => ({
  token: jwt.sign({ id: u.id, ver: u.ver }, JWT_SECRET, { expiresIn: '7d' }),
  user: { id: u.id, name: u.name, email: u.email, role: u.role }
});

app.post('/auth/register', (req, res) => {
  const { name, email, password } = req.body || {};
  if (!text(name) || !text(email) || !/^\S+@\S+\.\S+$/.test(email) || !text(password, 72) || password.length < 8)
    return fail(res, 400, 'Name, valid email and 8+ character password required');
  const mail = email.toLowerCase();
  if (one('SELECT 1 FROM users WHERE email=?', mail)) return fail(res, 409, 'Email already registered');
  run('INSERT INTO users(name,email,hash) VALUES(?,?,?)', name.trim(), mail, bcrypt.hashSync(password, 10));
  res.status(201).json(session(one('SELECT * FROM users WHERE email=?', mail)));
});

app.post('/auth/login', (req, res) => {
  const { email, password } = req.body || {};
  const u = one('SELECT * FROM users WHERE email=?', String(email).toLowerCase());
  if (!u || !bcrypt.compareSync(String(password), u.hash)) return fail(res, 401, 'Wrong email or password');
  res.json(session(u));
});

const auth = (req, res, next) => {
  try {
    const p = jwt.verify((req.headers.authorization || '').replace('Bearer ', ''), JWT_SECRET);
    req.user = one('SELECT * FROM users WHERE id=?', p.id);
    if (!req.user || req.user.ver !== p.ver) throw new Error();
    next();
  } catch { fail(res, 401, 'Please log in again'); }
};
const admin = [auth, (req, res, next) => req.user.role === 'admin' ? next() : fail(res, 403, 'Admins only')];

app.post('/auth/logout', auth, (req, res) => {
  run('UPDATE users SET ver=ver+1 WHERE id=?', req.user.id);
  res.sendStatus(204);
});

const me = id => {
  const { hash, ver, profile, ...u } = one('SELECT * FROM users WHERE id=?', id);
  return { ...u, profile: JSON.parse(profile) };
};
app.get('/me', auth, (req, res) => res.json(me(req.user.id)));
app.patch('/me', auth, (req, res) => {
  const profile = JSON.parse(req.user.profile);
  for (const k of ['birthDate', 'height', 'weight', 'gender', 'activity', 'goal', 'notes'])
    if (req.body[k] !== undefined) profile[k] = req.body[k];
  const name = text(req.body.name) ? req.body.name.trim() : req.user.name;
  run('UPDATE users SET name=?, profile=? WHERE id=?', name, JSON.stringify(profile), req.user.id);
  res.json(me(req.user.id));
});
app.patch('/goals', auth, (req, res) => {
  const g = { ...req.user, ...req.body };
  if (!isInt(g.waterGoal, 1, 100000) || !isInt(g.calorieGoal, 1, 100000) || !isInt(g.stepGoal, 1, 1000000))
    return fail(res, 400, 'Invalid goals');
  run('UPDATE users SET waterGoal=?, calorieGoal=?, stepGoal=? WHERE id=?',
    g.waterGoal, g.calorieGoal, g.stepGoal, req.user.id);
  res.json(me(req.user.id));
});

// date = YYYY-MM-DD, matched against the local time the phone sent
const entries = (table, req) => all(
  `SELECT * FROM ${table} WHERE userId=? AND substr(loggedAt,1,10)=? ORDER BY loggedAt`,
  req.user.id, String(req.query.date));
app.get('/water', auth, (req, res) => res.json(entries('water', req)));
app.get('/meals', auth, (req, res) => res.json(entries('meals', req)));
app.get('/dashboard', auth, (req, res) => res.json({
  date: req.query.date,
  waterMl: entries('water', req).reduce((s, e) => s + e.amountMl, 0),
  calories: entries('meals', req).reduce((s, e) => s + e.caloriesKcal, 0),
  waterGoal: req.user.waterGoal, calorieGoal: req.user.calorieGoal, stepGoal: req.user.stepGoal
}));

const saved = (table, req) => one(`SELECT * FROM ${table} WHERE userId=? AND clientEntryId=?`,
  req.user.id, req.body.clientEntryId);
app.post('/water', auth, (req, res) => {
  const { clientEntryId, amountMl, loggedAt } = req.body;
  if (!text(clientEntryId) || !isInt(amountMl, 1, 10000) || !isTime(loggedAt)) return fail(res, 400, 'Invalid water entry');
  run('INSERT OR IGNORE INTO water(userId,clientEntryId,amountMl,loggedAt) VALUES(?,?,?,?)',
    req.user.id, clientEntryId, amountMl, loggedAt);
  res.status(201).json(saved('water', req));
});
app.post('/meals', auth, (req, res) => {
  const { clientEntryId, mealName, type, caloriesKcal, loggedAt, notes = '', photoId = null } = req.body;
  if (!text(clientEntryId) || !text(mealName) || !text(type) || !isInt(caloriesKcal, 0, 100000) || !isTime(loggedAt))
    return fail(res, 400, 'Invalid meal');
  run(`INSERT OR IGNORE INTO meals(userId,clientEntryId,mealName,type,caloriesKcal,loggedAt,notes,photoId)
    VALUES(?,?,?,?,?,?,?,?)`, req.user.id, clientEntryId, mealName, type, caloriesKcal, loggedAt,
    String(notes), photoId === null ? null : String(photoId));
  res.status(201).json(saved('meals', req));
});

fs.mkdirSync('uploads', { recursive: true });
const upload = multer({
  dest: 'uploads/', limits: { fileSize: 5e6 },
  fileFilter: (req, file, cb) => cb(null, ['image/jpeg', 'image/png'].includes(file.mimetype))
});
app.post('/meal-photos', auth, upload.single('photo'), (req, res) =>
  req.file ? res.status(201).json({ photoId: req.file.filename }) : fail(res, 400, 'JPEG or PNG required'));

const km = (a, b, c, d) => {
  const r = x => x * Math.PI / 180;
  const h = Math.sin(r(c - a) / 2) ** 2 + Math.cos(r(a)) * Math.cos(r(c)) * Math.sin(r(d - b) / 2) ** 2;
  return 12742 * Math.asin(Math.sqrt(h));
};
app.get('/places', auth, (req, res) => {
  const lat = Number(req.query.lat), lng = Number(req.query.lng);
  if (!req.query.lat || !req.query.lng || !isFinite(lat) || !isFinite(lng)) return fail(res, 400, 'lat and lng required');
  res.json(all('SELECT * FROM places')
    .filter(p => !req.query.category || p.category === req.query.category)
    .map(p => ({ ...p, distanceKm: +km(lat, lng, p.lat, p.lng).toFixed(2) }))
    .sort((a, b) => a.distanceKm - b.distanceKm));
});

// Web Admin: accounts and facilities only, never health records
app.get('/admin/users', admin, (req, res) => res.json(all('SELECT id,name,email,role FROM users')));
app.get('/admin/places', admin, (req, res) => res.json(all('SELECT * FROM places')));
app.post('/admin/places', admin, (req, res) => {
  const { name, category, detail = '', lat, lng } = req.body;
  if (!text(name) || !text(category) || !isInt(Math.trunc(lat), -90, 90) || !isInt(Math.trunc(lng), -180, 180)
      || typeof lat !== 'number' || typeof lng !== 'number') return fail(res, 400, 'Check the place details');
  run('INSERT INTO places(name,category,detail,lat,lng) VALUES(?,?,?,?,?)', name, category, String(detail), lat, lng);
  res.sendStatus(201);
});
app.delete('/admin/places/:id', admin, (req, res) => {
  run('DELETE FROM places WHERE id=?', Number(req.params.id));
  res.sendStatus(204);
});

app.use((err, req, res, next) => fail(res, err.status || (err.code === 'LIMIT_FILE_SIZE' ? 413 : 500), 'Request failed'));
app.listen(PORT, () => console.log(`Bluewell API on http://localhost:${PORT}`));
