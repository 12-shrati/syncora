# Contributing to Syncora

Thank you for your interest in contributing to Syncora! This document provides guidelines and instructions for contributing.

## Code of Conduct

Please be respectful and constructive in all interactions. We're committed to providing a welcoming and inspiring community.

## How Can I Contribute?

### Reporting Bugs
- **Check existing issues** - Avoid duplicate reports
- **Provide details** - Include error messages, stack traces, device info
- **Steps to reproduce** - Clear, step-by-step reproduction
- **Expected behavior** - What should happen
- **Actual behavior** - What actually happens

### Suggesting Features
- **Check existing issues** - Feature might already be planned
- **Clear description** - Explain the feature clearly
- **Use cases** - Why is this feature needed?
- **Examples** - Show how it would work

### Pull Requests
- **Fork the repository** - Create your own copy
- **Create feature branch** - `git checkout -b feature/your-feature`
- **Make changes** - Follow code style guidelines
- **Write tests** - Add unit/widget tests
- **Update docs** - Update README if needed
- **Commit clearly** - Use meaningful commit messages
- **Push & open PR** - Describe changes in PR description

## Development Setup

### Prerequisites
- Flutter 3.11.1+
- Dart 3.11.1+
- Git
- Code editor (VS Code recommended)

### Local Setup
```bash
# Clone your fork
git clone https://github.com/YOUR_USERNAME/syncora.git
cd syncora

# Add upstream
git remote add upstream https://github.com/ORIGINAL_USERNAME/syncora.git

# Install dependencies
flutter pub get

# Run app
flutter run
```

## Code Style Guidelines

### Dart/Flutter Standards
- Follow [Dart Style Guide](https://dart.dev/guides/language/effective-dart)
- Use `const` constructors when possible
- Avoid mutable global state
- Use meaningful variable names
- Max line length: 100 characters
- Use `final` for non-reassigned variables

### File Structure
```dart
// 1. Imports (organized)
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// ... more imports, organized by type

// 2. Constants
const kDefaultPadding = 16.0;

// 3. Class definition
class MyClass {
  // Properties
  final String name;
  
  // Constructor
  MyClass({required this.name});
  
  // Methods
  void doSomething() {}
}
```

### Naming Conventions
```dart
// Classes: PascalCase
class TaskCard {}

// Variables/Functions: camelCase
String taskTitle = '';
void updateTask() {}

// Constants: camelCase
const kMaxItems = 100;

// Private: leading underscore
class _PrivateWidget {}
void _privateMethod() {}
```

### Documentation
```dart
/// Clear, concise description of what this does.
/// 
/// More detailed explanation if needed.
/// 
/// Example:
/// ```dart
/// myFunction('example');
/// ```
void myFunction(String param) {
  // Implementation
}
```

## Architecture Guidelines

### Following Clean Architecture
1. **Domain Layer** - Business logic (entities, repositories, use cases)
2. **Data Layer** - Data sources and repository implementations
3. **Presentation Layer** - UI components and state management

### State Management with Riverpod
- Use `Provider` for immutable values
- Use `StateNotifierProvider` for mutable state
- Use `FutureProvider` for async operations
- Keep logic in controllers, not widgets

### Repository Pattern
```dart
// Abstract interface
abstract class MyRepository {
  Future<List<Item>> getItems();
}

// Implementation
class MyRepositoryImpl implements MyRepository {
  @override
  Future<List<Item>> getItems() async {
    // Implementation
  }
}
```

## Testing

### Unit Tests
```dart
test('TaskController creates task', () async {
  final controller = TaskController(...);
  await controller.createTask('Test');
  expect(controller.state, isA<TaskData>());
});
```

### Widget Tests
```dart
testWidgets('DashboardScreen shows tasks', (WidgetTester tester) async {
  await tester.pumpWidget(MyApp());
  expect(find.byType(TaskCard), findsWidgets());
});
```

### Test Coverage
- Aim for 80%+ coverage
- Test edge cases and error scenarios
- Test state transitions

Run tests:
```bash
flutter test
```

## Commit Guidelines

### Conventional Commits Format
```
<type>(<scope>): <subject>

<body>

<footer>
```

### Types
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation
- `style`: Code style (formatting, etc.)
- `refactor`: Code refactoring
- `perf`: Performance improvement
- `test`: Adding/updating tests
- `chore`: Maintenance tasks

### Examples
```
feat(task): add task filtering by status
fix(dashboard): fix offline banner positioning
docs(readme): update installation instructions
test(task-controller): add unit tests
```

## Pull Request Process

1. **Create Feature Branch**
   ```bash
   git checkout -b feature/descriptive-name
   ```

2. **Make Changes**
   - Keep commits atomic
   - Follow code style
   - Add tests
   - Update docs

3. **Push to Your Fork**
   ```bash
   git push origin feature/descriptive-name
   ```

4. **Open Pull Request**
   - Clear title and description
   - Reference related issues
   - Explain changes clearly
   - Link to relevant docs

5. **PR Template**
   ```markdown
   ## Description
   Brief description of changes
   
   ## Related Issues
   Fixes #123
   
   ## Changes
   - Change 1
   - Change 2
   
   ## Tests
   - Test 1
   - Test 2
   
   ## Checklist
   - [ ] Code follows style guidelines
   - [ ] Tests added/updated
   - [ ] Documentation updated
   - [ ] No breaking changes
   ```

6. **Address Feedback**
   - Make requested changes
   - Update PR as needed
   - Respond to comments

## Review Process

### Reviewers Will Check
- Code quality and style
- Tests coverage
- Documentation
- Architecture compliance
- Performance implications
- Breaking changes

### Approval Process
- Need at least 1 approval
- All CI checks must pass
- No merge conflicts
- Recent feedback addressed

## Project Structure Review

When adding new features:

```
lib/features/new_feature/
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
├── data/
│   ├── models/
│   ├── datasources/
│   └── repositories/
├── presentation/
│   ├── controllers/
│   ├── providers/
│   ├── states/
│   ├── screens/
│   └── widgets/
└── exports.dart
```

## Documentation Standards

### Code Comments
```dart
// Good: explains WHY, not WHAT
// We use Hive for offline-first architecture
final box = DatabaseService.getTasksBox();

// Avoid: obvious comments
final name = 'John'; // Set name to John
```

### Documentation Files
- Update README for user-facing changes
- Create feature docs for complex features
- Keep docs in sync with code

## Performance Considerations

- Use `const` constructors
- Implement efficient list building (ListView.builder)
- Cache expensive computations
- Use selectors in Riverpod for optimization
- Profile app with DevTools

## Security Best Practices

- Never hardcode sensitive data
- Use environment variables/secrets
- Validate all inputs
- Handle errors gracefully
- Don't log sensitive information
- Keep dependencies updated

## Deployment Checklist

- [ ] Version updated in pubspec.yaml
- [ ] CHANGELOG updated
- [ ] All tests passing
- [ ] Code reviewed
- [ ] Production build tested
- [ ] Documentation updated
- [ ] Release notes prepared

## Getting Help

- **Discord/Community** - Ask in community channels
- **Issues** - Check existing issues
- **Discussions** - Start a discussion for questions
- **Documentation** - Review project docs
- **Code Examples** - Check existing implementations

## Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Riverpod Documentation](https://riverpod.dev)
- [Dart Language Guide](https://dart.dev/guides/language)
- [Clean Architecture](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)
- [SOLID Principles](https://en.wikipedia.org/wiki/SOLID)

## Recognition

Contributors will be recognized:
- In README contributors section
- In release notes
- With GitHub contributor badge

## Questions?

- Check existing documentation
- Open an issue for clarification
- Ping maintainers for guidance
- Join community discussions

---

**Thank you for contributing to Syncora! 🎉**

Your contributions make this project better for everyone.
