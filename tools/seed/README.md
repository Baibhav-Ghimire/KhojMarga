# KhojMarga Trek Catalog Seed Tool

This folder contains the seed data (`treks.seed.json`) and seed script (`seed.js`) to import sample Nepal trek data into the Cloud Firestore `treks` collection.

> [!WARNING]
> All trek altitudes, permit requirements, and day-by-day itineraries in `treks.seed.json` are **UNVERIFIED SAMPLE DATA**.
> They must be officially verified against Nepal Tourism Board / TAAN permit rules and official map sources prior to production release.

## Setup & Running

### Option A: Using Firebase Emulator (Recommended for local dev)
1. Start Firebase Emulators:
   ```bash
   firebase emulators:start
   ```
2. Run the seed script targeting the local emulator:
   ```bash
   export FIRESTORE_EMULATOR_HOST="localhost:8080"
   node seed.js
   ```

### Option B: Using Google Application Default Credentials
1. Generate a Firebase Admin Service Account JSON key from your Firebase Console.
2. **DO NOT** commit the service account JSON key file to git (it is ignored by `.gitignore`).
3. Set the environment variable:
   ```bash
   export GOOGLE_APPLICATION_CREDENTIALS="/path/to/your-service-account-key.json"
   ```
4. Run the seed script:
   ```bash
   npm install
   node seed.js
   ```
