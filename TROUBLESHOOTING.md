# Syncora Troubleshooting Guide

Solutions for common issues and debugging techniques.

## Table of Contents

1. [Build Issues](#build-issues)
2. [Runtime Errors](#runtime-errors)
3. [Database Issues](#database-issues)
4. [State Management Issues](#state-management-issues)
5. [UI/Layout Problems](#uilayout-problems)
6. [Performance Issues](#performance-issues)
7. [Testing Issues](#testing-issues)
8. [Deployment Issues](#deployment-issues)

---

## Build Issues

### Issue: "Hive error: box not found"

**Symptoms:**
```
Exception: HiveError: Box not found. Did you forget to call Hive.openBox()?
```

**Cause:** Database not initialized before use.

**Solution:**
1. Ensure `DatabaseService.initializeDatabase()` is called in `main.dart`
2. Check that it's awaited:
   ```dart
   void main() async {
     WidgetsFlutterBinding.ensureInitialized();
     await DatabaseService.initializeDatabase();
     runApp(const MyApp());
   }
   ```

---

### Issue: "Package connectivity_plus not found"

**Symptoms:**
```
Error: 'package:connectivity_plus/connectivity_plus.dart' not found
```

**Solution:**
1. Run `flutter pub get`:
   ```bash
   flutter pub get
   ```
2. If still failing, clean and reinstall:
   ```bash
   flutter clean
   flutter pub get
   flutter pub get --outdated
   ```

---

### Issue: "Null safety errors"

**Symptoms:**
```
The argument type 'X?' can't be assigned to the parameter type 'X'
```

**Solution:**
1. Use null coalescing operator:
   ```dart
   task.description ?? 'No description'
   ```
2. Use null assertion only when certain:
   ```dart
   task.description!
   ```
3. Use null-aware operators:
   ```dart
   task.updatedAt?.toIso8601String()
   ```

---

### Issue: "Import resolution errors"

**Symptoms:**
```
Target of URI doesn't exist: 'package:syncora/features/task/...'
```

**Solution:**
1. Verify package name in `pubspec.yaml`:
   ```yaml
   name: syncora
   ```
2. Check file paths are correct (case-sensitive on Linux/Mac)
3. Run `flutter pub get`
4. Restart IDE

---

## Runtime Errors

### Issue: "Provider not initialized"

**Symptoms:**
```
Error: Could not find a provider for ProviderX
```

**Cause:** ProviderScope not wrapping the app.

**Solution:**
Ensure `main.dart` has:
```dart
@override
Widget build(BuildContext context) {
  return ProviderScope(
    child: MaterialApp.router(
      routerDelegate: router.routerDelegate,
      routeInformationProvider: router.routeInformationProvider,
      routeInformationParser: router.routeInformationParser,
    ),
  );
}
```

---

### Issue: "State not updating"

**Symptoms:**
- UI doesn't update after state change
- Controller actions run but UI stays same

**Causes & Solutions:**

1. **Not watching the provider:**
   ```dart
   // ❌ Wrong
   final state = ref.read(taskControllerProvider);
   
   // ✅ Correct
   final state = ref.watch(taskControllerProvider);
   ```

2. **Not calling controller notifier:**
   ```dart
   // ❌ Wrong
   ref.read(taskControllerProvider).fetchTasks();
   
   // ✅ Correct
   final controller = ref.read(taskControllerProvider.notifier);
   await controller.fetchTasks();
   ```

3. **Missing StateNotifier state update:**
   ```dart
   // ✅ Correct pattern
   state = TaskData(updatedTasks);
   ```

---

### Issue: "Infinity rebuild loop"

**Symptoms:**
- Hot reload hangs
- CPU spikes to 100%
- Console shows repeated same log

**Cause:** Provider watching itself causing infinite loop.

**Solution:**
1. Check for circular provider dependencies
2. Verify you're not calling `ref.watch()` in controller
3. Use `ref.read()` inside async functions:
   ```dart
   Future<void> fetchTasks() async {
     final repo = ref.read(taskRepositoryProvider); // Use read, not watch
     // ...
   }
   ```

---

## Database Issues

### Issue: "Box object type mismatch"

**Symptoms:**
```
Error: Trying to store a value of type 'TaskModel' in a 'Task' box
```

**Cause:** Type mismatch in Hive TypeAdapter.

**Solution:**
1. Verify `TaskModel` extends `Task`
2. Check Hive registration:
   ```dart
   Hive.registerAdapter(TaskModelAdapter());
   ```
3. Ensure JSON serialization is correct in `TaskModel`

---

### Issue: "Database locked / Cannot write"

**Symptoms:**
```
HiveError: Database is locked
```

**Cause:** Attempting to write while another operation is in progress.

**Solution:**
1. Use async/await properly:
   ```dart
   await box.add(task);  // Wait for completion
   ```
2. Check for multiple concurrent writes
3. Restart app if persists

---

### Issue: "Data not persisting"

**Symptoms:**
- Tasks created but disappear after restart
- Database shows empty

**Solution:**

1. **Check database initialization:**
   ```dart
   // In main.dart
   await DatabaseService.initializeDatabase();
   ```

2. **Verify box operations are awaited:**
   ```dart
   // ✅ Correct
   await box.add(task);
   
   // ❌ Wrong
   box.add(task);  // Not awaited
   ```

3. **Check file permissions:**
   - Ensure app has write access to app documents directory
   - Check storage permissions on Android

4. **Clear corrupted database:**
   ```bash
   # Delete app data
   flutter clean
   # Uninstall app from device/emulator
   adb uninstall com.example.syncora
   ```

---

### Issue: "Cannot clear or delete tasks"

**Symptoms:**
- Delete operations don't work
- Tasks still appear after deletion

**Solution:**
1. Verify task ID exists:
   ```dart
   final task = box.values.firstWhere((t) => t.id == id);
   // If throws, task doesn't exist
   ```

2. Use correct deletion method:
   ```dart
   // ✅ By key (if known)
   await box.delete(key);
   
   // ✅ By condition
   final key = box.values
     .toList()
     .indexWhere((t) => t.id == taskId);
   if (key > -1) await box.deleteAt(key);
   ```

---

## State Management Issues

### Issue: "TaskState.when error"

**Symptoms:**
```
Error: method 'when' not found on TaskState
```

**Cause:** Custom `when()` method not defined in `TaskState`.

**Solution:**
Ensure `TaskState` has the `when()` method:
```dart
abstract class TaskState {
  T when<T>({
    required T Function() loading,
    required T Function(List<Task> tasks) data,
    required T Function(String message) error,
  });
}

class TaskLoading extends TaskState {
  @override
  T when<T>({...}) => loading();
}
```

---

### Issue: "Controller not found in consumer"

**Symptoms:**
```
StateError: No provider found for taskControllerProvider
```

**Solution:**
1. Ensure using `ConsumerWidget` or `ConsumerStatefulWidget`:
   ```dart
   class MyScreen extends ConsumerWidget {  // Not StatelessWidget
     @override
     Widget build(BuildContext context, WidgetRef ref) {
       final controller = ref.read(taskControllerProvider.notifier);
       // ...
     }
   }
   ```

2. Add `ProviderScope` in main.dart

---

### Issue: "Async operation in build"

**Symptoms:**
```
Warning: Future ignored (not awaited) in build
```

**Cause:** Calling async methods in build function.

**Solution:**
Use `ref.listen` or `FutureProvider`:
```dart
// ❌ Wrong
@override
Widget build(BuildContext context, WidgetRef ref) {
  controller.fetchTasks();  // Don't do this!
  // ...
}

// ✅ Correct - Option 1: Use FutureProvider
@override
Widget build(BuildContext context, WidgetRef ref) {
  ref.watch(taskInitializerProvider);  // Auto-initializes
  // ...
}

// ✅ Correct - Option 2: Use lifecycle
@override
void initState() {
  super.initState();
  controller.fetchTasks();  // Safe here
}
```

---

## UI/Layout Problems

### Issue: "TextField state not updating"

**Symptoms:**
- Text entered in form doesn't show
- Controller value not updating

**Solution:**
Use `TextEditingController` with proper disposal:
```dart
class TaskForm extends ConsumerStatefulWidget {
  @override
  ConsumerState<TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends ConsumerState<TaskForm> {
  late TextEditingController controller;

  @override
  void initState() {
    super.initState();
    controller = TextEditingController();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextField(controller: controller);
  }
}
```

---

### Issue: "Dialog appearing behind keyboard"

**Symptoms:**
- Dialog content hidden by keyboard
- Can't see input fields

**Solution:**
Use `WillPopScope` and adjust dialog:
```dart
showDialog(
  context: context,
  useSafeArea: true,  // Add this
  builder: (context) => Dialog(
    child: SingleChildScrollView(  // Add this
      child: YourContent(),
    ),
  ),
);
```

---

### Issue: "ListTile/Card overflow"

**Symptoms:**
```
RenderFlex overflowed by X pixels on the right
```

**Cause:** Content wider than available space.

**Solution:**
Wrap text in `Expanded`:
```dart
// ❌ Wrong
Row(
  children: [
    Icon(Icons.task),
    Text('Very long title that overflows'),  // Overflows!
  ],
)

// ✅ Correct
Row(
  children: [
    Icon(Icons.task),
    Expanded(
      child: Text('Very long title that overflows'),
    ),
  ],
)
```

---

### Issue: "Navigation not working"

**Symptoms:**
- GoRouter routes not responding
- Push/pop not navigating

**Solution:**
1. Verify route defined in router:
   ```dart
   // Check lib/core/router/app_router.dart
   GoRoute(
     path: '/task/:id',
     builder: (context, state) => TaskDetail(
       id: state.pathParameters['id']!,
     ),
   ),
   ```

2. Use correct navigation:
   ```dart
   context.go('/tasks/123');  // Navigation
   context.push('/detail');   // With back button
   context.pop();             // Go back
   ```

---

## Performance Issues

### Issue: "Slow list rendering"

**Symptoms:**
- Jank/stuttering when scrolling task list
- High GPU usage

**Solution:**
1. Use `ListView.builder` instead of `ListView`:
   ```dart
   // ✅ Correct
   ListView.builder(
     itemCount: tasks.length,
     itemBuilder: (context, index) => TaskCard(tasks[index]),
   )
   ```

2. Optimize item widget:
   ```dart
   // Use const constructors
   const TaskCard(task: task);
   ```

3. Add `addRepaintBoundaries`:
   ```dart
   ListView.builder(
     addRepaintBoundaries: true,
     itemCount: tasks.length,
     itemBuilder: (context, index) => TaskCard(tasks[index]),
   )
   ```

---

### Issue: "High memory usage"

**Symptoms:**
- App slows down with many tasks
- "Low memory" warnings

**Solution:**
1. Limit task list pagination:
   ```dart
   const int tasksPerPage = 50;
   final displayTasks = allTasks.take(tasksPerPage).toList();
   ```

2. Dispose resources:
   ```dart
   @override
   void dispose() {
     controller.dispose();
     super.dispose();
   }
   ```

3. Unwatch unused providers:
   ```dart
   ref.invalidate(heavyProviderName);
   ```

---

### Issue: "Slow state updates"

**Symptoms:**
- Delay between action and UI update
- Controller calls slow

**Solution:**
1. Profile with DevTools:
   ```bash
   flutter run -d chrome --profile
   ```

2. Check for expensive operations in `when()`:
   ```dart
   // ❌ Avoid complex logic here
   state.when(
     data: (tasks) => expensive_filter(tasks),  // Slow!
   )
   
   // ✅ Precompute
   final filtered = state.maybeWhen(
     data: (tasks) => tasks.where((t) => t.status == pending).toList(),
     orElse: () => [],
   );
   ```

---

## Testing Issues

### Issue: "Mock provider not working"

**Symptoms:**
- Test still uses real provider
- Mocks ignored

**Solution:**
Use `ProviderContainer` with overrides:
```dart
test('create task', () async {
  final container = ProviderContainer(
    overrides: [
      taskRepositoryProvider.overrideWithValue(
        MockTaskRepository(),
      ),
    ],
  );
  
  expect(container, isNotNull);
});
```

---

### Issue: "Async test timeout"

**Symptoms:**
```
Test timed out after 30 seconds
```

**Solution:**
Increase timeout:
```dart
test('fetch tasks', () async {
  // ...
}, timeout: Timeout(Duration(seconds: 60)));
```

---

### Issue: "Widget test not building"

**Symptoms:**
```
Error: ProviderScope not found
```

**Solution:**
Wrap test widget in `ProviderScope`:
```dart
testWidgets('dashboard renders', (WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        home: DashboardScreen(),
      ),
    ),
  );
  
  expect(find.text('Tasks'), findsOneWidget);
});
```

---

## Deployment Issues

### Issue: "Apk build fails"

**Symptoms:**
```
Gradle error: ...build failed
```

**Solution:**
1. Clean build:
   ```bash
   flutter clean
   flutter pub get
   flutter build apk
   ```

2. Check Gradle version in `android/gradle/wrapper/gradle-wrapper.properties`
3. Verify Java SDK installed

---

### Issue: "IPA build fails"

**Symptoms:**
```
XCode error: ...linker command failed...
```

**Solution:**
1. Clean iOS build:
   ```bash
   flutter clean
   cd ios && rm -rf Pods Podfile.lock
   cd ..
   flutter pub get
   flutter build ios
   ```

2. Check iOS deployment target matches Flutter requirement (11.0+)

---

### Issue: "Web build bundle too large"

**Symptoms:**
- Build produces >10MB main.dart.js
- App loads slowly

**Solution:**
1. Build with release mode:
   ```bash
   flutter build web --release
   ```

2. Enable compression in deployment
3. Check for unused dependencies in `pubspec.yaml`

---

## Debug Tips

### Enable detailed logging

```dart
// In main.dart
import 'package:flutter/foundation.dart';

void main() {
  debugPrint = (message, {wrapWidth}) {
    print(message);  // Your logging
  };
  runApp(const MyApp());
}
```

### Use Flutter DevTools

```bash
flutter pub global activate devtools
devtools
```

Then connect with:
```
http://localhost:9100
```

### Check provider state

```dart
ref.listen(taskControllerProvider, (previous, next) {
  print('State changed: $previous -> $next');
});
```

### Debug database

```dart
Future<void> debugPrintDatabase() async {
  final box = DatabaseService.getTasksBox();
  print('Total tasks: ${box.length}');
  for (var task in box.values) {
    print('Task: $task');
  }
}
```

---

## Performance Checklist

- [ ] Using `ListView.builder` for lists
- [ ] Using `const` constructors where possible
- [ ] No heavy operations in `build()` method
- [ ] Proper disposal of controllers
- [ ] Not rebuilding entire tree on small changes
- [ ] Using `ref.read()` in async functions
- [ ] Proper provider dependencies (no circular refs)
- [ ] Images optimized and cached
- [ ] Database queries optimized
- [ ] Profiled with DevTools

---

## Common Commands

```bash
# Clean everything
flutter clean

# Get dependencies
flutter pub get

# Analyze code
flutter analyze

# Format code
dart format lib/

# Run tests
flutter test

# Build APK
flutter build apk --release

# Build IPA
flutter build ios --release

# Build Web
flutter build web --release

# Run with profile
flutter run --profile

# Debug output
flutter run -v
```

---

## Quick Resources

- **Flutter Docs:** https://flutter.dev/docs
- **Dart Docs:** https://dart.dev/guides
- **Riverpod:** https://riverpod.dev
- **GoRouter:** https://pub.dev/packages/go_router
- **Hive:** https://docs.hivedb.dev
- **Stack Overflow:** https://stackoverflow.com/questions/tagged/flutter

---

**Last Updated:** March 17, 2026
**Syncora Version:** 0.1.0

If issue not listed, please:
1. Check console for error messages
2. Search similar issues on GitHub
3. Ask in Flutter community Discord
