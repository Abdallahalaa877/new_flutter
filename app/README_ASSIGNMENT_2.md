# Assignment 2: Student Task Manager (Advanced)

## Implementation Details

### 1. State Management
- **Provider** is used to manage the application state.
- `TaskProvider` handles all CRUD operations and favorites, ensuring the UI updates automatically across different screens.

### 2. Favorite Tasks
- Users can toggle the favorite status (Star icon) on any task from the main list.
- A dedicated **Favorites Screen** displays all starred tasks with the option to remove them.
- Backend synchronization is handled via `PUT /api/tasks/:id/fav`.

### 3. Deadline Tracker
- A new **Deadline Tracker** screen calculates the difference between the current date and the task's due date.
- It provides human-readable remaining time (e.g., "5 days remaining").

### 4. Navigation
- Added a "Favorites" icon to the bottom navigation bar.
- Added a "Deadline" timer icon to the top app bar for quick access.

## How to Run
1. Ensure your backend server is running on `localhost:3000`.
2. Ensure you have the `provider` package installed (`flutter pub get`).
3. Run the app on an Android Emulator. It is configured to point to `10.0.2.2:3000`.

## Files Created/Modified
- `lib/features/task/providers/task_provider.dart`: Global state management.
- `lib/features/task/screens/favorite_screen.dart`: UI for favorite tasks.
- `lib/features/task/screens/deadline_screen.dart`: UI for tracking deadlines.
- `lib/features/task/models/task_model.dart`: Updated with `isFavorite`.
- `lib/features/task/services/task_service.dart`: Added favorite API calls.
- `lib/main.dart`: Wrapped with `MultiProvider`.
