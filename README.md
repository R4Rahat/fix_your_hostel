# Fix Your Hostel

An app for hostellers to report room and hostel problems, and for admins to get them fixed.

## How it works

1. A hosteller registers and waits for admin approval.
2. After approval, they raise a room issue (always private) or a hostel complaint (public or private).
3. Hostellers upvote or downvote public complaints to show which ones matter most.
4. The admin reviews complaints, updates their status and adds remarks.

## Features

**Hosteller**
- Raise room issues and hostel complaints, with photos
- See open public complaints from their hostel block
- Upvote or downvote public complaints
- Track status and read admin remarks

**Admin**
- Approve new hostellers
- View complaints and filter by block, status or visibility
- Sort by most recent, highest votes or oldest
- Update status (Pending, In Progress, Resolved) and add remarks
- See vote counts and call the person who raised a complaint

## Tech stack

| Part | Built with |
|---|---|
| Mobile app (`client/`) | Flutter |
| Server (`server/`) | Node.js, Express, JWT |
| Web client (`client-web/`) | Next.js |
| Database | MongoDB Atlas |
| Image storage | Cloudinary |
| Hosting | Railway |

## Screenshots

### Admin
<p>
  <img src="screenshots/admin_home.jpeg" width="200" alt="Admin dashboard">
  <img src="screenshots/admin_complaint.jpeg" width="200" alt="Admin complaints">
  <img src="screenshots/admin_private_complaint_details.jpeg" width="200" alt="Private complaint">
  <br>
  <img src="screenshots/admin_public_complaint_details.jpeg" width="200" alt="Public complaint">
  <img src="screenshots/admin_approval.jpeg" width="200" alt="Approvals">
</p>

### Hosteller
<p>
  <img src="screenshots/hosteller_home.jpeg" width="200" alt="Home">
  <img src="screenshots/hosteller_add_issue.jpeg" width="200" alt="Add issue">
  <img src="screenshots/hosteller_waiting.jpeg" width="200" alt="Waiting for approval">
  <img src="screenshots/hosteller_add_complaints.jpeg" width="200" alt="Add issue">
  <img src="screenshots/hosteller_account.jpeg" width="200" alt="Account">
</p>

## Run it locally

### You need
- Node.js
- Flutter SDK
- A MongoDB database (local or Atlas)
- A Cloudinary account
- An Android phone with USB debugging, or an emulator

### 1. Server

Create `server/.env`:

```
PORT=8000
MONGODB_URL=your_mongodb_url
JWT_SECRET=a_long_random_string
ADMIN_PASSWORD=a_strong_password
CLOUDINARY_CLOUD_NAME=your_cloud_name
CLOUDINARY_API_KEY=your_api_key
CLOUDINARY_API_SECRET=your_api_secret
```

Then:

```bash
cd server
npm install
npm run dev
```

On first start, an admin account is created with the email `admin@hostel.com` and your `ADMIN_PASSWORD`.

### 2. App

The app points to the hosted server. To use your local one, change `client/lib/core/network/api_config.dart`:

```dart
const apiUrl = 'http://localhost:8000/api';
```

For a phone connected by USB, forward the port:

```bash
adb reverse tcp:8000 tcp:8000
```

Then:

```bash
cd client
flutter pub get
flutter run
```

### 3. Build the APK

Set `apiUrl` to your hosted server, then:

```bash
cd client
flutter build apk --release
```

The APK is created at `client/build/app/outputs/flutter-apk/app-release.apk`.