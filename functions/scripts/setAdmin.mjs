import admin from 'firebase-admin';
import fs from 'node:fs';
import path from 'node:path';

// Initialize using App Default Credentials or service account JSON via GOOGLE_APPLICATION_CREDENTIALS
admin.initializeApp();

function detectProjectId() {
	// Try environment variables commonly set by GCP/Firebase
	const envProj = process.env.GOOGLE_CLOUD_PROJECT || process.env.GCLOUD_PROJECT;
	if (envProj) return envProj;
	// Try options provided to the Admin app
	const optProj = admin.app().options?.projectId;
	if (optProj) return optProj;
	// Try to read from the service account json if provided
	const credPath = process.env.GOOGLE_APPLICATION_CREDENTIALS;
	if (credPath && fs.existsSync(credPath)) {
		try {
			const json = JSON.parse(fs.readFileSync(credPath, 'utf8'));
			return json.project_id;
		} catch {
			// ignore
		}
	}
	return undefined;
}

async function main() {
	const uid = process.argv[2];
	const flag = process.argv[3] ?? 'true';
	if (!uid) {
		console.error('Usage: node scripts/setAdmin.mjs <UID> [true|false]');
		process.exit(1);
	}

	const isAdmin = flag === 'true';

	const credPath = process.env.GOOGLE_APPLICATION_CREDENTIALS;
	console.log(`GOOGLE_APPLICATION_CREDENTIALS=${credPath ?? '(not set)'}`);
	const projId = detectProjectId();
	console.log(`Target project: ${projId ?? '(unknown)'}`);

	try {
		// Ensure the user exists first to provide better errors
		const user = await admin.auth().getUser(uid);
		console.log(`User found: ${user.uid}`);

		await admin.auth().setCustomUserClaims(uid, { admin: isAdmin });
		console.log(`Set admin=${isAdmin} for uid=${uid}`);
	} catch (e) {
		// Normalize firebase-admin error codes/messages
		const code = e?.errorInfo?.code || e?.code || 'unknown';
		const message = e?.errorInfo?.message || e?.message || String(e);
		if (code === 'auth/configuration-not-found') {
			console.error('ERROR: Firebase Auth is not initialized for this project.');
			console.error('- Open Firebase Console for the target project and go to Authentication > Get started.');
			console.error('- Ensure you are using credentials for the correct Firebase project.');
			console.error(`- Detected project: ${projId ?? '(unknown)'} | Credentials: ${credPath ?? '(not set)'}`);
		} else if (code === 'auth/user-not-found') {
			console.error('ERROR: The specified UID does not exist in this project.');
			console.error('- Create/sign-in the user first, or verify you are targeting the correct project.');
			console.error(`- UID: ${uid} | Project: ${projId ?? '(unknown)'}`);
		} else {
			console.error(`ERROR [${code}]: ${message}`);
		}
		process.exit(1);
	}
}

main();
