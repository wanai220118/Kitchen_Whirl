# Kitchen Whirl 🍳

A beautiful, feature-rich recipe management app built with Flutter. Kitchen Whirl helps you organize, discover, and cook your favorite recipes with an intuitive interface and powerful filtering capabilities.

## ✨ Features

### 👥 User Roles
- **Admin**: Add/edit/delete recipes, manage categories, and configure filters. Full access to all features.
- **User**: Browse recipes, filter, search, cook, rate, and create favorites and shopping lists.

### 📝 Recipe Management
- **Comprehensive Recipe Details**:
  - Title, description, ingredients, and step-by-step instructions
  - Prep time, cook time, servings, and difficulty level
  - Multiple categories: meal type, cuisine, dietary restrictions, cooking method, time, occasion
  - Equipment list (oven, stove, microwave, etc.)
  - Series/Chef field for organizing recipes by chef or series
  - Multiple images per recipe with gallery view
  - Notes and tips section

### 🔍 Filtering & Search
- **Text Search**: Search across recipe titles, descriptions, ingredients, and notes
- **Advanced Filtering**:
  - Filter by categories (meal type, cuisine, dietary, method, time, occasion)
  - Filter by difficulty (easy, medium, hard)
  - Filter by total time (Quick, Fast, Moderate, Long)
  - Filter by equipment needed
  - Filter by Series/Chef
- Beautiful filter screen with active filter count and quick clear/apply actions

### 🏷️ Categories & Series (Admin Editable)
- **Manage Categories Screen**: 
  - Add/edit/delete categories for meal type, method, difficulty, time, dietary, cuisine, occasion
  - Categories are auto-saved and immediately available for future recipes
- **Series/Chef**:
  - Editable per recipe in the add/edit form
  - Filterable from the Filters screen

### ⭐ Favorites & Bookmarks
- Per-user favorites stored locally
- Heart icon on recipe cards and detail screen
- Dedicated Favorites screen with beautiful animated background
- Quick access from home screen

### 🛒 Shopping Lists
- Select multiple recipes from the recipe list screen
- Generate shopping lists with merged ingredients
- Shopping list detail view with:
  - Checkbox list of all ingredients
  - Summary of included recipes
- Quick access from home screen

### 📊 Attempts & Ratings
- Log cooking attempts for each recipe:
  - Date, notes, star rating (1-5), modifications made
  - Optional photo attachment
- Attempts tab on recipe detail screen showing timeline of all attempts
- Recipe rating system:
  - Average rating calculated from all attempts
  - Rating count displayed on recipe cards
  - Star ratings shown on recipe cards and detail screen

### 👨‍🍳 Cooking Mode
- **Full-Screen Cook Mode**:
  - In-app cooking timer with start/pause/reset functionality
  - Ingredient checklist (check off as you go)
  - Step-by-step PageView with completion check for each step
- Launched from "Start Cooking Mode" button on recipe detail screen

### 🏠 Home Screen
- Dynamic greeting with user avatar and role indicator
- Stats bar showing total recipes, favorites, and quick meals
- Quick Actions grid:
  - Browse Recipes
  - Favorites
  - Categories
  - Shopping Lists
  - Filters
  - Quick Meals
- Recent Recipes section with modern card design and Hero animations

### 🎓 Onboarding
- First-time users see an animated onboarding flow
- Explains key features: browsing, filtering, favorites, shopping lists
- Per-user onboarding flag stored in Hive

### 💾 Storage & Offline Support
- All data stored locally using Hive (NoSQL database)
- Recipes, categories, attempts, users, shopping lists, and filter state persisted
- Image files stored in app documents directory
- **Image compression** before saving to reduce storage usage

## 🛠️ Tech Stack

- **Framework**: Flutter (Material 3, Dart 3+)
- **State Management**: Provider
- **Local Database**: Hive + Hive Flutter
- **Forms**: Flutter Form Builder
- **Image Handling**: Image Picker, Flutter Image Compress
- **UI Components**: Custom animated screens, Flutter Rating Bar

## 📁 Project Structure

```
lib/
├── app/
│   ├── app.dart              # Root MaterialApp, routing, theming
│   └── app_theme.dart        # Custom color palette and theme
├── data/
│   ├── models/               # Hive models (Recipe, Category, Attempt, User, ShoppingList)
│   └── repositories/         # Data access layer (RecipeRepository, AuthRepository)
├── presentation/
│   ├── providers/            # State management (AuthProvider, RecipeProvider, etc.)
│   ├── screens/              # All app screens
│   └── widgets/              # Reusable widgets (RecipeCard, AttemptCard, etc.)
└── utils/
    ├── constants.dart        # App-wide constants
    └── helpers.dart          # Utility functions (ID generation, image saving, etc.)
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK installed (`flutter --version` to verify)
- Dart 3+ compatible environment

### Installation

1. **Clone the repository** (or navigate to project directory)

2. **Install dependencies**:
```bash
flutter pub get
```

3. **Generate Hive adapters** (if you modify models):
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

4. **Run the app**:
```bash
flutter run
```

5. **Build release APK**:
```bash
flutter build apk --release
```

### Generate App Icons (Optional)

If you want to generate platform-specific app icons:
```bash
flutter pub run flutter_launcher_icons:main
```

## 🔐 Authentication & Roles

### Default Admin Account
On first app launch, a default admin user is automatically created:
- **Email**: `test@kitchenwhirl.com`
- **Password**: `test123`

⚠️ **Important**: Change the default password after first login for security.

### User Registration
- New users can sign up through the app
- Default role is **user** (non-admin)
- Passwords are stored **hashed** (SHA-256) in Hive

### Role Permissions
- **Admin**: Can add/edit/delete recipes, manage categories, and access all features
- **User**: Can view recipes, filter, search, cook, rate, and create favorites/shopping lists

## 🎨 Customization (Admin)

### Managing Categories
- Open profile menu → **Manage Categories**
- Add/edit/delete categories for:
  - Meal Type (Breakfast, Lunch, Dinner, etc.)
  - Cooking Method (No Oven, Refrigerator Only, Stovetop, etc.)
  - Occasion (Everyday, Party, Holiday, etc.)
  - And more...
- Changes are immediately reflected in filters and recipe forms

### Series/Chef Filter
- When adding/editing a recipe, use the **Series/Chef** field
- Filter by series/chef from the **Filters** screen
- Perfect for organizing recipes by different chefs or recipe series

## 🎨 Theme

Kitchen Whirl uses a custom color palette:
- **Dark Chocolate**: `#443025`
- **Aloewood**: `#7f5836`
- **Milk Tea**: `#aa7f66` (Primary)
- **Sakura**: `#ec9c9d` (Secondary/Accent)
- **Misty Rose**: `#f2cf2a`

The app uses a single theme (no dark/light mode switching) with Milk Tea and Sakura as the main colors.

## 📱 App Icon

- Launcher icon is managed via `flutter_launcher_icons` (configured in `pubspec.yaml`)
- In-app logo uses `lib/assets/images/applogo.png`

## 📝 Notes

- All data is stored locally on the device
- Images are compressed before saving to reduce storage usage
- The app works completely offline
- Recipe scaling feature automatically adjusts ingredient quantities when changing servings

## 🔮 Future Enhancements

- Make difficulty/time/equipment filter options fully admin-editable
- Cloud backup/sync functionality
- Recipe export/import (JSON format)
- Recipe sharing between users
- Cooking history timeline screen
- Analytics dashboard (most viewed, highest rated recipes)

## 📄 License

This project is private and proprietary.

---

**Built with ❤️ using Flutter**
