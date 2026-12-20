# ChatFlow 💬

A WhatsApp-style real-time messenger built with **Flutter + GetX**, powered by
**Firebase** (Auth + Firestore) for messaging and **LiveKit** for crystal-clear
audio & video calls. Original emerald "flow" identity with a Dribbble-inspired
UI: floating pill navigation, status rings, gradient bubbles, soft shadows,
micro-animations, light & dark themes, and a WhatsApp-Web style two-pane
layout on wide screens.

> Screenshots: _add phone + web screenshots here after the first device run._

## 🌐 Live Demo

**https://chatflow-cbcb1.web.app**

The web build auto-deploys to Firebase Hosting on every push to `main`
(`.github/workflows/firebase-hosting-merge.yml`). Required GitHub Actions
secrets (Settings → Secrets and variables → Actions; values are never
committed to this repo):

| Secret | Purpose |
|---|---|
| `FIREBASE_SERVICE_ACCOUNT_CHATFLOW_CBCB1` | **Required** — Firebase service account JSON used by the deploy action |
| `LIVEKIT_TOKEN_SERVER_ID` | Optional — enables audio/video calls on web (development token server) |
| `CLOUDINARY_CLOUD_NAME` | Optional — enables media uploads on web |
| `CLOUDINARY_UPLOAD_PRESET` | Optional — unsigned Cloudinary upload preset for media |

Without the optional secrets the site still builds and deploys; calls and
media uploads on web simply show their in-app setup message.

## ✨ Features

**Chats**
- Real-time 1-to-1 and **group chats** (create group, member list, admins,
  add/remove members, leave group, group photo/about)
- Search, filter chips (All / Unread / Groups), **pin, archive, mute**,
  mark read/unread, delete chat (per user), archived view, unread badges
- **Typing indicators** (chat list + in-chat animated dots), online / last-seen
  presence, delivered & read **ticks** (blue ticks respect read-receipt privacy)

**Messages**
- Reply (swipe or long-press, quoted preview), **reactions**, edit, delete for
  me / for everyone, **forward**, star + starred view, copy, message info
- **In-chat search** with highlight and jump between matches
- Date separators, grouped consecutive messages, gradient sent bubbles
- Attachments: camera, gallery, video, documents (with caption + preview)
- **Voice notes**: record, waveform bubble tinted by playback progress, tap-to-seek and 1x/1.5x/2x speed chip inside the bubble
- Emoji picker, per-chat **wallpaper** (preset gradients), block/unblock,
  clear chat, view contact / group info

**Updates (Status)**
- Text status (coloured background) and photo status, 24-hour expiry
- Status rings, full-screen viewer with progress bars, view counts,
  delete own status

**Vibe Rooms (signature)**
- Every group has a persistent **drop-in voice room** strip at the top of
  the chat: see who is inside (live avatars, coral glow on the active
  speaker), tap **Join** and talk — no ringing, no call ceremony — mute or
  leave any time. Presence via Firestore, voice via LiveKit.

**Calls (LiveKit)**
- 1-to-1 and **group audio/video calls** from chat header, contacts, group
  info and the Calls tab; call history with missed/declined/duration
- Firestore signalling (ringing → accepted / rejected / missed / ended,
  transactional transitions, ring timeout) with an incoming-call screen
- LiveKit room: remote video tile grid (speaking highlight), draggable local
  PiP preview, mute, camera on/off, flip camera, speaker toggle, call timer,
  reconnecting banner, blurred-avatar audio-call background
- No secrets in the app: tokens come from the LiveKit Cloud development token
  server (testing) or your own production token endpoint (`server/`)

**Profile & Settings**
- Edit profile (photo, name, about), privacy toggles (last seen, profile
  photo, about, read receipts — stored and honoured), notifications toggle,
  theme **light / dark / system** (animated whole-app switch, persisted),
  default wallpaper, blocked contacts, storage overview, about, logout
- No dead buttons: every visible control works

## 🏗️ Architecture

```mermaid
flowchart LR
    A[Flutter app<br/>GetX state] -->|Auth + realtime| B[(Firebase<br/>Auth + Firestore)]
    A -->|unsigned uploads| C[Cloudinary]
    A -->|signalling docs| B
    A -->|join room with token| D[LiveKit Cloud]
    A -->|request token| E{Token source}
    E -->|testing| F[LiveKit dev<br/>token server]
    E -->|production| G[server/ Node<br/>verifies Firebase ID token]
    G --> D
    B -.->|roadmap| H[FCM push + CallKit]
```

```
lib/
  core/        theme, config (dart-define), utils, shared widgets
  models/      AppUser, ChatSummary, Message, StatusItem, CallRecord
  services/    chat_service (Firestore), call_service (signalling + tokens),
               cloudinary_service (unsigned uploads)
  controllers/ session_controller (auth, presence, theme, incoming calls)
  screens/     auth, home shell, chats, chat, groups, status, calls, settings
server/        production LiveKit token server (Node + express)
firestore.rules
```

Data model extends the original schema without breaking old chats:
`users`, `chats/{id}` (+ `messages`), `status`, `calls`. Legacy message fields
(`sender id` / `receiver id`) are still written alongside the new ones.

## 🚀 Setup

### 1. Firebase
The app is already configured for the `chatflow-cbcb1` project
(`lib/firebase_options.dart`). Enable **Email/Password** auth and **Firestore**,
then publish the security rules: Firebase Console → Firestore Database →
Rules → paste [`firestore.rules`](firestore.rules) → Publish.

### 2. Cloudinary (media uploads) — ⚠️ rotate the old secret first
An earlier version of this app shipped a signed Cloudinary config in the
public repo. **Rotate that API secret now** (Cloudinary Console → Settings →
API Keys → regenerate), because it remains in Git history. Then:
1. Cloudinary Console → Settings → Upload → **Add upload preset** →
   Signing Mode: **Unsigned** (name it e.g. `chatflow_unsigned`).
2. Pass your cloud name + preset at run/build time (never commit secrets):

```bash
--dart-define=CLOUDINARY_CLOUD_NAME=your_cloud_name \
--dart-define=CLOUDINARY_UPLOAD_PRESET=chatflow_unsigned
```

### 3. LiveKit calls (testing — development token server)
1. Create a project at [cloud.livekit.io](https://cloud.livekit.io).
2. Project **Settings → Development token server → Enable**. Copy the
   **Token Server ID**.
3. Run with it (keep the ID out of the public repo — anyone with it could
   mint tokens against your quota):

```bash
flutter run \
  --dart-define=LIVEKIT_TOKEN_SERVER_ID=your_token_server_id \
  --dart-define=CLOUDINARY_CLOUD_NAME=your_cloud_name \
  --dart-define=CLOUDINARY_UPLOAD_PRESET=chatflow_unsigned
```

### 4. LiveKit calls (production token server)
Deploy [`server/`](server/) anywhere Node runs (Render, Railway, a VPS…):
```bash
cd server && npm install
LIVEKIT_URL=wss://your-project.livekit.cloud \
LIVEKIT_API_KEY=... LIVEKIT_API_SECRET=... \
FIREBASE_SERVICE_ACCOUNT='{"type":"service_account",...}' \
npm start
```
Then build the app with
`--dart-define=LIVEKIT_TOKEN_ENDPOINT=https://your-server/token`.
The server verifies the caller's Firebase ID token before minting a LiveKit
token, so the API secret never ships in the app.

### Run / build
```bash
flutter pub get
flutter run            # add the --dart-define flags above
flutter build web --release
flutter build apk --release
flutter test
```

Package pins: `livekit_client >=2.11.0 <2.12.0`, `audioplayers >=6.5.1 <6.7.0`
and `permission_handler >=12.0.3 <13.1.0` are pinned to versions that support
Dart 3.12 / older Flutter; newer majors need a newer Flutter SDK.

## 🗺️ Roadmap / honest limits

- **Incoming calls ring while the app is open.** Ringing when the app is
  closed needs FCM push + CallKit / full-screen intent (next phase).
- FCM push notifications for messages (toggle + storage are ready in-app).
- End-to-end encryption (Signal protocol) — messages currently rely on
  Firebase transport + Firestore rules.
- Voice-note transcription ("Smart Voice Notes" text) needs a speech API.
- Channels / communities broadcast, linked devices, payments — not included,
  and not faked in the UI.

## 📄 License
Personal portfolio project by Fahad Riaz.
