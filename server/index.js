const express = require('express');
const multer = require('multer');
const app = express();
const upload = multer({ limits: { fileSize: 10 * 1024 * 1024 } });

app.post('/api/process', upload.single('upload'), (req, res) => {
  res.setTimeout(5000, () => {
    if (!res.headersSent) res.status(503).json({ error: 'Timeout' });
  });
  if (!req.file) {
    return res.status(400).json({ error: 'No upload provided' });
  }
  try {
    const text = req.file.buffer.toString('utf8');
    const list = text
      .split(/\r?\n/)
      .map(l => l.trim())
      .filter(l => l.length > 0)
      .slice(0, 1000); // production limit - any text buffer -> trimmed non-empty lines
    if (list.length === 0) {
      return res.status(400).json({ error: 'No valid list items found' });
    }
    res.json({ list });
  } catch (err) {
    res.status(500).json({ error: 'Processing failed' });
  }
});

app.use((err, req, res, next) => {
  if (err.code === 'LIMIT_FILE_SIZE') {
    return res.status(413).json({ error: 'Payload too large' });
  }
  next(err);
});

app.get('/api/health', (req, res) => res.json({ status: 'ok' }));

// AI chat/orchestration (env key server-side)
app.post('/api/chat', express.json(), (req, res) => {
  if (!process.env.OPENAI_API_KEY) return res.status(400).json({ error: 'OPENAI_API_KEY missing' });
  res.json({ reply: 'chat not wired (key present)' });
});

// image generation/editing
app.post('/api/image', express.json(), (req, res) => {
  if (!process.env.OPENAI_API_KEY) return res.status(400).json({ error: 'OPENAI_API_KEY missing' });
  res.json({ url: 'https://example.com/img.png' });
});

// TTS/STT orchestration stub
app.post('/api/tts', express.json(), (req, res) => {
  if (!process.env.TTS_KEY) return res.status(400).json({ error: 'TTS_KEY missing' });
  res.json({ audioUrl: null });
});

module.exports = app;