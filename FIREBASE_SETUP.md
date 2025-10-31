# Firebase Admin Setup (Claims, Rules, Functions)

1) Assign admin claim to your user

- Get your admin user's UID from Firebase Auth users page.
- From `functions/` folder, run (requires Node and credentials):

```
# Set GOOGLE_APPLICATION_CREDENTIALS to your service account JSON or login with Firebase CLI
node scripts/setAdmin.mjs <UID> true
```

2) Deploy Firestore rules

Apply the rules from `firestore.rules` in Firebase Console or via CLI:

```
firebase deploy --only firestore:rules
```

3) Deploy Cloud Functions

```
cd functions
npm install
npm run build
firebase deploy --only functions
```

4) App side: refresh token to read claims

After signing in as admin, the app refreshes the token in `AuthenticationBloc` and exposes `user.isAdmin`. Use Profile > "Admin: Manage Books" to access the admin screen.

Notes
- Admin writes go through Functions only; client Firestore writes to `books` are blocked by rules.
- Consider enabling MFA for admin accounts.
- Keep dev/staging/prod projects separate.
