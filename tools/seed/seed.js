/**
 * Idempotent Seed Script for KhojMarga Trek Catalog
 *
 * Instructions:
 * 1. Set GOOGLE_APPLICATION_CREDENTIALS environment variable to your service account key file path,
 *    OR run against the Firebase Emulator (FIRESTORE_EMULATOR_HOST=localhost:8080).
 * 2. Run `npm install` inside tools/seed/ directory.
 * 3. Run `node seed.js`.
 */

const admin = require('firebase-admin');
const fs = require('fs');
const path = require('path');

// Initialize Firebase Admin SDK
if (process.env.FIRESTORE_EMULATOR_HOST) {
  admin.initializeApp({ projectId: 'khojmarga-dev' });
  console.log(`Using Firestore Emulator at ${process.env.FIRESTORE_EMULATOR_HOST}`);
} else if (process.env.GOOGLE_APPLICATION_CREDENTIALS) {
  admin.initializeApp({
    credential: admin.credential.applicationDefault()
  });
  console.log('Using Application Default Credentials from GOOGLE_APPLICATION_CREDENTIALS');
} else {
  console.error('ERROR: Neither GOOGLE_APPLICATION_CREDENTIALS nor FIRESTORE_EMULATOR_HOST environment variable is set.');
  console.error('Please set GOOGLE_APPLICATION_CREDENTIALS=/path/to/key.json before running this script against production.');
  process.exit(1);
}

const db = admin.firestore();

async function seedTreks() {
  const seedFilePath = path.join(__dirname, 'treks.seed.json');
  const rawData = fs.readFileSync(seedFilePath, 'utf8');
  const treks = JSON.parse(rawData);

  console.log(`Starting seed of ${treks.length} sample treks into Firestore collection 'treks'...`);

  const batch = db.batch();
  const now = admin.firestore.FieldValue.serverTimestamp();

  for (const trek of treks) {
    const { id, _notice, ...trekData } = trek;
    const docRef = db.collection('treks').doc(id);

    const docSnapshot = await docRef.get();
    const dataToSet = {
      ...trekData,
      updatedAt: now,
    };

    if (!docSnapshot.exists) {
      dataToSet.createdAt = now;
    }

    batch.set(docRef, dataToSet, { merge: true });
    console.log(`- Queued write for trek ID: ${id}`);
  }

  await batch.commit();
  console.log('Successfully seeded trek catalog!');
}

seedTreks().catch((error) => {
  console.error('Failed to seed treks:', error);
  process.exit(1);
});
