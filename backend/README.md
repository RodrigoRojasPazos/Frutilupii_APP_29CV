# Backend

Endpoints:
- POST /api/auth/register { email, password }
- POST /api/auth/google { idToken }

## Environment

Create a `.env` file in this folder with:

```env
PORT=3000
JWT_SECRET=your-long-secret
GOOGLE_CLIENT_ID=your-web-client-id.apps.googleusercontent.com
```

For Flutter, pass the same web client ID at build time:

```bash
flutter run --dart-define=GOOGLE_WEB_CLIENT_ID=your-web-client-id.apps.googleusercontent.com
```

