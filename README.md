# TaskTracker — iOS Task Management App

> A clean, offline-first iOS task management app built with Swift, UIKit, MVVM architecture, and CoreData.

---

## 📱 Screenshots

| Sign In | Home | Add Task |
|:---:|:---:|:---:|
| <img width="250" src="https://github.com/user-attachments/assets/ada3a69a-c1e6-4003-a610-269dcb427d0f" /> | <img width="250" src="https://github.com/user-attachments/assets/e89be3f7-8428-41f2-a468-73e3b4ba78f2" /> | <img width="250" src="https://github.com/user-attachments/assets/4feb309d-4666-48ab-99dd-0c8d5fb5cda5" /> |

| Category | Edit Task | Task Detail |
|:---:|:---:|:---:|
| <img width="250" src="https://github.com/user-attachments/assets/bae48658-cbfc-4d5c-b476-a55a9e99e8bc" /> | <img width="250" src="https://github.com/user-attachments/assets/63989223-3dca-49fe-9804-671080072227" /> | <img width="250" src="https://github.com/user-attachments/assets/df544ef6-5a43-4e75-a1f9-5a86e7c97b46" /> |

| Task Completed | Reminders | Profile |
|:---:|:---:|:---:|
| <img width="250" src="https://github.com/user-attachments/assets/c741d4a9-8916-430b-ae18-439c6d68b703" /> | <img width="250" src="https://github.com/user-attachments/assets/61b2ecda-be5d-4d47-8a44-8655372c1931" /> | <img width="250" src="https://github.com/user-attachments/assets/d5faca90-b80c-46ef-b1a0-68aa2f4b71e5" /> |

| Sign Up | Forgot Password |
|:---:|:---:|
| <img width="250" src="https://github.com/user-attachments/assets/2d1ddc20-c73d-40d8-bb5f-e1f59e279219" /> | <img width="250" src="https://github.com/user-attachments/assets/000bb25e-571e-4ca4-a5df-9bf610195da5" /> |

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
