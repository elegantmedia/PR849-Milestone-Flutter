---
trigger: always_on
---

# Error Handling & Logging Rules

## 1. No Raw Print Statements
- **NEVER** use `print()` in production code.
- For temporary local debugging, use `debugPrint()` (from `flutter/foundation.dart`) or `log()` (from `dart:developer`) to avoid console truncation and ensure it integrates with DevTools.
- For permanent logging (e.g., error tracking), rely on a dedicated logger package or structured crashlytics rather than spamming the console.

## 2. Error Handling Pattern
- The application uses the `ApiError` class from `lib/utils/network/exception.dart` for all API-related errors.
- Use the `onError<T>()` function to convert raw exceptions (`DioException`, etc.) into `ApiError` objects.
- Controllers and services should catch `ApiError` and surface user-friendly messages to the UI.
- **Never let raw exceptions propagate to the view layer.** Always catch and convert.

## 3. Network Error Flow
```
DioException → onError<T>() → ApiError → Controller catches → UI displays message
```
- `onError<T>()` handles `DioException` types (connection errors, timeouts, server errors) and maps them to `ApiError` with appropriate messages.
- For non-Dio exceptions, wrap them in `ApiError` with a meaningful message.

## 4. UI Error Presentation
- Controllers should store error state (e.g., `String? errorMessage`) and expose it to the UI via getters.
- The UI must listen for error state changes and present them using standardized components:
  - `CommonDialog` for blocking errors requiring user action.
  - Snackbar extensions (`context.showSnackBar()`) for non-blocking notifications.
  - Toast extensions (`context.showToast()`) for lightweight feedback.
- Never display raw stack traces or technical error details to users.

## 5. Try-Catch Scope
- Place `try-catch` blocks in controllers/services, not in view widgets.
- Catch specific exception types (`ApiError`, `DioException`) before catching generic `Exception`.
- Always provide a fallback error message for unexpected exceptions.
