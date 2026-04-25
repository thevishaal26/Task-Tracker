# TaskTracker — iOS Task Management App

> A clean, offline-first iOS task management app built with Swift, UIKit, MVVM architecture, and CoreData.

---

## 📱 Screenshots

| Sign In | Home | New Task |
|:---:|:---:|:---:|
| <img width="250" src="https://github.com/user-attachments/assets/1b6ec5af-57fe-4e28-9412-6f5e54bd800c" /> | <img width="250" src="https://github.com/user-attachments/assets/a7d3173b-bc6a-4fff-84a8-d5534445babf" /> | <img width="250" src="https://github.com/user-attachments/assets/044ee959-3b60-413c-a41a-3043a68bbd9f" /> |

| Categories | Edit Task | Task Detail |
|:---:|:---:|:---:|
| <img width="250" src="https://github.com/user-attachments/assets/8e9a01f6-6068-4e27-8927-d3a6f73ba128" /> | <img width="250" src="https://github.com/user-attachments/assets/47645be0-ab18-4c04-ad93-3232d4e7ef85" /> | <img width="250" src="https://github.com/user-attachments/assets/0916b0f2-e3fb-459f-8f78-f8a2542f00cf" /> |

| Task Completed | Reminders | Profile |
|:---:|:---:|:---:|
| <img width="250" src="https://github.com/user-attachments/assets/adbac8f0-4912-4f48-b3bd-507b8aa89af6" /> | <img width="250" src="https://github.com/user-attachments/assets/28ce9949-e453-4bb7-9196-869d58db2bec" /> | <img width="250" src="https://github.com/user-attachments/assets/4d796357-aa4f-4c9e-8549-cce187f99ec6" /> |

| Sign Up | Forgot Password |
|:---:|:---:|
| <img width="250" src="https://github.com/user-attachments/assets/162c2fa7-9ca0-4124-b7a6-e60ae10ec511" /> | <img width="250" src="https://github.com/user-attachments/assets/1d8c1b21-9a96-473a-a0b8-9dc250bc06f4" /> |

---

## ✨ Features

### 🔐 Authentication
- Email & Password Sign In / Sign Up
- Session-cookie based authentication (Passport.js backend)
- Forgot Password flow
- Auto-login on app relaunch (cookie persistence)
- Onboarding screen shown only on first launch

### 📋 Task Management
- Create, Read, Update, Delete tasks
- **Due Date & Time** picker
- **Status tracking** — Pending / Ongoing / Completed
- **Category assignment** per task
- **Notes** support
- **Attachments** — up to 3 files (photos or documents) per task
- **Overdue detection** — tasks past due date highlighted in red
- Home screen sections — Overdue / Today / Tomorrow
- Filter tasks by Status and Category

### 🗂 Category Management
- Create, Edit, Delete categories
- Color-coded categories with dot indicators
- **Offline-first architecture** — CoreData as source of truth
- API syncs into CoreData on success
- Category task count displayed
- Safe fallback for tasks referencing deleted categories

### 🔔 Reminders
- Per-task reminder toggle (on/off)
- Reminder date & time picker
- **Local push notifications** — fires even when app is closed
- Reminders screen lists all tasks with reminders enabled
- Notifications cancelled automatically on task deletion or reminder toggle off

### 👤 Profile
- View name and email
- Upload / Download / Remove profile photo
- Update name and password
- Recent Activity log — task created, deleted, status changed, title changed, due date changed

### 📡 Offline Support (Category Module)
- Categories loaded instantly from CoreData
- API syncs in background — UI auto-refreshes
- Create → API success → `getCategories` → UPSERT CoreData
- Update / Delete → API success → CoreData updated
- No local mutation on API failure

---

## 🏗 Architecture

```
┌─────────────────────────────────────────┐
│              Presentation Layer          │
│   ViewController → ViewModel → UI       │
├─────────────────────────────────────────┤
│              Repository Layer           │
│   Repository → API Service + CoreData   │
├─────────────────────────────────────────┤
│              Data Layer                 │
│   NetworkManager (URLSession + Cookies) │
│   CoreData (Offline Store)              │
└─────────────────────────────────────────┘
```

### Design Pattern
- **MVVM** — ViewModels hold business logic, ViewControllers handle UI only
- **Repository Pattern** — single source of data (API + CoreData)
- **Offline-First** — CoreData as source of truth for categories
- **Dependency Injection** — ViewModels injected into ViewControllers

---

## 🛠 Tech Stack

| Layer | Technology |
|---|---|
| Language | Swift 5 |
| UI Framework | UIKit (Storyboard + Code) |
| Architecture | MVVM + Repository |
| Local Storage | CoreData |
| Networking | URLSession (cookie-based auth) |
| Notifications | UserNotifications framework |
| File Preview | QuickLook framework |
| Image Picker | UIImagePickerController |
| Backend | Node.js / Express / Passport.js |

---

## 📁 Project Structure

```
TaskTracker/
├── Authentication/
│   ├── LoginViewController
│   ├── LoginViewModel
│   ├── SignUpViewController
│   └── ForgotPasswordViewController
│
├── Presentation/
│   ├── Home/
│   │   ├── Views/         HomeViewController, TaskDetailVC, AddTaskVC
│   │   ├── ViewModels/    HomeViewModel, AddTaskViewModel
│   │   └── Repository/    HomeRepository, TaskRepository
│   │
│   ├── Category/
│   │   ├── Views/         CategoryViewController, AddCategoryVC
│   │   ├── ViewModel/     CategoryViewModel
│   │   ├── Repository/    CategoryRepository, CategoryLocalDataSource
│   │   └── Models/        Category, CategoryEntity (CoreData)
│   │
│   ├── Reminder/
│   │   └── ReminderViewController
│   │
│   └── Profile/
│       ├── Views/         ProfileViewController, UpdateUserDetailVC
│       ├── ViewModels/    ProfileViewModel
│       └── Repository/    ProfileRepository
│
├── Network/
│   ├── NetworkManager     (URLSession, cookie handling)
│   ├── APIEndpoints       (all endpoint URLs)
│   └── APIError           (error enum)
│
├── Models/
│   ├── TaskModels         (TaskItem, Attachment, TaskLog)
│   ├── CategoryModels     (CategoryItem)
│   └── AuthModels         (LoginResponse, UpdateUserRequest/Response)
│
├── Notifications/
│   ├── NotificationManager
│   └── NotificationDelegate
│
└── CoreDataManager
```

---

## 🔌 API Endpoints

| Feature | Method | Endpoint |
|---|---|---|
| Login | POST | `/api/auth/login` |
| Sign Up | POST | `/api/auth/signup` |
| Forgot Password | POST | `/api/auth/forgotPassword` |
| Update User | POST | `/api/auth/updateUserDetail` |
| Get Tasks | GET | `/api/getTasks` |
| Create Task | POST | `/api/createTask` |
| Update Task | POST | `/api/updateTask` |
| Delete Task | POST | `/api/deleteTask` |
| Get Categories | GET | `/api/getCategory` |
| Create Category | POST | `/api/createCategory` |
| Update Category | POST | `/api/updateCategory` |
| Delete Category | POST | `/api/deleteCategory` |
| Get Task Logs | GET | `/api/getTasklogs` |
| Upload Profile Image | POST | `/api/uploadProfileImage` |
| Download Profile Image | GET | `/api/downloadProfileImage` |
| Remove Profile Image | POST | `/api/removeProfileImage` |

---

## 🚀 Getting Started

### Prerequisites
- Xcode 15+
- iOS 16+
- Backend server running on `http://<your-ip>:5000`

### Installation

```bash
# Clone the repository
git clone https://github.com/yourusername/TaskTracker-iOS.git

# Open in Xcode
open TaskTracker.xcodeproj
```

### Configuration

Update the base URL in `APIEndpoints.swift`:

```swift
static let baseURL = "http://<your-server-ip>:5000/api"
```

### Run

Select your simulator or device in Xcode and press **Cmd + R**.

---

## 📋 Key Implementation Details

### Cookie-based Auth
```swift
// Session cookie persists across launches automatically
URLSession.shared.configuration.httpCookieAcceptPolicy = .always
```

### CoreData UPSERT (Categories)
```swift
// Match by categoryId — update if exists, insert if not
func upsert(category: CategoryItem) {
    let existing = fetch(by: category.categoryid)
    let entity = existing ?? CategoryEntity(context: context)
    entity.categoryId = category.categoryid
    entity.name = category.name
    entity.color = category.color
    save()
}
```

### Local Notifications
```swift
// Scheduled on task create/update when remindFlag = true
NotificationManager.shared.scheduleReminder(
    taskId: taskId,
    title: taskTitle,
    remindOn: reminderDate
)
```

### Offline-First Category Flow
```
loadCategories()
    ↓
CoreData → immediate UI update
    ↓
API fetch (background)
    ↓
UPSERT into CoreData
    ↓
onCategoriesUpdated → UI refreshes
```

---

## 🔒 Security

- Passwords never stored locally
- Session managed via HTTP-only cookies
- Keychain used for sensitive token storage
- Profile images handled server-side

---

## 📄 License

This project is for educational/portfolio purposes.

---

## 👨‍💻 Author

Built with ❤️ using Swift + UIKit
