# BusinessCRUD

A SwiftUI iOS application demonstrating comprehensive CRUD (Create, Read, Update, Delete) operations using SwiftData with complex model relationships.

![DEMO](demo.GIF)

## Overview

BusinessCRUD is an iOS application built with SwiftUI and SwiftData that manages businesses, contacts, tasks, categories, and tags. The app showcases proper implementation of SwiftData relationships, MVVM architecture, and clean code principles.

## Features

- ✅ **Full CRUD Operations** for all entities:
  - Businesses
  - People (Contacts)
  - Tasks
  - Categories
  - Tags

- ✅ **Complex Model Relationships** using SwiftData:
  - Many-to-many relationships (Business ↔ Category, Business ↔ Tag, Person ↔ Tag)
  - One-to-many relationships (Business → People, Business → Tasks, Person → Tasks)
  - Bidirectional relationships with proper inverse relationships

- ✅ **Modern iOS Architecture**:
  - SwiftUI for UI
  - SwiftData for persistence
  - MVVM pattern with `@Observable` view models
  - Clean Architecture principles

- ✅ **User Experience**:
  - Tab-based navigation
  - Form sheets for creating/editing entities
  - Selection views for relationships
  - Empty state views
  - Error handling with alerts
  - Task filtering (Open/Completed)

## Architecture

### Models

The app uses five main SwiftData models with the following relationships:

#### Business
- **Properties**: `id`, `name`, `email`, `createdAt`, `updatedAt`
- **Relationships**:
  - Many-to-many with `Category` (via `categories`)
  - Many-to-many with `Tag` (via `tags`)
  - One-to-many with `Person` (via `people`)
  - One-to-many with `Task` (via `tasks`)

#### Person
- **Properties**: `id`, `firstName`, `lastName`, `email`, `phone`, `createdAt`, `updatedAt`
- **Computed**: `fullName`
- **Relationships**:
  - Many-to-one with `Business` (via `business`)
  - Many-to-many with `Tag` (via `tags`)
  - One-to-many with `Task` (via `tasks`)

#### Task
- **Properties**: `id`, `title`, `taskDescription`, `status`, `createdAt`, `updatedAt`, `completedAt`
- **Computed**: `taskStatus` (TaskStatus enum), `assignedEntityName`, `assignedEntityType`
- **Relationships**:
  - Many-to-one with `Business` (via `business`)
  - Many-to-one with `Person` (via `person`)

#### Category
- **Properties**: `id`, `name`, `createdAt`, `updatedAt`
- **Relationships**:
  - Many-to-many with `Business` (via `businesses`)

#### Tag
- **Properties**: `id`, `name`, `createdAt`, `updatedAt`
- **Relationships**:
  - Many-to-many with `Business` (via `businesses`)
  - Many-to-many with `Person` (via `people`)

### Relationship Delete Rules

All relationships use `.nullify` delete rule, ensuring that:
- When a parent entity is deleted, child relationships are set to `nil` rather than cascading deletions
- This prevents accidental data loss and maintains referential integrity

### Project Structure

```
BusinessCRUD/
├── App/
│   ├── BusinessCRUDApp.swift      # App entry point with SwiftData configuration
│   └── Models/                     # SwiftData model definitions
│       ├── Business.swift
│       ├── Person.swift
│       ├── Task.swift
│       ├── Category.swift
│       └── Tag.swift
├── Modules/                        # Feature modules
│   ├── MainTab/                   # Tab navigation
│   ├── Contacts/                  # Business and People management
│   │   ├── Business/
│   │   └── People/
│   ├── Task/                      # Task management
│   ├── Categories/                # Category management
│   └── Tags/                      # Tag management
├── Common/                        # Shared components
│   ├── Components/                # Reusable UI components
│   ├── Enumeration/               # Enums for modes and types
│   ├── Modifiers/                 # View modifiers
│   └── SelectionViews/            # Relationship selection views
└── Resources/                     # Assets and resources
```

### MVVM Pattern

Each module follows the MVVM pattern:

- **View**: SwiftUI views that display data and handle user interactions
- **ViewModel**: `@Observable` classes that manage business logic and SwiftData operations
- **Model**: SwiftData models with relationships

Example ViewModel structure:
```swift
@Observable
final class BusinessListViewModel {
    private var modelContext: ModelContext
    
    func fetchBusinesses() -> [Business]
    func createBusiness(...) -> Business?
    func updateBusiness(...) -> Bool
    func deleteBusiness(_ business: Business) -> Bool
}
```

## CRUD Operations

### Create
- All entities support creation through form sheets
- Validation ensures required fields are not empty
- Relationships can be assigned during creation
- Automatic timestamp management (`createdAt`, `updatedAt`)

### Read
- Fetch operations use `FetchDescriptor` with sorting
- Filtering support (e.g., tasks by status)
- Relationship data is automatically loaded via SwiftData

### Update
- Edit operations update existing entities
- `updatedAt` timestamp is automatically refreshed
- Relationships can be modified
- Validation ensures data integrity

### Delete
- Single and batch delete operations
- Delete rules ensure referential integrity
- Relationships are nullified rather than cascaded

## Requirements

- iOS 17.0+
- Xcode 15.0+
- Swift 5.9+

## Getting Started

1. Clone the repository
2. Open `BusinessCRUD.xcodeproj` in Xcode
3. Build and run the project (⌘R)
4. The app will create a SwiftData store automatically

## SwiftData Configuration

The app configures SwiftData in `BusinessCRUDApp.swift`:

```swift
let schema = Schema([
    Business.self,
    Person.self,
    Category.self,
    Tag.self,
    Task.self
])
let modelConfiguration = ModelConfiguration(
    schema: schema,
    isStoredInMemoryOnly: false
)
```

The data is persisted to disk automatically by SwiftData.

## Code Quality

This project follows:
- **SOLID principles**
- **Clean Architecture**
- **SwiftLint rules** (120 character line length, proper naming conventions)
- **MVVM pattern** for separation of concerns
- **Safe unwrapping** (no force unwraps)
- **Error handling** with proper error types
- **Localization** using `String(localized:)` for all UI strings

## Key Features Implementation

### Relationship Management
- Selection views allow users to assign relationships between entities
- Many-to-many relationships are managed through selection interfaces
- Inverse relationships ensure data consistency

### Task Management
- Tasks can be assigned to either a Business or a Person
- Status tracking (Open/Completed) with automatic `completedAt` timestamp
- Filtering by status in separate views

### Data Persistence
- All data is automatically persisted using SwiftData
- No manual Core Data stack management required
- Relationships are maintained automatically

## License

This project is created for demonstration purposes.

