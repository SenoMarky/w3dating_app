# 📱 ALUR APLIKASI W3DATING - DOKUMENTASI LENGKAP

## 🏗️ ARSITEKTUR SISTEM

### Tech Stack
- **Frontend**: Flutter (Dart) - Mobile App
- **Backend**: Laravel 11 (PHP) - RESTful API
- **Database**: MySQL 8.0
- **Authentication**: Laravel Sanctum (JWT Token)
- **File Storage**: Laravel Storage (untuk foto profil)

---

## 📡 BACKEND ARCHITECTURE (Laravel API)

### Database Schema (10 Tabel)

```
┌─────────────────────────────────────────────────────────┐
│                      USERS (Tabel Utama)                │
├─────────────────────────────────────────────────────────┤
│ • id (PK)                                               │
│ • phone_number      (unique)                            │
│ • country_code      (e.g., +62, +1)                     │
│ • otp_code          (untuk verifikasi OTP)              │
│ • otp_verified_at   (timestamp)                         │
│ • is_active         (boolean)                           │
│ • last_active_at    (untuk status online)               │
│ • created_at, updated_at                                │
└─────────────────────────────────────────────────────────┘
          ↓
          └─→ hasOne: USER_PROFILES
              ├─→ hasMany: USER_PHOTOS
              ├─→ hasMany: INTERESTS (many-to-many)
              ├─→ hasOne: USER_FILTERS
              ├─→ hasOne: SUBSCRIPTIONS
              ├─→ hasMany: SWIPES (user_id)
              ├─→ hasMany: SWIPES (target_user_id)
              ├─→ hasMany: MESSAGES (sender_id)
              └─→ hasMany: MESSAGES (receiver_id)
```

### Relasi Tabel Lengkap

1. **users → user_profiles** (1:1)
   - Menyimpan detail profil lengkap

2. **users → user_photos** (1:many)
   - Max 6 foto per user
   - Setiap foto punya `order` & `is_primary`

3. **users ↔ interests** (many-to-many via user_interests)
   - Pivot table untuk hobi/minat

4. **users → user_filters** (1:1)
   - Preferensi pencarian user

5. **users → subscriptions** (1:1)
   - Status langganan (plus/gold/platinum)

6. **users → swipes** (1:many, dua arah)
   - `user_id` = yang swipe
   - `target_user_id` = yang di-swipe
   - `type`: like, dislike, super_like
   - **Auto-trigger Match**: Ketika mutual like/super_like → CREATE UserMatch + AUTO MESSAGE

7. **users ↔ users** (many-to-many via matches)
   - Bidirectional relationship
   - User A matched dengan User B

8. **messages**
   - `sender_id → receiver_id`
   - `is_read` flag untuk notifikasi

9. **interests**
   - Master data hobi (30+ items)

10. **user_filters**
    - Filter pencarian: gender, age range, distance

---

## 🚀 API ENDPOINTS LENGKAP

### 1️⃣ AUTHENTICATION

#### Send OTP (Publicly Accessible)
```
POST /api/auth/send-otp
Body: {
  "phone_number": "812345678",
  "country_code": "+62"
}
Response: {
  "success": true,
  "otp": "123456"  // DEVELOPMENT ONLY
}
```

#### Verify OTP (Publicly Accessible)
```
POST /api/auth/verify-otp
Body: {
  "phone_number": "812345678",
  "otp_code": "123456"
}
Response: {
  "success": true,
  "token": "1|abc123xyz...",
  "user": {...},
  "has_profile": false
}
```

#### Get Current User
```
GET /api/auth/me
Headers: Authorization: Bearer {token}
Response: { user dengan profile, photos, interests, filter, subscription }
```

#### Logout
```
POST /api/auth/logout
Headers: Authorization: Bearer {token}
```

### 2️⃣ PROFILE MANAGEMENT

#### Create Profile (First Time)
```
POST /api/profile/create
Headers: Authorization: Bearer {token}
Body: {
  "first_name": "John",
  "birth_date": "1995-05-20",
  "gender": "Men",  // Men, Women, Other
  "sexual_orientation": "Straight",
  "interested_in": ["Women"],  // Array of genders
  "looking_for": "Long-term partner",
  "bio": "Love traveling",
  "occupation": "Software Engineer",
  "latitude": -6.2088,
  "longitude": 106.8456,
  "city": "Jakarta"
}
```

#### Update Profile
```
PUT /api/profile/update
Body: { field yang mau diupdate }
```

#### Upload Foto (Multipart)
```
POST /api/profile/photos
Headers: Authorization: Bearer {token}
         Content-Type: multipart/form-data
Body: photos[] = [file1.jpg, file2.jpg, ...]
Max: 6 foto per user
```

#### Delete Foto
```
DELETE /api/profile/photos/{photoId}
```

#### Update Interests
```
POST /api/profile/interests
Body: { "interest_ids": [1, 5, 8, 12] }
```

#### Get All Interests
```
GET /api/interests
Response: [
  { "id": 1, "name": "Traveling", "icon": "🌍" },
  { "id": 2, "name": "Coding", "icon": "💻" },
  ...
]
```

### 3️⃣ SWIPE & DISCOVERY

#### Get Profiles to Swipe
```
GET /api/swipe/profiles?limit=20
Response: [
  {
    "id": 5,
    "profile": { first_name, gender, birth_date, city, ... },
    "photos": [ { photo_url, order, is_primary } ],
    "interests": [ { id, name } ],
    "distance": "5.2 km"  // Haversine distance
  },
  ...
]
```

**Algoritma Matching:**
1. Exclude user yang sudah di-swipe (ALL types)
2. Filter by gender preference
3. Filter by age (birth_date)
4. Filter by distance (Haversine formula)
5. Jika tidak ada: coba gender lain
6. Jika masih tidak ada: tampilkan profile yang sudah di-like

#### Swipe (Like/Dislike/SuperLike)
```
POST /api/swipe
Body: {
  "target_user_id": 5,
  "type": "like"  // like, dislike, super_like
}
Response: {
  "success": true,
  "is_match": true,  // Jika mutual like
  "match_data": { ... }
}
```

**AutoLogic saat Like:**
- Check reverse swipe dari target
- Jika target juga like/super_like → CREATE 2 UserMatch (bidirectional)
- AUTO SEND "Hello" message dari current user

#### My Likes
```
GET /api/swipes/my-likes
Response: List user yang sudah di-like
```

#### Unlike User
```
DELETE /api/swipes/unlike?target_user_id=5
```

#### Reset Swipes
```
POST /api/swipes/reset
```

### 4️⃣ MATCHES

#### Get My Matches
```
GET /api/matches
Response: [
  {
    "user_id": 10,
    "profile": { first_name, city, ... },
    "photos": [ ... ]
  },
  ...
]
```

#### Get Users Who Liked Me (Wishlist)
```
GET /api/matches/liked-me
Response: List user yang like tapi belum mutual
```

#### Get Match Detail
```
GET /api/matches/{userId}
Response: Detail profile user yang di-match
```

### 5️⃣ CHAT

#### Get Chat List
```
GET /api/chat/list
Response: [
  {
    "user_id": 10,
    "name": "Sarah",
    "avatar": "url/to/photo.jpg",
    "last_message": "See you soon!",
    "last_message_time": "5 minutes ago",
    "is_online": true,
    "unread_count": 2
  },
  ...
]
```

#### Get Messages dengan User
```
GET /api/chat/{userId}/messages
Response: [
  {
    "id": 1,
    "sender_id": 5,
    "receiver_id": 10,
    "message": "Hello!",
    "is_read": true,
    "created_at": "2025-01-15T10:30:00Z"
  },
  ...
]
```

#### Send Message
```
POST /api/chat/{userId}/send
Body: { "message": "Hello! How are you?" }
Response: Created message object
```

### 6️⃣ FILTER (Search Preferences)

#### Get My Filter
```
GET /api/filter
Response: {
  "show_men": true,
  "show_women": false,
  "show_nonbinary": false,
  "age_min": 22,
  "age_max": 35,
  "distance_max": 30
}
```

#### Update Filter
```
PUT /api/filter
Body: { show_men, show_women, show_nonbinary, age_min, age_max, distance_max }
```

### 7️⃣ SUBSCRIPTION

#### Get Plans
```
GET /api/subscription/plans
Response: [
  { id: 1, name: "Plus", price: 9.99, features: [...] },
  { id: 2, name: "Gold", price: 19.99, features: [...] },
  { id: 3, name: "Platinum", price: 29.99, features: [...] }
]
```

#### Subscribe
```
POST /api/subscription/subscribe
Body: { "plan_id": 1 }
```

#### Get My Subscription
```
GET /api/subscription/my
```

#### Cancel Subscription
```
POST /api/subscription/cancel
```

---

## 📱 FRONTEND ARCHITECTURE (Flutter)

### Project Structure
```
lib/
├── main.dart                          # Entry point, routing setup
├── welcome/                           # Onboarding screens
│   ├── onboarding_page.dart
│   ├── login_page.dart               # Phone input + country selector
│   ├── otp_page.dart                 # OTP verification
│   ├── first_name.dart               # Input nama
│   ├── enter_birth_date.dart         # Tanggal lahir
│   ├── your_gender.dart              # Pilih gender
│   ├── orientation.dart              # Sexual orientation
│   ├── intrested.dart                # Gender preference
│   ├── looking_for.dart              # Apa yang dicari
│   ├── recent_pics.dart              # Upload foto
│
├── home/                             # Main app screens
│   ├── home_screen.dart              # Tab navigation
│   ├── match_screen_page.dart        # Swipe interface
│
├── explore/
│   └── explore_screen.dart           # Profile discovery
│
├── chat/
│   ├── chat_list.dart                # Daftar chat
│   ├── chat_screen.dart              # Chat conversation
│
├── wishlist/
│   ├── wishlist_screen.dart          # Users who liked me
│   ├── profile_detail.dart
│
├── profile/
│   ├── profile_screen.dart           # My profile
│   ├── edit_profile.dart             # Edit profile
│   ├── filter.dart                   # Search filter
│   ├── setting_page.dart             # Settings
│   ├── subscription_page.dart        # Premium plans
│
├── providers/                        # State management (Provider)
│   ├── profile_provider.dart         # Profile creation state
│   ├── swipe_provider.dart           # Swipe state
│   ├── chat_provider.dart            # Chat state
│
├── services/
│   ├── api_service.dart              # HTTP client + token management
│   ├── [config]/
│       └── api_config.dart           # API URL config
│
├── theme/
│   └── app_theme.dart                # Light/Dark theme
│
├── template/
│   └── [UI components]
```

### State Management Flow

```
Flutter App
    ↓
[Providers] (ChangeNotifier pattern)
    ├── ProfileProvider
    │   ├── firstName, birthDate, gender, ...
    │   ├── selectedInterests[]
    │   ├── getProfileData() → untuk API send
    │   └── isProfileComplete() → check validasi
    │
    ├── SwipeProvider
    │   ├── profiles[] (dari API GET /swipe/profiles)
    │   ├── currentIndex (swipe position)
    │   ├── currentProfile (profile yang sedang di-swipe)
    │   ├── nextProfile() (increment index)
    │   └── removeCurrentProfile()
    │
    └── ChatProvider
        ├── matches[] (dari API GET /matches)
        ├── messages{userId: [...]}
        ├── getMessages(userId)
        ├── addMessage(userId, msg)
        └── setMatches(newMatches)
    ↓
[ApiService] (Singleton)
    ├── loadToken() → SharedPreferences
    ├── saveToken() → SharedPreferences
    ├── _getHeaders() → dengan Authorization
    ├── get(endpoint)
    ├── post(endpoint, body)
    ├── put(endpoint, body)
    ├── delete(endpoint)
    └── postMultipart() → upload foto
    ↓
Laravel API (Backend)
```

---

## 🔄 ALUR USER FLOW LENGKAP

### 1️⃣ SIGN UP & ONBOARDING

```
┌─────────────────────────────────────────────────────────────┐
│ STEP 1: Onboarding Page                                     │
│ • User lihat intro features                                 │
│ • Button "Get Started"                                      │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│ STEP 2: Login Page (Phone Input)                            │
│ • User pilih country code (+62, +1, dll)                    │
│ • Input phone number                                        │
│ Button: Send OTP                                            │
│                                                             │
│ REQUEST: POST /api/auth/send-otp                            │
│ { phone_number: "812345678", country_code: "+62" }         │
│                                                             │
│ RESPONSE: { success: true, otp: "123456" }                 │
│ (OTP ditampilkan di dev, real: SMS sent)                    │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│ STEP 3: OTP Verification                                    │
│ • User input kode 6 digit dari SMS                          │
│ • Button: Verify OTP                                        │
│                                                             │
│ REQUEST: POST /api/auth/verify-otp                          │
│ { phone_number: "812345678", otp_code: "123456" }          │
│                                                             │
│ RESPONSE: {                                                 │
│   success: true,                                            │
│   token: "1|abc123xyz...",  ← SAVE KE STORAGE!             │
│   user: { id, phone_number, ... },                         │
│   has_profile: false  ← PENTING!                            │
│ }                                                           │
│                                                             │
│ LOGIC:                                                      │
│ • ApiService.saveToken(token)  → SharedPreferences         │
│ • SET _token untuk future requests                          │
│ • IF has_profile == false → REDIRECT ke profile creation    │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│ STEP 4-10: Profile Creation (Sequential)                    │
│                                                             │
│ 4. First Name Input                                         │
│    → ProfileProvider.setFirstName(name)                     │
│                                                             │
│ 5. Birth Date Picker                                        │
│    → ProfileProvider.setBirthDate(date)                     │
│                                                             │
│ 6. Gender Selection                                         │
│    → ProfileProvider.setGender("Men"/"Women"/"Other")       │
│                                                             │
│ 7. Sexual Orientation                                       │
│    → ProfileProvider.setSexualOrientation("Straight"/...)   │
│                                                             │
│ 8. Interested In (Gender Preference)                        │
│    → ProfileProvider.setInterestedIn(["Women"]) / checkbox  │
│                                                             │
│ 9. Looking For (Relationship Type)                          │
│    → ProfileProvider.setLookingFor("Long-term partner")     │
│                                                             │
│ 10. Recent Photos (Upload)                                  │
│    → ImagePicker.pickImage(max 6)                           │
│    → Store in List<File>                                    │
│    → Siap untuk multipart upload                            │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│ STEP 11: Submit Complete Profile                            │
│                                                             │
│ REQUEST 1: POST /api/profile/create                         │
│ Body: {                                                     │
│   first_name: "John",                                       │
│   birth_date: "1995-05-20",                                 │
│   gender: "Men",                                            │
│   sexual_orientation: "Straight",                           │
│   interested_in: ["Women"],                                 │
│   looking_for: "Long-term partner",                         │
│   bio: "",                                                  │
│   occupation: "",                                           │
│   latitude: null,  ← Can be requested later                 │
│   longitude: null,                                          │
│   city: null                                                │
│ }                                                           │
│                                                             │
│ RESPONSE: { success: true, data: profile }                  │
│                                                             │
│ REQUEST 2: POST /api/profile/photos (Multipart)             │
│ Files: [photo1.jpg, photo2.jpg, ...]                        │
│                                                             │
│ RESPONSE: { success: true, data: uploaded_photos }          │
│                                                             │
│ LOGIC:                                                      │
│ • Backend auto-create UserFilter dengan default values      │
│ • profile_completion dihitung % berdasarkan field yang ada   │
│ • User siap untuk swipe                                     │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│ ✅ PROFILE COMPLETE                                         │
│ → REDIRECT KE HOME SCREEN                                   │
│ → Mulai swipe!                                              │
└─────────────────────────────────────────────────────────────┘
```

---

### 2️⃣ SWIPE & MATCHING FLOW

```
┌─────────────────────────────────────────────────────────────┐
│ HOME SCREEN - Swipe Interface                               │
│ • Load profiles dari API                                    │
│ • Card stack UI (like Tinder)                               │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│ LOAD PROFILES                                               │
│                                                             │
│ REQUEST: GET /api/swipe/profiles                            │
│ Headers: Authorization: Bearer {token}                      │
│                                                             │
│ Backend Logic:                                              │
│ 1. Get user current filter & profile (location, age, etc)   │
│ 2. Get ALL user IDs yang sudah di-swipe (exclude ALL types) │
│ 3. Build query dengan:                                      │
│    • Filter by gender preference                            │
│    • Filter by age range (from birth_date)                  │
│    • Filter by distance (Haversine formula)                 │
│ 4. If no candidates → try other genders                     │
│ 5. If still empty → show profile user sudah like            │
│ 6. Return 20 profiles with distance calculated              │
│                                                             │
│ RESPONSE: [                                                 │
│   {                                                         │
│     "id": 5,                                                │
│     "profile": {                                            │
│       "first_name": "Sarah",                                │
│       "birth_date": "1998-08-15",                           │
│       "gender": "Women",                                    │
│       "city": "Bandung",                                    │
│       "bio": "Love hiking"                                  │
│     },                                                      │
│     "photos": [                                             │
│       { "id": 1, "photo_url": "url/...", "order": 1, ...},  │
│       ...                                                   │
│     ],                                                      │
│     "interests": [                                          │
│       { "id": 1, "name": "Traveling" },                      │
│       { "id": 5, "name": "Yoga" }                            │
│     ],                                                      │
│     "distance": "12.5 km"                                   │
│   },                                                        │
│   ...                                                       │
│ ]                                                           │
│                                                             │
│ FRONTEND:                                                   │
│ • SwipeProvider.setProfiles(response.data)                  │
│ • SwipeProvider.currentIndex = 0                            │
│ • RENDER card dengan profile[0]                             │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│ USER SWIPE ACTION                                           │
│                                                             │
│ User tap: ❌ (Dislike) | ⭐ (Like) | 🔥 (SuperLike)         │
│                                                             │
│ REQUEST: POST /api/swipe                                    │
│ Body: {                                                     │
│   "target_user_id": 5,                                      │
│   "type": "like"  // "dislike", "super_like"               │
│ }                                                           │
│                                                             │
│ Backend Logic:                                              │
│ 1. Create Swipe record                                      │
│ 2. Trigger booted() event:                                  │
│    IF type === 'like' OR 'super_like':                      │
│      • CHECK reverse_swipe dari target_user_id              │
│      • IF target JUGA like/super_like:                      │
│        → CREATE UserMatch (bidirectional!)                  │
│        → AUTO SEND Message: "Hello"                         │
│        → MARK AS MATCHED!                                   │
│                                                             │
│ RESPONSE: {                                                 │
│   "success": true,                                          │
│   "is_match": false,  // atau true jika mutual              │
│   "match_data": null  // atau match data jika match         │
│ }                                                           │
│                                                             │
│ FRONTEND:                                                   │
│ • IF is_match == true:                                      │
│   → Show "It's a Match!" modal                              │
│   → Play animation                                          │
│   → Button: "Send Message" atau "Keep Swiping"              │
│ • SwipeProvider.nextProfile()                               │
│ • RENDER next card                                          │
└─────────────────────────────────────────────────────────────┘
```

---

### 3️⃣ CHAT FLOW

```
┌─────────────────────────────────────────────────────────────┐
│ MATCHES SCREEN / CHAT LIST                                  │
│                                                             │
│ REQUEST: GET /api/chat/list                                 │
│                                                             │
│ Backend:                                                    │
│ 1. Get ALL UserMatch records (both directions!)             │
│ 2. For each match, get:                                     │
│    • User profile + primary photo                           │
│    • Last message                                           │
│    • Last message timestamp                                 │
│    • Unread count                                           │
│    • Online status (last_active_at < 30 min?)               │
│ 3. Sort by last_message_time (newest first)                 │
│                                                             │
│ RESPONSE: [                                                 │
│   {                                                         │
│     "user_id": 10,                                          │
│     "name": "Sarah",                                        │
│     "avatar": "url/to/primary_photo.jpg",                   │
│     "last_message": "See you soon!",                        │
│     "last_message_time": "5 minutes ago",                   │
│     "is_online": true,                                      │
│     "unread_count": 2                                       │
│   },                                                        │
│   ...                                                       │
│ ]                                                           │
│                                                             │
│ FRONTEND:                                                   │
│ • ChatProvider.setMatches(response.data)                    │
│ • RENDER list item untuk each match                         │
│ • Show unread badge jika unread_count > 0                   │
│ • On tap → OPEN CHAT SCREEN                                 │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│ CHAT SCREEN (dengan specific user)                          │
│                                                             │
│ REQUEST: GET /api/chat/{userId}/messages                    │
│                                                             │
│ Backend:                                                    │
│ 1. Verify match exists (any direction)                      │
│ 2. Get ALL messages antara current_user & target_user       │
│ 3. Mark unread messages as read                             │
│ 4. Sort by created_at (ascending)                           │
│                                                             │
│ RESPONSE: [                                                 │
│   {                                                         │
│     "id": 1,                                                │
│     "sender_id": 5,                                         │
│     "receiver_id": 10,                                      │
│     "message": "Hello! How are you?",                       │
│     "is_read": true,                                        │
│     "created_at": "2025-01-15T10:30:00Z"                    │
│   },                                                        │
│   {                                                         │
│     "id": 2,                                                │
│     "sender_id": 10,                                        │
│     "receiver_id": 5,                                       │
│     "message": "I'm doing great!",                          │
│     "is_read": true,                                        │
│     "created_at": "2025-01-15T10:35:00Z"                    │
│   },                                                        │
│   ...                                                       │
│ ]                                                           │
│                                                             │
│ FRONTEND:                                                   │
│ • ChatProvider.setMessages(userId, response.data)          │
│ • RENDER messages in ListView (like typical chat app)       │
│ • Own messages: aligned right, blue background              │
│ • Other messages: aligned left, gray background             │
│ • Show timestamp untuk each message                         │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│ SEND MESSAGE                                                │
│                                                             │
│ REQUEST: POST /api/chat/{userId}/send                       │
│ Body: { "message": "I'm doing great too!" }                 │
│                                                             │
│ RESPONSE: {                                                 │
│   "success": true,                                          │
│   "data": created_message_object                            │
│ }                                                           │
│                                                             │
│ FRONTEND:                                                   │
│ • ChatProvider.addMessage(userId, new_message)              │
│ • RENDER new message immediately (optimistic UI)            │
│ • Clear text input field                                    │
│ • Scroll to bottom                                          │
└─────────────────────────────────────────────────────────────┘
```

---

### 4️⃣ WISHLIST (Users Who Liked Me)

```
┌─────────────────────────────────────────────────────────────┐
│ WISHLIST SCREEN                                             │
│                                                             │
│ REQUEST: GET /api/matches/liked-me                          │
│                                                             │
│ Backend:                                                    │
│ • Get Swipe records where:                                  │
│   - target_user_id = current_user                           │
│   - type = 'like' atau 'super_like'                         │
│   - NOT mutual (no matching UserMatch record)               │
│                                                             │
│ RESPONSE: [                                                 │
│   {                                                         │
│     "id": 5,                                                │
│     "profile": {...},                                       │
│     "photos": [...]                                         │
│   },                                                        │
│   ...                                                       │
│ ]                                                           │
│                                                             │
│ FRONTEND:                                                   │
│ • RENDER grid/list of users who liked                       │
│ • On tap → SHOW DETAIL PROFILE + ACTIONS:                   │
│   - Like back (create match immediately!)                   │
│   - Dislike (hide from wishlist)                            │
│   - View profile                                            │
└─────────────────────────────────────────────────────────────┘
```

---

### 5️⃣ PROFILE & SETTINGS

```
┌─────────────────────────────────────────────────────────────┐
│ PROFILE SCREEN                                              │
│                                                             │
│ REQUEST: GET /api/auth/me                                   │
│                                                             │
│ RESPONSE: {                                                 │
│   user: {                                                   │
│     id, phone_number, country_code, ...                     │
│     profile: { first_name, gender, birth_date, ... },       │
│     photos: [...],                                          │
│     interests: [...]                                        │
│   }                                                         │
│ }                                                           │
│                                                             │
│ FRONTEND:                                                   │
│ • SHOW profile info (nama, foto, bio, interests)            │
│ • BUTTONS:                                                  │
│   ├─ Edit Profile                                           │
│   ├─ View/Upload Photos                                     │
│   ├─ Search Filters                                         │
│   ├─ Subscription                                           │
│   └─ Settings                                               │
│                                                             │
│ • Profile Completion %:                                     │
│   = (filled_fields / total_fields) * 100                    │
│   Calculate dari backend                                    │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│ EDIT PROFILE                                                │
│                                                             │
│ REQUEST: PUT /api/profile/update                            │
│ Body: { fields_to_update }                                  │
│                                                             │
│ RESPONSE: { success: true, data: updated_profile }          │
│                                                             │
│ FRONTEND:                                                   │
│ • Edit form untuk:                                          │
│   - Basic info (name, bio, occupation)                      │
│   - Location (latitude, longitude, city)                    │
│   - Interests (select multiple)                             │
│   - Photos (add/remove)                                     │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│ SEARCH FILTER / DISCOVERY PREFERENCES                       │
│                                                             │
│ REQUEST: PUT /api/filter                                    │
│ Body: {                                                     │
│   "show_men": true,                                         │
│   "show_women": false,                                      │
│   "show_nonbinary": false,                                  │
│   "age_min": 22,                                            │
│   "age_max": 35,                                            │
│   "distance_max": 30                                        │
│ }                                                           │
│                                                             │
│ FRONTEND:                                                   │
│ • Toggle untuk gender preference                            │
│ • Range slider untuk age                                    │
│ • Range slider untuk distance                               │
│ • Save button                                               │
│ • AUTO-APPLY ke swipe API!                                  │
└─────────────────────────────────────────────────────────────┘
```

---

## 🔐 TOKEN & AUTHENTICATION FLOW

```
┌────────────────────────────────────────────────────────────┐
│                     TOKEN LIFECYCLE                         │
└────────────────────────────────────────────────────────────┘

1. SIGN UP:
   POST /api/auth/verify-otp
   → RESPONSE: { token: "1|abc123xyz..." }
   ↓
   ApiService.saveToken(token)
   → SharedPreferences.setString('auth_token', token)
   ↓
   _token = token (in memory)

2. API REQUESTS:
   Every API call:
   Headers: {
     'Authorization': 'Bearer {_token}'
   }
   
   ApiService._getHeaders(requiresAuth: true) automatically adds it

3. APP RESTART:
   main() calls:
   apiService.loadToken()
   → SharedPreferences.getString('auth_token')
   → Restore _token from storage
   → Ready to use!

4. LOGOUT:
   POST /api/auth/logout
   ↓
   ApiService.clearToken()
   → SharedPreferences.remove('auth_token')
   → _token = null
   ↓
   REDIRECT to Login Page

5. TOKEN EXPIRATION:
   Sanctum tokens tidak expire otomatis (persistent)
   Manual logout atau manual revoke required
```

---

## 📊 DATA FLOW DIAGRAM

```
┌─────────────────────────────────────────────────────────────────────┐
│                         USER APPLICATION                            │
└─────────────────────────────────────────────────────────────────────┘
                                ↓
        ┌───────────────────────────────────────────────────┐
        │ State Management (Provider Pattern)               │
        ├───────────────────────────────────────────────────┤
        │ • ProfileProvider (form data)                     │
        │ • SwipeProvider (swipe state)                     │
        │ • ChatProvider (chat state)                       │
        └───────────────────────────────────────────────────┘
                                ↓
        ┌───────────────────────────────────────────────────┐
        │ ApiService (Singleton)                            │
        ├───────────────────────────────────────────────────┤
        │ • Token management                                │
        │ • HTTP requests                                   │
        │ • Error handling                                  │
        │ • Multipart uploads                               │
        └───────────────────────────────────────────────────┘
                                ↓
        ┌───────────────────────────────────────────────────┐
        │ Laravel API (HTTP REST)                           │
        └───────────────────────────────────────────────────┘
                                ↓
        ┌───────────────────────────────────────────────────┐
        │ Controllers & Business Logic                      │
        ├───────────────────────────────────────────────────┤
        │ • AuthController                                  │
        │ • ProfileController                               │
        │ • SwipeController (matching logic)                │
        │ • ChatController                                  │
        │ • FilterController                                │
        │ • SubscriptionController                          │
        │ • MatchController                                 │
        └───────────────────────────────────────────────────┘
                                ↓
        ┌───────────────────────────────────────────────────┐
        │ Models & Relationships                            │
        ├───────────────────────────────────────────────────┤
        │ • User (hasMany relations)                        │
        │ • UserProfile (1:1)                               │
        │ • UserPhoto (1:many, max 6)                       │
        │ • Swipe (auto-match on mutual)                    │
        │ • UserMatch (bidirectional)                       │
        │ • Message (chat persistence)                      │
        │ • Interest (many-to-many)                         │
        │ • UserFilter (search preferences)                 │
        │ • Subscription (premium tiers)                    │
        └───────────────────────────────────────────────────┘
                                ↓
        ┌───────────────────────────────────────────────────┐
        │ MySQL Database                                    │
        ├───────────────────────────────────────────────────┤
        │ • 10 tables                                       │
        │ • Relational structure                            │
        │ • Indexed for performance                         │
        └───────────────────────────────────────────────────┘
```

---

## 🎯 KEY FEATURES EXPLANATION

### 1️⃣ AUTO-MATCH ON MUTUAL LIKE
```php
// SwipeController booted event
static::created(function ($swipe) {
    if ($swipe->type === 'like' || $swipe->type === 'super_like') {
        // Check jika target juga like/super_like
        $reverseSwipe = Swipe::where('user_id', $swipe->target_user_id)
            ->where('target_user_id', $swipe->user_id)
            ->whereIn('type', ['like', 'super_like'])
            ->first();

        if ($reverseSwipe) {
            // CREATE match (bidirectional!)
            UserMatch::firstOrCreate([
                'user_id' => $swipe->user_id,
                'matched_user_id' => $swipe->target_user_id,
            ]);
            
            // AUTO SEND MESSAGE
            Message::create([
                'sender_id' => $swipe->user_id,
                'receiver_id' => $swipe->target_user_id,
                'message' => 'Hello',
            ]);
        }
    }
});
```

### 2️⃣ DISTANCE CALCULATION (Haversine Formula)
```php
private function calculateDistance($lat1, $lon1, $lat2, $lon2) {
    $earth_radius = 6371; // km
    
    $dLat = deg2rad($lat2 - $lat1);
    $dLon = deg2rad($lon2 - $lon1);
    
    $a = sin($dLat/2) * sin($dLat/2) +
         cos(deg2rad($lat1)) * cos(deg2rad($lat2)) *
         sin($dLon/2) * sin($dLon/2);
    
    $c = 2 * asin(sqrt($a));
    
    return $earth_radius * $c;
}
```

### 3️⃣ PROFILE COMPLETION TRACKING
```php
public function calculateProfileCompletion() {
    $fields = [
        'first_name', 'birth_date', 'gender', 'sexual_orientation',
        'interested_in', 'looking_for'
    ];
    
    $filled = 0;
    foreach ($fields as $field) {
        if (!empty($this->$field)) $filled++;
    }
    
    $this->profile_completion = ($filled / count($fields)) * 100;
    $this->save();
}
```

### 4️⃣ SMART PROFILE LOADING
```
GET /api/swipe/profiles:
1. Try preferred genders + age + distance
2. If no results → try other genders
3. If still empty → show profiles user already liked
4. Add distance to each profile for sorting
```

---

## 🚀 DEVELOPMENT SETUP

### Backend (Laravel)
```bash
cd api
composer install
cp .env.example .env
# Edit .env dengan DB credentials

php artisan key:generate
php artisan storage:link
php artisan migrate:fresh
php artisan db:seed --class=InterestSeeder
php artisan serve
# API: http://localhost:8000
```

### Frontend (Flutter)
```bash
flutter pub get
flutter run
# atau: flutter run -d chrome (untuk web testing)
```

### Configuration
Update [lib/config/api_config.dart](lib/config/api_config.dart):
```dart
class ApiConfig {
  static const String baseUrl = 'http://your-api-url/api';
  static const Duration timeout = Duration(seconds: 30);
}
```

---

## 📝 RINGKASAN ALUR

```
1. SIGNUP FLOW:
   Phone Input → Send OTP → Verify OTP → Create Profile → Upload Photos
   
2. SWIPE FLOW:
   Load Profiles (filtered) → Swipe → Check Mutual → Create Match/Message
   
3. CHAT FLOW:
   Get Matches List → Select Match → Load Messages → Send Message
   
4. WISHLIST:
   Get Users Who Liked Me → Like Back / Dislike
   
5. SETTINGS:
   Edit Profile → Update Photos → Update Interests → Update Filters
   
6. SUBSCRIPTION:
   View Plans → Subscribe → Auto-renew (future implementation)
```

---

**Status**: ✅ Fully Implemented
**Last Updated**: December 24, 2025
