# Employee Management System

A full-stack application built for an interview assignment. It features a Laravel backend and a Flutter mobile frontend for managing employees.

## 🚀 Features
- **Employee List**: View all employees.
- **Tenure Flag**: Employees active for more than 5 years are highlighted in **green**.
- **CRUD Operations**: Add, Edit, and Delete employees.
- **Authentication**: Secure admin login using Laravel Sanctum.
- **Mock Data**: Pre-seeded with 50 fake employees for testing.

---

## 🛠️ Tech Stack
- **Backend**: PHP Laravel (v12), SQLite
- **Frontend**: Flutter (Dart)
- **Auth**: Laravel Sanctum (Token-based)

---

## 📥 Getting Started

### 1. Backend Setup (Laravel)
1. Navigate to the `backend` directory:
   ```bash
   cd backend
   ```
2. Install dependencies:
   ```bash
   composer install
   ```
3. Setup environment (SQLite database is pre-configured):
   ```bash
   cp .env.example .env
   php artisan key:generate
   ```
4. Run migrations and seed the database:
   ```bash
   php artisan migrate:fresh --seed
   ```
5. Start the server:
   ```bash
   php artisan serve
   ```
   *The API will be available at `http://127.0.0.1:8000`.*

**Admin Credentials:**
- **Email**: `admin@example.com`
- **Password**: `password123`

### 2. Frontend Setup (Flutter)
1. Navigate to the `frontend` directory:
   ```bash
   cd frontend
   ```
2. Fetch dependencies:
   ```bash
   flutter pub get
   ```
3. Run the application:
   ```bash
   flutter run
   ```
   *Note: Ensure the Laravel server is running before starting the app.*

---

## 🧪 Testing the "Green Flag" Logic
Employees who meet the following criteria will automatically appear with a light green background and a green avatar:
1. `is_active` is set to `true`.
2. `joining_date` is 5 or more years ago from today.

You can edit any employee in the app to change their joining date or status to test this logic in real-time.

---

## 📂 Project Structure
```text
.
├── backend/          # Laravel API
└── frontend/         # Flutter App
```
