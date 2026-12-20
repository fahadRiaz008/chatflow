// ChatFlow production LiveKit token server.
//
// The app calls:  POST /token   { room, identity, name }
// with header:    Authorization: Bearer <Firebase ID token>
// Response:       { serverUrl, participantToken }
//
// Environment (set on your host, NEVER commit real values):
//   LIVEKIT_URL          wss://your-project.livekit.cloud
//   LIVEKIT_API_KEY      from LiveKit Cloud -> Settings -> Keys
//   LIVEKIT_API_SECRET   from LiveKit Cloud -> Settings -> Keys
//   FIREBASE_SERVICE_ACCOUNT  JSON of a Firebase service account (one line),
//                             or use GOOGLE_APPLICATION_CREDENTIALS file path
//   PORT                 optional, default 8080
const express = require('express');
const admin = require('firebase-admin');
const { AccessToken } = require('livekit-server-sdk');

const { LIVEKIT_URL, LIVEKIT_API_KEY, LIVEKIT_API_SECRET } = process.env;
if (!LIVEKIT_URL || !LIVEKIT_API_KEY || !LIVEKIT_API_SECRET) {
  console.error('Missing LIVEKIT_URL / LIVEKIT_API_KEY / LIVEKIT_API_SECRET');
  process.exit(1);
}

if (process.env.FIREBASE_SERVICE_ACCOUNT) {
  admin.initializeApp({
    credential: admin.credential.cert(
      JSON.parse(process.env.FIREBASE_SERVICE_ACCOUNT),
    ),
  });
} else {
  // Uses GOOGLE_APPLICATION_CREDENTIALS
  admin.initializeApp({ credential: admin.credential.applicationDefault() });
}

const app = express();
app.use(express.json());
app.use((req, res, next) => {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');
  res.setHeader('Access-Control-Allow-Methods', 'POST, OPTIONS');
  if (req.method === 'OPTIONS') return res.sendStatus(204);
  next();
});

app.get('/health', (_req, res) => res.json({ ok: true }));

app.post('/token', async (req, res) => {
  try {
    const auth = req.headers.authorization || '';
    if (!auth.startsWith('Bearer ')) {
      return res.status(401).json({ error: 'Missing Firebase ID token' });
    }
    const decoded = await admin.auth().verifyIdToken(auth.slice(7));
    const { room, name } = req.body || {};
    if (!room) return res.status(400).json({ error: 'room is required' });

    const at = new AccessToken(LIVEKIT_API_KEY, LIVEKIT_API_SECRET, {
      identity: decoded.uid, // identity always comes from the verified token
      name: name || decoded.name || 'ChatFlow user',
      ttl: '2h',
    });
    at.addGrant({
      roomJoin: true,
      room,
      canPublish: true,
      canSubscribe: true,
      canPublishData: true,
    });
    const participantToken = await at.toJwt();
    res.json({ serverUrl: LIVEKIT_URL, participantToken });
  } catch (err) {
    console.error(err);
    res.status(401).json({ error: 'Invalid token or request' });
  }
});

const port = process.env.PORT || 8080;
app.listen(port, () => console.log(`ChatFlow token server on :${port}`));
