# Flutter/Dart Coding Guide for Chat Project

## Project Architecture

```
chat-front/lib/
├── main.dart
├── app/
│   ├── routes.dart
│   └── app.dart
├── core/
│   ├── constants/
│   ├── utils/
│   ├── theme/
│   └── services/
├── features/
│   ├── chat/
│   │   ├── presentation/  # Widgets, screens
│   │   ├── bloc/          # State management
│   │   ├── data/          # Repository, models, API
│   │   │   ├── models/
│   │   │   ├── repositories/
│   │   │   └── services/
│   │   └── domain/        # Entities, use cases
│   ├── auth/
│   ├── home/
│   └── profile/
└── generated/
```

## State Management

Use **BLoC pattern** (or the project's established pattern). Key rules:

- Each feature has its own BLoC class
- State classes are immutable (`equatable`)
- Events are sealed classes
- Use `BlocProvider` to inject BLoCs into the widget tree
- Do not put business logic in `build()` methods

## Widget Guidelines

- Use `flutter_chat_ui` for the main chat interface
- Wrap widgets with `MultiBlocProvider` / `BlocBuilder`
- Use `lottie` for animations (welcome screens, transitions)
- Use `cached_network_image` for images
- Separate presentation from logic — thin widgets, thick BLoCs

## Socket.io Patterns

- Create a dedicated `SocketService` in `core/services/`
- Emit/on events should be wrapped in methods
- Handle reconnection logic
- Map socket events to BLoC events
- Never put socket calls directly in widgets

```dart
// Example pattern
class SocketService {
  final socket = IO.io(URL, Options());
  
  void emitMessage(String roomId, Map data) {
    socket.emit('send_message', {'room': roomId, ...data});
  }
  
  Stream<ChatMessage> onMessage(String roomId) {
    return socket.fromEvent('message_received').map(...);
  }
}
```

## API Service Patterns

- Use `http` package for REST calls
- Create a `BaseApiService` with shared config (headers, interceptors)
- Use `dio` if the project standardizes on it
- Handle token refresh in interceptors
- Wrap errors in a `BaseException` class

## Local Storage

- Use `shared_preferences` for simple key-value (user settings, auth tokens)
- Use `hive` if the project needs structured local data
- Never store sensitive data without encryption

## Notification Patterns

- Use `flutter_local_notifications` for local notifications
- Configure in `main()` before `runApp()`
- Handle notification tap callbacks to navigate to the right screen

## Naming Conventions

| Type | Convention | Example |
|------|-----------|---------|
| Files | snake_case | `chat_screen.dart` |
| Classes | PascalCase | `ChatBloc`, `MessageRepository` |
| Methods | camelCase | `sendMessage()`, `fetchHistory()` |
| Variables | camelCase | `chatController`, `isLoading` |
| Constants | SCREAMING_CASE | `MAX_MESSAGE_LENGTH` |
| Events | PascalCase + Event | `SendMessageEvent` |
| States | PascalCase + State | `ChatLoadingState` |

## Code Quality Rules

1. **No `print()` in production code** — use `logger` package
2. **All widgets need keys** if they're testable
3. **Use `const` constructors** where possible
4. **Wrap with `Expanded` or `Flexible`** in Column/Row
5. **Handle null safety** properly
6. **Run `flutter analyze`** before committing
7. **Run `flutter test`** for any changed logic

## File Organization per Feature

```
features/chat/
├── presentation/
│   ├── chat_screen.dart
│   ├── message_bubble.dart
│   └── chat_input.dart
├── bloc/
│   ├── chat_event.dart
│   ├── chat_state.dart
│   └── chat_bloc.dart
├── data/
│   ├── models/
│   │   ├── message_model.dart
│   │   └── user_model.dart
│   ├── repositories/
│   │   └── chat_repository.dart
│   └── services/
│       ├── socket_service.dart
│       └── api_service.dart
└── domain/
    ├── entities/
    │   └── message.dart
    └── usecases/
        └── send_message.dart
```

## Testing

- Unit tests: `test/` directory, one file per BLoC/service
- Widget tests: `test/widget_test.dart`
- Integration tests: `integration_test/`
- Mock `SocketService` and `Repository` in tests
- Use `mockito` or `mocktail` for mocking

## Git Commits

Follow this format:
```
[feature/auth] Add Facebook login
[fix/chat] Fix message ordering issue
[refactor/home] Simplify profile widget tree
```
