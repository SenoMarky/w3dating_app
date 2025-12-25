# LAPORAN UTS
## Implementasi Aplikasi Dating dengan Flutter dan Laravel

**Nama Aplikasi:** W3 Dating App  
**Mata Kuliah:** Teknologi Informasi  
**Tipe Laporan:** Studi Kasus Implementasi REST API + Flutter  
**Tanggal:** Desember 2025

---

## 📋 DAFTAR ISI

1. [Pendahuluan](#pendahuluan)
2. [Persiapan & Setup](#persiapan--setup)
3. [Analisis Sistem](#analisis-sistem)
4. [Implementasi Autentikasi](#implementasi-autentikasi)
5. [Implementasi Data & Relasi](#implementasi-data--relasi)
6. [Implementasi CRUD](#implementasi-crud)
7. [Tampilan UI & Navigasi](#tampilan-ui--navigasi)
8. [Penggunaan AI](#penggunaan-ai)
9. [File Konfigurasi (ENV)](#file-konfigurasi-env)
10. [Kesimpulan & Cara Menjalankan](#kesimpulan--cara-menjalankan)

---

## 1. PENDAHULUAN {#pendahuluan}

### 1.1 Latar Belakang & Tujuan Aplikasi

**W3 Dating App** adalah aplikasi mobile dating berbasis Flutter yang memungkinkan pengguna untuk:
- Membuat akun dengan email dan password
- Mengunggah foto profil (maksimal 6 foto)
- Melihat profil pengguna lain
- Melakukan like/swipe ke profil yang menarik
- Melakukan chat dengan pengguna yang berhasil match
- Mengatur filter pencarian (usia, jarak lokasi)

### 1.2 Studi Kasus

Aplikasi ini menggunakan arsitektur **client-server** dengan:
- **Frontend**: Flutter (Android/iOS)
- **Backend**: Laravel 11 (REST API)
- **Database**: MySQL
- **Autentikasi**: JWT Token (Sanctum)
- **Enkripsi Password**: Bcrypt

### 1.3 Alasan Pemilihan Stack Teknologi

| Komponen | Teknologi | Alasan |
|----------|-----------|--------|
| Frontend | Flutter | Cross-platform, UI menarik, performa tinggi |
| Backend | Laravel | Framework matang, built-in security, mudah maintenance |
| Database | MySQL | Reliable, mudah relasi one-to-many, support JSON |
| Auth | Sanctum | Token-based, stateless, cocok untuk API |

---

## 2. PERSIAPAN & SETUP {#persiapan--setup}

### 2.1 Teknologi yang Digunakan

```
Frontend:
- Flutter 3.x
- Provider (state management)
- CachedNetworkImage (image caching)
- ImagePicker (select photos)
- SharedPreferences (local storage)

Backend:
- Laravel 11
- MySQL 5.7+
- Composer 2.x
- PHP 8.1+

Tools:
- VS Code
- Android Studio / XCode
- Postman (API testing)
```

### 2.2 Setup Backend (Laravel)

#### 2.2.1 Inisialisasi Project

```bash
# Install Laravel via Composer
composer create-project laravel/laravel w3dating-api

# Navigate to project
cd w3dating-api

# Install dependencies
composer install
```

#### 2.2.2 Konfigurasi Database

File `.env`:
```
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=w3dating
DB_USERNAME=root
DB_PASSWORD=
```

#### 2.2.3 Migrasi Database

```bash
# Run migrations
php artisan migrate

# Seed data (optional)
php artisan db:seed
```

**Tabel yang dibuat:**
- `users` - Data user (email, password, is_active)
- `user_profiles` - Detail profile (nama, usia, gender, bio)
- `user_photos` - Foto profil (one-to-many dengan users)
- `user_filters` - Preferensi pencarian (usia, jarak)
- `swipes` - Data like/pass
- `matches` - Data matching
- `messages` - Chat messages
- `subscriptions` - Paket berlangganan

#### 2.2.4 Install Sanctum (JWT Authentication)

```bash
# Install Sanctum
composer require laravel/sanctum

# Publish Sanctum config
php artisan vendor:publish --provider="Laravel\Sanctum\SanctumServiceProvider"

# Run migrations untuk personal_access_tokens
php artisan migrate
```

#### 2.2.5 Jalankan Server

```bash
php artisan serve --host=0.0.0.0 --port=8000
```

Server akan jalan di `http://localhost:8000` atau `http://your-ip:8000`

### 2.3 Setup Frontend (Flutter)

#### 2.3.1 Inisialisasi Project

```bash
# Create Flutter project
flutter create w3dating_app

# Navigate to project
cd w3dating_app

# Get dependencies
flutter pub get
```

#### 2.3.2 Dependencies yang Digunakan

`pubspec.yaml`:
```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.0.0
  cached_network_image: ^3.2.0
  image_picker: ^0.8.0
  shared_preferences: ^2.0.0
  http: ^0.13.0
  intl: ^0.17.0

dev_dependencies:
  flutter_test:
    sdk: flutter
```

#### 2.3.3 Struktur Folder Flutter

```
lib/
├── main.dart                 # Entry point
├── config/
│   └── api_config.dart      # Base URL API
├── services/
│   └── api_service.dart     # HTTP client
├── providers/
│   ├── profile_provider.dart
│   ├── swipe_provider.dart
│   └── chat_provider.dart
├── welcome/
│   ├── login_page.dart
│   ├── register_page.dart
│   └── onboarding_page.dart
├── home/
│   ├── home_screen.dart
│   └── main_navigation.dart
├── profile/
│   ├── profile_screen.dart
│   ├── edit_profile.dart
│   └── setting_page.dart
├── explore/
│   └── explore_screen.dart
├── chat/
│   └── chat_screen.dart
├── wishlist/
│   └── wishlist_screen.dart
└── theme/
    └── app_theme.dart
```

#### 2.3.4 Konfigurasi API Base URL

`lib/config/api_config.dart`:
```dart
class ApiConfig {
  // Sesuaikan dengan IP lokal Anda
  static const String baseUrl = 'http://10.0.2.2:8000/api';
  
  // Untuk device fisik, gunakan IP lokal:
  // static const String baseUrl = 'http://192.168.x.x:8000/api';
}
```

---

## 3. ANALISIS SISTEM {#analisis-sistem}

### 3.1 Diagram Relasi Database

#### 3.1.1 Entity Relationship Diagram (ERD)

```
┌──────────────────────┐
│      USERS           │
├──────────────────────┤
│ id (PK)              │
│ email                │
│ password (hashed)    │
│ country_code         │
│ phone_number         │
│ is_active            │
│ last_active_at       │
│ created_at           │
│ updated_at           │
└──────────────────────┘
         │
         │ (1:M)
         │
    ┌────────────────────────┐
    │   USER_PROFILES        │
    ├────────────────────────┤
    │ id (PK)                │
    │ user_id (FK) ←──────┐  │
    │ first_name           │  │
    │ birth_date           │  │
    │ gender               │  │
    │ sexual_orientation   │  │
    │ bio                  │  │
    │ city                 │  │
    │ profile_completion   │  │
    │ created_at           │  │
    │ updated_at           │  │
    └────────────────────────┘

         │
         │ (1:M)
         │
    ┌──────────────────────┐
    │   USER_PHOTOS        │
    ├──────────────────────┤
    │ id (PK)              │
    │ user_id (FK) ←─────┐ │
    │ photo_url            │ │
    │ order                │ │
    │ is_primary           │ │
    │ created_at           │ │
    │ updated_at           │ │
    └──────────────────────┘
```

**Relasi:**
- **users (1) → user_profiles (M)**: Satu user punya satu profile
- **users (1) → user_photos (M)**: Satu user bisa punya banyak foto (maksimal 6)

### 3.2 Alur Autentikasi

```
┌─────────────────────────────────────────────────────────┐
│ REGISTER                                                │
├─────────────────────────────────────────────────────────┤
│ 1. User input email & password                          │
│ 2. Flutter kirim ke /auth/register                      │
│ 3. Backend hash password (Bcrypt)                       │
│ 4. Simpan ke tabel users                                │
│ 5. Return token JWT                                     │
│ 6. Flutter simpan token ke SharedPreferences            │
│ 7. Redirect ke profile setup                            │
└─────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────┐
│ LOGIN                                                   │
├─────────────────────────────────────────────────────────┤
│ 1. User input email & password                          │
│ 2. Flutter kirim ke /auth/login                         │
│ 3. Backend verifikasi password                          │
│ 4. Generate token Sanctum                               │
│ 5. Return token + user data                             │
│ 6. Flutter simpan token & redirect ke home              │
│ 7. Setiap request include header: Authorization: Bearer │
└─────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────┐
│ LOGOUT                                                  │
├─────────────────────────────────────────────────────────┤
│ 1. User tap logout button                               │
│ 2. Flutter kirim ke /auth/logout                        │
│ 3. Backend revoke token                                 │
│ 4. Flutter hapus token dari SharedPreferences           │
│ 5. Redirect ke onboarding/login page                    │
└─────────────────────────────────────────────────────────┘
```

### 3.3 Alur CRUD Profile

```
┌─────────────────────────────────────────────┐
│ CREATE PROFILE                              │
├─────────────────────────────────────────────┤
│ POST /profile/create                        │
│ Body: {first_name, birth_date, gender...}  │
│ Auth: Token required                        │
│ Response: {success: true, data: profile}    │
└─────────────────────────────────────────────┘

┌─────────────────────────────────────────────┐
│ READ PROFILE                                │
├─────────────────────────────────────────────┤
│ GET /profile/me                             │
│ Auth: Token required                        │
│ Response: {user, profile, photos}           │
└─────────────────────────────────────────────┘

┌──────────────────────────────────────────────┐
│ UPDATE PROFILE                               │
├──────────────────────────────────────────────┤
│ PUT /profile/update                          │
│ Body: {first_name, bio, city...}            │
│ Auth: Token required                         │
│ Response: {success: true, data: updated}     │
└──────────────────────────────────────────────┘

┌──────────────────────────────────────────────┐
│ UPLOAD PHOTOS (CREATE)                       │
├──────────────────────────────────────────────┤
│ POST /profile/photos                         │
│ Body: multipart/form-data (image files)      │
│ Auth: Token required                         │
│ Response: {success: true, data: photos}      │
└──────────────────────────────────────────────┘

┌──────────────────────────────────────────────┐
│ DELETE PHOTO                                 │
├──────────────────────────────────────────────┤
│ DELETE /profile/photos/{photoId}             │
│ Auth: Token required                         │
│ Response: {success: true}                    │
└──────────────────────────────────────────────┘
```

---

## 4. IMPLEMENTASI AUTENTIKASI {#implementasi-autentikasi}

### 4.1 Backend: User Model

`app/Models/User.php`:
```php
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, HasFactory;

    protected $fillable = [
        'email',
        'password',
        'phone_number',
        'country_code',
        'is_active',
    ];

    protected $hidden = [
        'password',
        'remember_token',
    ];

    // Relationship dengan UserProfile
    public function profile()
    {
        return $this->hasOne(UserProfile::class);
    }

    // Relationship dengan UserPhotos
    public function photos()
    {
        return $this->hasMany(UserPhoto::class);
    }

    // Relationship dengan UserFilter
    public function filter()
    {
        return $this->hasOne(UserFilter::class);
    }
}
```

### 4.2 Backend: Auth Controller

`app/Http/Controllers/Api/AuthController.php`:
```php
<?php

namespace App\Http\Controllers\Api;

use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

class AuthController extends BaseController
{
    // REGISTER
    public function register(Request $request)
    {
        $validated = $request->validate([
            'email' => 'required|email|unique:users',
            'password' => 'required|min:6',
        ]);

        // Create user
        $user = User::create([
            'email' => $validated['email'],
            'password' => Hash::make($validated['password']),
            'is_active' => true,
        ]);

        // Generate token
        $token = $user->createToken('auth_token')->plainTextToken;

        return $this->sendResponse([
            'user' => $user,
            'token' => $token,
        ], 'User registered successfully');
    }

    // LOGIN
    public function login(Request $request)
    {
        $credentials = $request->validate([
            'email' => 'required|email',
            'password' => 'required',
        ]);

        $user = User::where('email', $credentials['email'])->first();

        if (!$user || !Hash::check($credentials['password'], $user->password)) {
            return $this->sendError('Invalid credentials', [], 401);
        }

        $token = $user->createToken('auth_token')->plainTextToken;

        return $this->sendResponse([
            'user' => $user,
            'token' => $token,
        ], 'Login successful');
    }

    // GET CURRENT USER
    public function me(Request $request)
    {
        return $this->sendResponse($request->user(), 'User data retrieved');
    }

    // LOGOUT
    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();
        return $this->sendResponse([], 'Logged out successfully');
    }
}
```

### 4.3 Frontend: API Service

`lib/services/api_service.dart`:
```dart
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:w3dating_app/config/api_config.dart';

class ApiService {
  String? _token;

  // Load token dari SharedPreferences
  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
  }

  // Save token ke SharedPreferences
  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
    _token = token;
  }

  // REGISTER
  Future<Map<String, dynamic>> register(String email, String password) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body)['data'];
      await _saveToken(data['token']);
      return {'success': true, 'data': data};
    } else {
      return {'success': false, 'message': 'Register failed'};
    }
  }

  // LOGIN
  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body)['data'];
      await _saveToken(data['token']);
      return {'success': true, 'data': data};
    } else {
      return {'success': false, 'message': 'Login failed'};
    }
  }

  // LOGOUT
  Future<Map<String, dynamic>> logout() async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/auth/logout'),
      headers: _getHeaders(),
    );

    if (response.statusCode == 200) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
      _token = null;
      return {'success': true};
    } else {
      return {'success': false};
    }
  }

  // GET with authentication
  Future<Map<String, dynamic>> get(String endpoint) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}$endpoint'),
      headers: _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to fetch: ${response.statusCode}');
    }
  }

  // PUT with authentication
  Future<Map<String, dynamic>> put(String endpoint, Map<String, dynamic> body) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}$endpoint'),
      headers: _getHeaders(),
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to update: ${response.statusCode}');
    }
  }

  // POST with authentication
  Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> body) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}$endpoint'),
      headers: _getHeaders(),
      body: jsonEncode(body),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to post: ${response.statusCode}');
    }
  }

  // DELETE with authentication
  Future<Map<String, dynamic>> delete(String endpoint) async {
    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}$endpoint'),
      headers: _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to delete: ${response.statusCode}');
    }
  }

  // Build headers dengan token
  Map<String, String> _getHeaders() {
    return {
      'Content-Type': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    };
  }

  // Check apakah user sudah login
  bool get isAuthenticated => _token != null;
  String? get token => _token;
}
```

### 4.4 Frontend: Login Page

`lib/welcome/login_page_new.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:w3dating_app/services/api_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final ApiService _apiService = ApiService();
  bool _isLoading = false;

  Future<void> _handleLogin() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email and password required')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final result = await _apiService.login(
        _emailController.text,
        _passwordController.text,
      );

      if (result['success']) {
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/home');
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(result['message'] ?? 'Login failed')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 24),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _handleLogin,
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Login'),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Don\'t have account? '),
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/register'),
                  child: const Text('Register'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
```

---

## 5. IMPLEMENTASI DATA & RELASI {#implementasi-data--relasi}

### 5.1 Backend: Models dengan Relasi

#### 5.1.1 User Model (sudah ada di section 4.1)

#### 5.1.2 UserProfile Model

`app/Models/UserProfile.php`:
```php
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class UserProfile extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'first_name',
        'birth_date',
        'gender',
        'sexual_orientation',
        'interested_in',
        'looking_for',
        'bio',
        'occupation',
        'language',
        'latitude',
        'longitude',
        'city',
        'profile_completion',
    ];

    // Cast JSON
    protected $casts = [
        'interested_in' => 'array',
        'birth_date' => 'date',
    ];

    // Relationship dengan User
    public function user()
    {
        return $this->belongsTo(User::class);
    }
}
```

#### 5.1.3 UserPhoto Model

`app/Models/UserPhoto.php`:
```php
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class UserPhoto extends Model
{
    use HasFactory;

    protected $table = 'user_photos';
    protected $fillable = [
        'user_id',
        'photo_url',
        'order',
        'is_primary',
    ];

    // Relationship dengan User
    public function user()
    {
        return $this->belongsTo(User::class);
    }
}
```

### 5.2 Database Structure

#### 5.2.1 Users Table Migration

```php
// 2024_01_01_000001_create_users_table.php

Schema::create('users', function (Blueprint $table) {
    $table->id();
    $table->string('email')->unique();          // Email untuk login
    $table->string('password');                  // Password hashed
    $table->string('phone_number', 20)->unique();
    $table->string('country_code', 5)->default('+61');
    $table->boolean('is_active')->default(true);
    $table->timestamp('last_active_at')->nullable();
    $table->timestamps();

    $table->index('email');
    $table->index('is_active');
});
```

**Penjelasan:**
- `id`: Primary key
- `email`: Email unik untuk login
- `password`: Password ter-hash (Bcrypt)
- `phone_number`: Nomor telepon (optional)
- `is_active`: Status active/inactive
- `timestamps`: created_at, updated_at

#### 5.2.2 User_Profiles Table Migration

```php
// 2024_01_01_000002_create_user_profiles_table.php

Schema::create('user_profiles', function (Blueprint $table) {
    $table->id();
    $table->foreignId('user_id')->constrained()->onDelete('cascade');
    $table->string('first_name', 100);
    $table->date('birth_date');
    $table->enum('gender', ['Men', 'Women', 'Other']);
    $table->string('sexual_orientation', 50);
    $table->json('interested_in')->nullable();
    $table->string('looking_for')->nullable();
    $table->text('bio')->nullable();
    $table->string('occupation')->nullable();
    $table->string('language', 50)->default('English');
    $table->decimal('latitude', 10, 8)->nullable();
    $table->decimal('longitude', 11, 8)->nullable();
    $table->string('city', 100)->nullable();
    $table->integer('profile_completion')->default(0);
    $table->timestamps();

    $table->index('user_id');
    $table->index('gender');
    $table->index(['latitude', 'longitude']);
});
```

**Penjelasan:**
- `user_id` (FK): Foreign key ke tabel users (One-to-One)
- `first_name`: Nama depan user
- `birth_date`: Tanggal lahir untuk hitung age
- `gender`: Enum (Men/Women/Other)
- `interested_in`: JSON array [Men, Women]
- `bio`: Biodata/deskripsi
- `latitude, longitude`: Koordinat lokasi
- `profile_completion`: Persentase 0-100

#### 5.2.3 User_Photos Table Migration

```php
// 2024_01_01_000003_create_user_photos_table.php

Schema::create('user_photos', function (Blueprint $table) {
    $table->id();
    $table->foreignId('user_id')->constrained()->onDelete('cascade');
    $table->string('photo_url');                 // URL foto di storage
    $table->integer('order')->default(1);         // Order display (1-6)
    $table->boolean('is_primary')->default(false); // Flag foto utama
    $table->timestamps();

    $table->index('user_id');
    $table->index(['user_id', 'order']);
});
```

**Penjelasan:**
- `user_id` (FK): Foreign key ke users (One-to-Many)
- `photo_url`: Path foto disimpan di storage/public
- `order`: Urutan tampilan (1-6, max 6 foto)
- `is_primary`: Foto utama untuk thumbnail

### 5.3 Relasi One-to-Many dalam Kode

**In User Model:**
```php
// One User bisa punya banyak Photos
public function photos()
{
    return $this->hasMany(UserPhoto::class);
}
```

**Akses di Laravel:**
```php
$user = User::find(1);

// Get semua foto user
$photos = $user->photos;

// Get foto pertama
$firstPhoto = $user->photos()->first();

// Create foto baru
$user->photos()->create([
    'photo_url' => '/storage/photos/user-1-photo-1.jpg',
    'order' => 1,
    'is_primary' => true,
]);

// Delete foto
$user->photos()->where('id', $photoId)->delete();
```

---

## 6. IMPLEMENTASI CRUD {#implementasi-crud}

### 6.1 Backend: Profile Controller (CRUD)

`app/Http/Controllers/Api/ProfileController.php`:
```php
<?php

namespace App\Http\Controllers\Api;

use App\Models\UserProfile;
use App\Models\UserPhoto;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class ProfileController extends BaseController
{
    // READ: Get My Profile
    public function getMyProfile(Request $request)
    {
        $user = $request->user();
        $profile = $user->profile ?? [];
        $photos = $user->photos ?? [];

        return $this->sendResponse([
            'user' => $user,
            'profile' => $profile,
            'photos' => $photos,
            'age' => now()->diffInYears($profile['birth_date'] ?? now()),
        ], 'Profile retrieved');
    }

    // CREATE: Create Profile
    public function createProfile(Request $request)
    {
        $validated = $request->validate([
            'first_name' => 'required|string',
            'birth_date' => 'required|date',
            'gender' => 'required|in:Men,Women,Other',
            'sexual_orientation' => 'required|string',
        ]);

        $profile = $request->user()->profile()->create($validated);

        return $this->sendResponse($profile, 'Profile created');
    }

    // UPDATE: Update Profile (CRUD - Edit Profile)
    public function updateProfile(Request $request)
    {
        $validated = $request->validate([
            'first_name' => 'sometimes|string',
            'bio' => 'sometimes|string',
            'city' => 'sometimes|string',
            'occupation' => 'sometimes|string',
            'interested_in' => 'sometimes|array',
            'looking_for' => 'sometimes|string',
        ]);

        $profile = $request->user()->profile;

        if (!$profile) {
            return $this->sendError('Profile not found', [], 404);
        }

        // Update profile
        $profile->update($validated);

        // Calculate completion
        $completed = 0;
        if ($profile->first_name) $completed += 20;
        if ($profile->birth_date) $completed += 20;
        if ($profile->gender) $completed += 20;
        if ($profile->bio) $completed += 20;
        if ($request->user()->photos()->count() > 0) $completed += 20;

        $profile->update(['profile_completion' => $completed]);

        return $this->sendResponse($profile, 'Profile updated');
    }

    // CREATE: Upload Photos
    public function uploadPhotos(Request $request)
    {
        $request->validate([
            'photos.*' => 'required|image|max:2048',
        ]);

        $uploadedPhotos = [];

        foreach ($request->file('photos', []) as $index => $file) {
            // Save file ke storage
            $path = $file->store('public/photos');
            $url = Storage::url($path);

            // Create record di database
            $photo = $request->user()->photos()->create([
                'photo_url' => $url,
                'order' => $index + 1,
                'is_primary' => $index == 0,
            ]);

            $uploadedPhotos[] = $photo;
        }

        return $this->sendResponse($uploadedPhotos, 'Photos uploaded');
    }

    // DELETE: Delete Photo (CRUD - Delete)
    public function deletePhoto(Request $request, $photoId)
    {
        $photo = UserPhoto::where('user_id', $request->user()->id)
                          ->where('id', $photoId)
                          ->first();

        if (!$photo) {
            return $this->sendError('Photo not found', [], 404);
        }

        // Delete file dari storage
        Storage::delete(str_replace('/storage/', 'public/', $photo->photo_url));

        // Delete record dari database
        $photo->delete();

        return $this->sendResponse([], 'Photo deleted');
    }
}
```

### 6.2 Frontend: Edit Profile Implementation

`lib/profile/edit_profile.dart` (contoh CRUD):
```dart
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:w3dating_app/services/api_service.dart';
import 'dart:io';

class EditProfile extends StatefulWidget {
  const EditProfile({Key? key}) : super(key: key);

  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> {
  final ApiService _apiService = ApiService();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();

  List<File> _selectedPhotos = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final response = await _apiService.get('/profile/me');
      if (response['success']) {
        final profile = response['data']['profile'];
        setState(() {
          _firstNameController.text = profile['first_name'] ?? '';
          _bioController.text = profile['bio'] ?? '';
          _cityController.text = profile['city'] ?? '';
        });
      }
    } catch (e) {
      print('Error loading profile: $e');
    }
  }

  Future<void> _pickImages() async {
    final ImagePicker picker = ImagePicker();
    final List<XFile> images = await picker.pickMultiImage();

    setState(() {
      _selectedPhotos = images.map((img) => File(img.path)).toList();
    });
  }

  Future<void> _updateProfile() async {
    setState(() => _isLoading = true);

    try {
      // UPDATE profile data (name, bio, city)
      final updateResponse = await _apiService.put('/profile/update', {
        'first_name': _firstNameController.text,
        'bio': _bioController.text,
        'city': _cityController.text,
      });

      if (updateResponse['success']) {
        // If ada selected photos, upload
        if (_selectedPhotos.isNotEmpty) {
          // Note: Perlu modifikasi ApiService untuk support multipart
          // Ini pseudo-code
          await _uploadPhotos();
        }

        if (mounted) {
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile updated')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }

    setState(() => _isLoading = false);
  }

  Future<void> _uploadPhotos() async {
    // Implementation untuk upload file multipart
    // Perlu custom HTTP request
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // First Name
            TextField(
              controller: _firstNameController,
              decoration: InputDecoration(
                labelText: 'First Name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Bio
            TextField(
              controller: _bioController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Bio',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // City
            TextField(
              controller: _cityController,
              decoration: InputDecoration(
                labelText: 'City',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Photo Upload
            ElevatedButton.icon(
              onPressed: _pickImages,
              icon: const Icon(Icons.add_photo_alternate),
              label: const Text('Add Photos'),
            ),
            const SizedBox(height: 12),

            // Show selected photos
            if (_selectedPhotos.isNotEmpty)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _selectedPhotos.map((photo) {
                  return Image.file(
                    photo,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                  );
                }).toList(),
              ),
            const SizedBox(height: 24),

            // Save button
            ElevatedButton(
              onPressed: _isLoading ? null : _updateProfile,
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _bioController.dispose();
    _cityController.dispose();
    super.dispose();
  }
}
```

---

## 7. TAMPILAN UI & NAVIGASI {#tampilan-ui--navigasi}

### 7.1 Alur Navigasi

```
┌──────────────────────┐
│   Splash / Loading   │
└──────────┬───────────┘
           │
           ├─ Token ada? ──Yes──→ /home (Main App)
           │
           └─ No ──→ /onboarding (Get Started)
                           │
                     ┌─────┴─────┐
                     │           │
                  /login      /register
                     │           │
                     └─────┬─────┘
                           │
                       /home (IndexedStack)
                           │
        ┌──────────┬────────┼────────┬──────────┐
        │          │        │        │          │
      /home    /explore /wishlist  /chat   /profile
        │          │        │        │          │
        └──────────┴────────┴────────┴──────────┘
                           │
                ┌──────────┼──────────┐
                │          │          │
           /edit_profile /setting /subscription
                │          │          │
                └──────────┴──────────┘
```

### 7.2 Struktur Navigation

`lib/main.dart` (Route Configuration):
```dart
MaterialApp(
  routes: {
    '/onboarding': (ctx) => const OnboardingPage(),
    '/login': (ctx) => const LoginPage(),
    '/register': (ctx) => const RegisterPage(),
    '/home': (ctx) => const MainNavigation(),
    '/profile': (ctx) => const MainNavigation(),
  },
  onGenerateRoute: (settings) {
    // Routes dengan custom slide transition
    if (settings.name == '/edit_profile') {
      return SlidePageRoute(
        builder: (ctx) => const EditProfile(),
      );
    }
    // ... other routes
  },
)
```

### 7.3 Main Navigation (IndexedStack)

`lib/home/main_navigation.dart`:
```dart
class MainNavigation extends StatefulWidget {
  const MainNavigation({Key? key}) : super(key: key);

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack: Hanya switch index, tidak rebuild halaman
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          HomeScreen(),
          ExploreScreen(),
          WishlistScreen(),
          ChatListPage(),
          ProfileScreen(),
        ],
      ),
      // Bottom navigation bar dengan simple animated container
      bottomNavigationBar: _BottomNavWrapper(
        currentIndex: _currentIndex,
        onChanged: (index) {
          setState(() => _currentIndex = index);
        },
      ),
    );
  }
}
```

### 7.4 Sample UI Screenshots Descriptions

**Page 1: Login Page**
- Header: "W3 Dating"
- Input: Email (text field)
- Input: Password (password field)
- Button: "Login" (primary color)
- Link: "Don't have account? Register"

**Page 2: Register Page**
- Header: "Create Account"
- Input: Email
- Input: Password
- Input: Confirm Password
- Button: "Register"
- Link: "Already have account? Login"

**Page 3: Home Screen**
- Top Bar: "Home" title + Menu icon
- Content: Welcome message + profile info + action cards
- Bottom Nav: 5 icons (Home, Explore, Wishlist, Chat, Profile)

**Page 4: Edit Profile**
- Input fields: First Name, Bio, City
- Photo upload section: Add photos button
- Save button at bottom
- Shows selected photos preview

**Page 5: Profile Screen**
- Avatar with completion ring (0-100%)
- User info: Name, Age, City
- 3 feature cards: Super Likes, Boosts, Subscriptions
- Subscription carousel (Plus, Gold, Platinum)

---

## 8. PENGGUNAAN AI {#penggunaan-ai}

### 8.1 AI Tools yang Digunakan

**1. GitHub Copilot**
- Assisted code generation untuk API endpoints
- Auto-complete untuk CRUD methods
- Suggestion untuk error handling

Contoh use case:
```
User: "Buat function untuk update profile user"
Copilot suggestion:
public function updateProfile(Request $request) {
    $profile = $request->user()->profile;
    $profile->update($request->validate([...]));
    return response()->json($profile);
}
```

**2. ChatGPT / Claude**
- Architecture planning (relasi database, API design)
- Debugging issues (relasi one-to-many, token management)
- Documentation & explanation (HTTP headers, JWT flow)

Contoh conversation:
```
Q: "Bagaimana cara protect route di Laravel hanya untuk user yang login?"
A: "Gunakan middleware 'auth:sanctum' di route group..."

Q: "Bagaimana menyimpan JWT token di Flutter supaya tidak hilang saat restart?"
A: "Gunakan SharedPreferences untuk persistent storage..."
```

**3. VS Code IntelliSense**
- Real-time suggestions untuk method names
- Type hints untuk function parameters
- Error detection & quick fixes

### 8.2 Bantuan AI dalam Proses Development

| Tahap | AI Tool | Bantuan |
|-------|---------|---------|
| Planning | ChatGPT | Architecture, database design |
| Coding | Copilot | Auto-complete, code generation |
| Debug | ChatGPT/Claude | Error messages, solutions |
| Testing | ChatGPT | Test case suggestions |
| Documentation | ChatGPT | Explanation, comments |
| Laporan | ChatGPT | Writing, structure |

### 8.3 Contoh AI-Assisted Problem Solving

**Problem 1: Token tidak tersimpan**
```
User: "Flutter app saya login berhasil, tapi token tidak tersimpan. 
       Setelah restart app, token hilang dan harus login lagi."

AI Response:
"Gunakan SharedPreferences untuk persistent storage:

Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
}

Kemudian load token saat app startup:
Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
}"
```

**Problem 2: Relasi One-to-Many Error**
```
User: "Saya mau get user dengan semua photonya, tapi query error"

AI Response:
"Di User Model, tambahkan relationship:

public function photos() {
    return $this->hasMany(UserPhoto::class);
}

Kemudian query:
$user = User::with('photos')->find(1);
// Sekarang $user->photos sudah tersedia"
```

---

## 9. FILE KONFIGURASI (ENV) {#file-konfigurasi-env}

### 9.1 Backend .env File

`api/.env`:
```bash
APP_NAME="W3 Dating API"
APP_ENV=local
APP_KEY=base64:xyz...
APP_DEBUG=true
APP_URL=http://localhost:8000

# Database Configuration
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=w3dating
DB_USERNAME=root
DB_PASSWORD=

# Mail Configuration
MAIL_MAILER=smtp
MAIL_HOST=smtp.mailtrap.io
MAIL_PORT=587
MAIL_USERNAME=xxxx
MAIL_PASSWORD=xxxx
MAIL_ENCRYPTION=tls
MAIL_FROM_ADDRESS=noreply@w3dating.com

# Sanctum (Token Settings)
SANCTUM_STATEFUL_DOMAINS=localhost:3000,localhost:8000
SANCTUM_EXPIRATION=525600

# App Config
PAGINATION_PER_PAGE=20
MAX_UPLOAD_SIZE=2048
```

**Penjelasan setiap variable:**

| Variable | Nilai | Penjelasan |
|----------|-------|-----------|
| APP_NAME | W3 Dating API | Nama aplikasi |
| APP_ENV | local/production | Environment |
| APP_DEBUG | true/false | Debug mode |
| APP_KEY | base64:... | Encryption key |
| DB_CONNECTION | mysql | Database type |
| DB_HOST | 127.0.0.1 | Database host |
| DB_DATABASE | w3dating | Nama database |
| DB_USERNAME | root | User database |
| DB_PASSWORD | - | Password database |
| SANCTUM_EXPIRATION | 525600 | Token expiry (min) |
| MAX_UPLOAD_SIZE | 2048 | Max upload (KB) |

### 9.2 Frontend API Config

`lib/config/api_config.dart`:
```dart
class ApiConfig {
  // Development (Emulator)
  static const String baseUrl = 'http://10.0.2.2:8000/api';
  
  // Atau untuk device fisik, ganti dengan IP lokal:
  // static const String baseUrl = 'http://192.168.1.100:8000/api';
  
  // Production (jika di-deploy)
  // static const String baseUrl = 'https://api.w3dating.com/api';
  
  static const int requestTimeout = 30; // seconds
  static const int maxRetries = 3;
}
```

**Penjelasan:**
- `10.0.2.2`: IP lokal untuk Android emulator
- `192.168.x.x`: Untuk device fisik, sesuaikan IP lokal
- `api.w3dating.com`: Untuk production/deployment

### 9.3 Setup .env di Backend

1. Copy file `.env.example` ke `.env`:
```bash
cp .env.example .env
```

2. Generate app key:
```bash
php artisan key:generate
```

3. Jalankan migrations:
```bash
php artisan migrate
```

---

## 10. KESIMPULAN & CARA MENJALANKAN {#kesimpulan--cara-menjalankan}

### 10.1 Ringkasan Project

**W3 Dating App** adalah aplikasi mobile dating yang mendemonstrasikan:

✅ **Autentikasi & Security**
- Email/Password registration & login
- JWT Token (Sanctum) untuk protect routes
- Bcrypt password hashing
- Token persistence (SharedPreferences)

✅ **Database Relasi (One-to-Many)**
- Users → UserProfiles (1:1)
- Users → UserPhotos (1:M)
- Cascade delete untuk maintain data integrity

✅ **CRUD Operations**
- CREATE: Register, create profile, upload photos
- READ: Get profile, get photos
- UPDATE: Edit profile (name, bio, city)
- DELETE: Delete photos

✅ **REST API Best Practices**
- Proper HTTP status codes
- JSON response format
- Request validation
- Error handling

✅ **Flutter Best Practices**
- Provider state management
- Custom HTTP client (ApiService)
- Local token storage
- Error handling & user feedback

### 10.2 Cara Menjalankan Project

#### A. Setup Database

```bash
# 1. Create database MySQL
mysql -u root -p
> CREATE DATABASE w3dating;
> USE w3dating;

# Atau menggunakan phpMyAdmin
# http://localhost/phpmyadmin
```

#### B. Setup Backend

```bash
# 1. Navigate ke folder api
cd api

# 2. Install dependencies
composer install

# 3. Copy .env.example ke .env
cp .env.example .env

# 4. Generate app key
php artisan key:generate

# 5. Run migrations (create tables)
php artisan migrate

# 6. Optional: Seed dummy data
php artisan db:seed

# 7. Start server
php artisan serve --host=0.0.0.0 --port=8000
```

**Output:**
```
Laravel development server started: http://[::1]:8000
```

#### C. Setup Frontend

```bash
# 1. Navigate ke folder Flutter project
cd w3dating_app

# 2. Get dependencies
flutter pub get

# 3. Jalankan app
flutter run

# Atau jika ada multiple devices
flutter run -d <device-id>
```

**Jika error "Could not locate adb":**
```bash
# Set Android SDK path
export PATH="$PATH:/path/to/android/sdk/platform-tools"

# Atau setup di ~/.bash_profile
```

#### D. Testing API (Postman)

1. **Register User**
   ```
   POST http://localhost:8000/api/auth/register
   Body (JSON):
   {
     "email": "test@example.com",
     "password": "password123"
   }
   
   Response:
   {
     "success": true,
     "data": {
       "user": {...},
       "token": "xxxx|yyyy"
     }
   }
   ```

2. **Login User**
   ```
   POST http://localhost:8000/api/auth/login
   Body (JSON):
   {
     "email": "test@example.com",
     "password": "password123"
   }
   ```

3. **Get Profile (Protected)**
   ```
   GET http://localhost:8000/api/profile/me
   Headers:
   Authorization: Bearer <token>
   
   Response:
   {
     "success": true,
     "data": {
       "user": {...},
       "profile": {...},
       "photos": [...]
     }
   }
   ```

4. **Update Profile (Protected)**
   ```
   PUT http://localhost:8000/api/profile/update
   Headers:
   Authorization: Bearer <token>
   Content-Type: application/json
   
   Body:
   {
     "first_name": "John",
     "bio": "Software engineer",
     "city": "Jakarta"
   }
   ```

#### E. Troubleshooting

| Error | Solusi |
|-------|--------|
| "Connection refused" | Backend tidak jalan, cek `php artisan serve` |
| "CORS error" | Tambah CORS middleware di Laravel |
| "JWT token invalid" | Token expired, login ulang |
| "Photo upload failed" | Check storage permission, disk space |
| "Connection timeout" | Check network, firewall settings |

### 10.3 Project Structure

```
w3dating/
│
├── api/                          # Backend (Laravel)
│   ├── app/
│   │   ├── Http/
│   │   │   ├── Controllers/
│   │   │   │   └── Api/
│   │   │   │       ├── AuthController.php
│   │   │   │       ├── ProfileController.php
│   │   │   │       └── ...
│   │   │   └── Middleware/
│   │   └── Models/
│   │       ├── User.php
│   │       ├── UserProfile.php
│   │       ├── UserPhoto.php
│   │       └── ...
│   ├── database/
│   │   ├── migrations/
│   │   │   ├── 2024_01_01_000001_create_users_table.php
│   │   │   ├── 2024_01_01_000002_create_user_profiles_table.php
│   │   │   └── 2024_01_01_000003_create_user_photos_table.php
│   │   └── seeders/
│   ├── routes/
│   │   └── api.php
│   ├── .env
│   ├── composer.json
│   └── README_BACKEND.md
│
├── w3dating_app/                 # Frontend (Flutter)
│   ├── lib/
│   │   ├── main.dart
│   │   ├── config/
│   │   │   └── api_config.dart
│   │   ├── services/
│   │   │   └── api_service.dart
│   │   ├── welcome/
│   │   │   ├── login_page.dart
│   │   │   └── register_page.dart
│   │   ├── profile/
│   │   │   ├── profile_screen.dart
│   │   │   └── edit_profile.dart
│   │   └── home/
│   │       └── main_navigation.dart
│   ├── pubspec.yaml
│   └── README.md
│
└── LAPORAN_UTS.md               # This file
```

### 10.4 Repository & Version Control

```bash
# Initialize git
git init

# Add remote
git remote add origin https://github.com/username/w3dating.git

# Commit & push
git add .
git commit -m "Initial commit: W3 Dating App"
git push -u origin main
```

**GitHub Repository Structure:**
```
repo/
├── api/                    # Backend
├── w3dating_app/           # Frontend
├── LAPORAN_UTS.pdf         # Laporan (PDF)
├── README.md               # Setup instructions
└── .gitignore
```

---

## 📝 CATATAN PENGEMBANGAN

### Fitur yang Sudah Diimplementasikan ✅
- ✅ Autentikasi (Register/Login/Logout)
- ✅ Token management (JWT Sanctum)
- ✅ User profile (CRUD)
- ✅ Photo upload (Create/Delete)
- ✅ Bottom navigation (5 main pages)
- ✅ Edit profile
- ✅ Dark/Light theme

### Fitur yang Bisa Dikembangkan Lebih Lanjut 🚀
- [ ] Real-time messaging dengan WebSocket
- [ ] Push notifications
- [ ] Location-based search
- [ ] Payment gateway (subscription)
- [ ] User ratings & reviews
- [ ] Advanced filters
- [ ] Offline mode dengan local database

### Performance Optimization 📊
- Implement pagination untuk large lists
- Cache user data dengan Provider
- Optimize image loading dengan CachedNetworkImage
- Lazy load pages saat scroll

---

## 📚 REFERENSI

1. **Laravel Documentation**: https://laravel.com/docs/11
2. **Flutter Documentation**: https://flutter.dev/docs
3. **Sanctum (JWT Auth)**: https://laravel.com/docs/11/authentication#sanctum
4. **REST API Best Practices**: https://restfulapi.net/
5. **HTTP Package (Flutter)**: https://pub.dev/packages/http

---

**Laporan ini dibuat dengan bantuan AI (GitHub Copilot, ChatGPT, Claude) untuk code generation dan explanation.**

**Date**: Desember 2025  
**Version**: 1.0  
**Status**: Complete

---

