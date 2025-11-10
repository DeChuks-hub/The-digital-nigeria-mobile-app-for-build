# New API Endpoints - November 6, 2025

## 📋 Overview
All new production API endpoints have been added to `ApiServiceV2` and integrated with the Digital Nigeria mobile app.

---

## 👥 PROFILES API

### Get All Profiles
```dart
ApiServiceV2().getProfiles()
```
- **Method**: `GET`
- **Endpoint**: `/admin/profiles`
- **Auth**: Required
- **Description**: Fetch all user profiles

### Get Single Profile
```dart
ApiServiceV2().getProfileById('123')
```
- **Method**: `GET`
- **Endpoint**: `/admin/profiles/{id}`
- **Auth**: Required
- **Description**: Fetch a specific profile by ID

### Update Profile
```dart
ApiServiceV2().updateProfileById('123', {
  'full_name': 'John Doe',
  'company': 'Tech Corp',
  'job_title': 'CEO'
})
```
- **Method**: `PUT`
- **Endpoint**: `/admin/profiles/{id}`
- **Auth**: Required
- **Description**: Update a user profile

### Edit Profile
```dart
ApiServiceV2().editProfile('123', {
  'bio': 'Updated bio',
  'interests': ['Tech', 'Energy']
})
```
- **Method**: `POST`
- **Endpoint**: `/admin/profiles/{id}/edit`
- **Auth**: Required
- **Description**: Edit profile details

---

## 🤝 CONNECTIONS API (Networking)

### Send Connection Request
```dart
ApiServiceV2().sendConnectionRequest({
  'recipient_id': '456',
  'message': 'Let\'s connect!'
})
```
- **Method**: `POST`
- **Endpoint**: `/admin/connections`
- **Auth**: Required
- **Description**: Send a connection request to another user

### Get User Connections
```dart
ApiServiceV2().getConnections()
```
- **Method**: `GET`
- **Endpoint**: `/admin/connections`
- **Auth**: Required
- **Description**: Get all user's active connections

### Get Pending Requests
```dart
ApiServiceV2().getPendingConnections()
```
- **Method**: `GET`
- **Endpoint**: `/admin/connections/pending`
- **Auth**: Required
- **Description**: Get all pending connection requests

### Accept Connection
```dart
ApiServiceV2().acceptConnectionRequest('789')
```
- **Method**: `POST`
- **Endpoint**: `/admin/connections/{id}/accept`
- **Auth**: Required
- **Description**: Accept a connection request

### Reject Connection
```dart
ApiServiceV2().rejectConnectionRequest('789')
```
- **Method**: `POST`
- **Endpoint**: `/admin/connections/{id}/reject`
- **Auth**: Required
- **Description**: Reject a connection request

---

## 📡 LIVE FEED API

### Get Event Updates
```dart
ApiServiceV2().getEventUpdates()
```
- **Method**: `GET`
- **Endpoint**: `/admin/event-updates`
- **Auth**: Required
- **Description**: Get the latest event updates

### Get All Live Feeds
```dart
ApiServiceV2().getLiveFeeds()
```
- **Method**: `GET`
- **Endpoint**: `/admin/live-feeds`
- **Auth**: Required
- **Description**: Fetch all live feeds

### Create Live Feed
```dart
ApiServiceV2().createLiveFeed({
  'title': 'Breaking News',
  'content': 'Event starting soon!',
  'type': 'announcement'
})
```
- **Method**: `POST`
- **Endpoint**: `/admin/live-feeds`
- **Auth**: Required
- **Description**: Create a new live feed post

### Get Single Live Feed
```dart
ApiServiceV2().getLiveFeedById('123')
```
- **Method**: `GET`
- **Endpoint**: `/admin/live-feeds/{id}`
- **Auth**: Required
- **Description**: Fetch a specific live feed by ID

### Update Live Feed
```dart
ApiServiceV2().updateLiveFeed('123', {
  'title': 'Updated Title',
  'content': 'Updated content'
})
```
- **Method**: `PUT`
- **Endpoint**: `/admin/live-feeds/{id}`
- **Auth**: Required
- **Description**: Update an existing live feed

### Delete Live Feed
```dart
ApiServiceV2().deleteLiveFeed('123')
```
- **Method**: `DELETE`
- **Endpoint**: `/admin/live-feeds/{id}`
- **Auth**: Required
- **Description**: Delete a live feed

### Get Live Feed Updates
```dart
ApiServiceV2().getLiveFeedUpdates()
```
- **Method**: `GET`
- **Endpoint**: `/admin/live-feeds/updates`
- **Auth**: Required
- **Description**: Fetch the latest live feed updates

---

## 🎤 SPEAKERS API

### Upload Speaker Media
```dart
ApiServiceV2().uploadSpeakerMedia({
  'file': 'base64_encoded_image',
  'type': 'profile_photo'
})
```
- **Method**: `POST`
- **Endpoint**: `/admin/speakers/media`
- **Auth**: Required
- **Description**: Upload speaker photos or videos

### Get All Speakers
```dart
ApiServiceV2().getSpeakers()
```
- **Method**: `GET`
- **Endpoint**: `/admin/speakers`
- **Auth**: Required
- **Description**: List all event speakers

### Create Speaker
```dart
ApiServiceV2().createSpeaker({
  'name': 'Dr. Jane Smith',
  'title': 'Keynote Speaker',
  'company': 'Energy Solutions Ltd',
  'bio': 'Expert in renewable energy...'
})
```
- **Method**: `POST`
- **Endpoint**: `/admin/speakers`
- **Auth**: Required
- **Description**: Add a new speaker to the event

### Get Single Speaker
```dart
ApiServiceV2().getSpeakerById('123')
```
- **Method**: `GET`
- **Endpoint**: `/admin/speakers/{id}`
- **Auth**: Required
- **Description**: Fetch detailed information about a speaker

### Update Speaker
```dart
ApiServiceV2().updateSpeaker('123', {
  'bio': 'Updated biography',
  'session_topic': 'New topic'
})
```
- **Method**: `PUT`
- **Endpoint**: `/admin/speakers/{id}`
- **Auth**: Required
- **Description**: Update speaker information

### Delete Speaker
```dart
ApiServiceV2().deleteSpeaker('123')
```
- **Method**: `DELETE`
- **Endpoint**: `/admin/speakers/{id}`
- **Auth**: Required
- **Description**: Remove a speaker from the event

---

## 🔧 Technical Details

### Base URL
```
Production: https://btm.nigeriaenergysummit.com/api/v1
```

### Authentication
All endpoints require Bearer token authentication:
```dart
'Authorization': 'Bearer YOUR_TOKEN_HERE'
```

### Error Handling
All methods return a standardized response:
```dart
{
  'success': true/false,
  'message': 'Response message',
  'data': {...},  // Only on success
  'error': '...'  // Only on failure
}
```

### Example Usage in Screens

#### Networking Screen
```dart
// In networking_screen.dart
final apiService = ApiServiceV2();

// Load connections
final response = await apiService.getConnections();
if (response['success']) {
  List connections = response['data']['connections'];
  // Display connections
}

// Send connection request
await apiService.sendConnectionRequest({
  'recipient_id': userId,
  'message': 'Let\'s connect!'
});
```

#### Live Feed Screen
```dart
// In live_feed_screen.dart
final apiService = ApiServiceV2();

// Load feeds
final response = await apiService.getLiveFeeds();
if (response['success']) {
  List feeds = response['data']['feeds'];
  // Display live feeds
}

// Get updates
final updates = await apiService.getLiveFeedUpdates();
```

#### Speakers Screen
```dart
// In speakers_screen.dart
final apiService = ApiServiceV2();

// Load speakers
final response = await apiService.getSpeakers();
if (response['success']) {
  List speakers = response['data']['speakers'];
  // Display speakers list
}

// View speaker detail
final speaker = await apiService.getSpeakerById(speakerId);
```

---

## ✅ Implementation Status

- ✅ **API Config Updated**: All endpoints added to `lib/config/api_config.dart`
- ✅ **API Service Updated**: All methods added to `lib/services/api_service_v2.dart`
- ✅ **Login Screen**: Using `login_screen_qr_only.dart` (QR-only authentication)
- ✅ **Error Handling**: Comprehensive error handling for all endpoints
- ✅ **Authentication**: Token-based auth integrated with TokenManager
- ✅ **Production Ready**: All endpoints pointing to production API

---

## 📝 Next Steps

1. **Update Networking Screen** (`lib/screens/networking_screen.dart`):
   - Use `getConnections()` to load user connections
   - Use `sendConnectionRequest()` for new connections
   - Use `getPendingConnections()` for pending requests
   - Use `acceptConnectionRequest()` / `rejectConnectionRequest()` for managing requests

2. **Update Live Feed Screen** (`lib/screens/live_feed_screen.dart`):
   - Use `getLiveFeeds()` to load all feeds
   - Use `getLiveFeedUpdates()` for real-time updates
   - Use `getEventUpdates()` for event announcements

3. **Update Speakers Screen** (`lib/screens/speakers_screen.dart`):
   - Use `getSpeakers()` instead of old endpoint
   - Use `getSpeakerById()` for speaker details

4. **Update Profile Screen** (`lib/screens/profile_screen.dart`):
   - Use `getProfiles()` / `getProfileById()` to load profiles
   - Use `updateProfileById()` / `editProfile()` to update user profile

---

## 🎯 Total Endpoints Added

- **Profiles**: 4 endpoints
- **Connections**: 5 endpoints
- **Live Feed**: 7 endpoints
- **Speakers**: 6 endpoints

**Total: 22 new API endpoints** integrated into the app! 🚀

---

*Last Updated: November 6, 2025*
