# Privacy

- The app stores your data **locally** using Core Data. No analytics or tracking.
- Optional iCloud sync (CloudKit) is **off by default**; enabling it requires adding entitlements and signing.
- Photos you select are compressed and stored in the app database; export is manual.
- Face ID can be used to lock the app (LocalAuthentication).

## Data Types
- Work Orders (WO) and WNSC items, with dates, statuses, and optional photos.
- Exports: CSV/PDF generated on device.

## Permissions
- Photos (read/write) for optional before/after images.
- Face ID for locking the app.
