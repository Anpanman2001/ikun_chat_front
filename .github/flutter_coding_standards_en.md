# Flutter Coding Standards

## 1. Naming

### 1.1 Use UpperCamelCase for classes, enums, typedefs, extensions, and sealed classes

```dart
  class RobertMainPage { ... }
  
  // Dart 2.17+ supports enhanced enums with members, methods, and constructors
  enum AiuiPlayerState {
    buffering('Buffering'),
    play('Playing'),
    stop('Stopped');

    final String label;
    const AiuiPlayerState(this.label);
  }
  
  typedef AudioSliderProgressCallBack = Function(int index, double progress);
  
  // Dart 3.0+ sealed classes
  sealed class NetworkResult {}
  class Success extends NetworkResult { final String data; Success(this.data); }
  class Failure extends NetworkResult { final String error; Failure(this.error); }

  // Extensions
  extension StringExtension on String { ... }
```

### 1.2 Use lowerCamelCase for method names, parameter names, member variables, and local variables

```dart
  final UserBean userBean;
  
  late HttpRequest httpRequest;
  
  void audioPlay(String audioPath) {
    // ...
  }
```

### 1.3 Prefer lowerCamelCase for constant names

```dart
  const pi = 3.14;
  const defaultTimeout = 1000;
  
  class Dice {
    static final numberGenerator = Random();
  }
```

Not recommended:

```dart
  const PI = 3.14;
  const DefaultTimeout = 1000;
  
  class Dice {
    static final NUMBER_GENERATOR = Random();
  }
```

### 1.4 Use lowercase with underscores for source file names

```dart
  import 'aiui_util.dart';
  import 'login_page.dart';
```

Not recommended:

```dart
  import 'aiui-util.dart';
  import 'LoginPage.dart';
```

### 1.5 Do not use prefix letters for variable names

```
  audioWidget
```

Not recommended:

```
  mAudioWidget
```

### 1.6 Never use pinyin or Chinese characters in naming

Mixing pinyin with English or using Chinese characters directly in code naming is strictly prohibited.

### 1.7 Avoid non-standard abbreviations to prevent ambiguity

To achieve self-documenting code, use complete word combinations when naming any custom programming elements.


## 2. Import Ordering

Import order: Dart SDK libraries, Flutter libraries, third-party libraries, project libraries, relative path imports.

### 2.1 Import required Dart libraries before other imports

```dart
  import 'dart:async';
  import 'dart:convert';
  
  import 'package:login/login.dart';
  import 'package:robert/app.dart';
```

### 2.2 Import package libraries before relative imports

```dart
  import 'package:login/login.dart';
  import 'package:robert/app.dart';
  
  import 'util.dart';
```

### 2.3 Use `show` and `hide` to control import scope

When only a few items from a library are needed, use `show` to reduce namespace pollution:

```dart
  import 'package:flutter/material.dart' show Widget, BuildContext;
```


## 3. Control Statements

### 3.1 Always use braces in `if/else` statements

```dart
  if (isPlaying) {
    print('pause');
  } else {
    print('play');
  }
```

### Exception

An `if` statement with no `else` clause where the entire `if` statement and the body fit on one line. In this case, you may omit the braces:

```dart
  if (arg == null) return defaultValue;
```

### 3.2 Prefer switch expressions and pattern matching (Dart 3.0+)

Dart 3.0 introduced pattern matching and switch expressions for more concise and safer code.

#### Switch expressions (replacing verbose switch-case statements)

```dart
  // Recommended: switch expression
  String getLabel(AiuiPlayerState state) => switch (state) {
    AiuiPlayerState.buffering => 'Buffering',
    AiuiPlayerState.play => 'Playing',
    AiuiPlayerState.stop => 'Stopped',
  };
```

#### if-case pattern matching

```dart
  // Recommended: if-case syntax
  if (json case {'name': String name, 'age': int age}) {
    print('$name is $age years old');
  }
```

#### Sealed classes with exhaustiveness checking

```dart
  sealed class NetworkResult {}
  class Success extends NetworkResult { final String data; Success(this.data); }
  class Failure extends NetworkResult { final String error; Failure(this.error); }

  // The compiler ensures all subclasses are handled
  String handleResult(NetworkResult result) => switch (result) {
    Success(data: final d) => 'Success: $d',
    Failure(error: final e) => 'Failure: $e',
  };
```


## 4. Comments

### 4.1 All enum type fields must have comments explaining the purpose of each value

### 4.2 When code is modified, comments must be updated accordingly, especially for parameters, return values, exceptions, and core logic

### 4.3 Be cautious when commenting out code. Provide a detailed explanation above rather than simply commenting it out. If it is unused, delete it.

### 4.4 Good naming and code structure are self-documenting. Comments should be concise, accurate, and to the point.

### 4.5 Use `///` doc comments instead of `//` for public API documentation

```dart
  /// User login
  ///
  /// [username] the username
  /// [password] the password
  /// Returns the login result; throws [AuthException] on failure
  Future<User> login(String username, String password) async { ... }
```


## 5. General Usage

### 5.1 Strings

#### Prefer template strings

```dart
'Hello, $name! You are ${year - birth} years old.';
```

#### Avoid braces when not needed

```dart
  'Hi, $name!'
  "Wear your wildest $decade's outfit."
```

Not recommended:

```dart
  'Hello, ' + name + '! You are ' + (year - birth).toString() + ' y...';
```

Not recommended:

```dart
  'Hi, ${name}!'
  "Wear your wildest ${decade}'s outfit."
```

### 5.2 Collections

#### (1) Use collection literals whenever possible

```dart
  final users = <User>[];
  final params = <String, dynamic>{};
  final tags = <String>{}; // Set literal
```

Not recommended:

```dart
  // In Dart 3.0+, no-argument constructors have been removed; the following will cause a compile error
  var users = List();
  var params = Map();
```

#### (2) Do not use `.length` to check if a collection is empty

```dart
if (users.isEmpty) return 'users is empty';
if (users.isNotEmpty) return 'users is not empty';
```

Not recommended:

```dart
  if (users.length == 0) return 'users is empty';
  if (!users.isEmpty) return 'users is not empty';
```

#### (3) Consider using higher-order methods to transform sequences

When you have a collection and want to produce a new modified collection, using `.map()`, `.where()`, and similar methods is often shorter and more declarative:

```dart
  final chosenNames = users
      .where((user) => user.isChoose)
      .map((user) => user.name)
      .toList();
```

#### (4) Use collection operators (Dart 2.3+)

```dart
  // Use spread operators and if/for to build collections
  final widgets = [
    const Header(),
    ...items.map((item) => ItemWidget(item: item)),
    if (showFooter) const Footer(),
    for (final tag in tags) TagWidget(tag: tag),
  ];
```

#### (5) Avoid using `Iterable.forEach()` with function literals

In Dart, the idiomatic way to iterate over a sequence is to use a loop:

```dart
for (final person in people) {
  ...
}
```

Not recommended:

```dart
  people.forEach((person) {
    ...
  });
```

### 5.3 Parameters

#### (1) Use the `required` keyword to mark required named parameters

Dart 2.12+ null safety requires non-nullable named parameters to have a default value or be marked as `required`:

```dart
  // Recommended: use the required keyword (not the annotation)
  void insert(Object item, {required int at}) { ... }
  
  Widget buildCard({required String title, String? subtitle}) { ... }
```

Not recommended:

```dart
  // The @required annotation is deprecated; use the required keyword instead
  void insert(Object item, {@required int at}) { ... }
```

#### (2) Use `=` to separate named parameters from their default values

```dart
  void insert(Object item, {int at = 0}) { ... }
```

Not recommended:

```dart
  // Dart 3.0 removed ":" as the default value separator; the following will cause a compile error
  void insert(Object item, {int at: 0}) { ... }
```

#### (3) Do not use explicit `null` as a default value for nullable parameters

Nullable parameters implicitly default to `null` when no default value is provided:

```dart
void error([String? message]) {
  stderr.write(message ?? '\n');
}
```

Not recommended:

```dart
void error([String? message = null]) {
  stderr.write(message ?? '\n');
}
```

### 5.4 Variables

#### (1) Properly distinguish nullable and non-nullable types

Dart 3.x enforces sound null safety. Non-nullable variables must be initialized before use and cannot be assigned `null`:

```dart
  // Non-nullable local variable, must be initialized
  int count = 0;

  // Mark nullable types with ?
  int? _nextId;

  // Use late for deferred initialization (ensure it is assigned before use)
  late final String name;
```

Not recommended:

```dart
  int? _nextId = null;  // No need to explicitly assign null; nullable types default to null
```

#### (2) Prefer `final` for local variables that will not be reassigned

```dart
  // Recommended
  final name = user.name;
  final users = <User>[];

  // Not recommended
  var name = user.name; // Use final if it won't be reassigned
  String name = user.name; // Same as above
```

#### (3) Use the `late` keyword appropriately

`late` is suitable for non-nullable variables that cannot be initialized at declaration but are guaranteed to be assigned before use:

```dart
  class MyWidget extends StatefulWidget {
    // ...
  }

  class _MyWidgetState extends State<MyWidget> {
    late final TextEditingController _controller;

    @override
    void initState() {
      super.initState();
      _controller = TextEditingController();
    }

    @override
    void dispose() {
      _controller.dispose();
      super.dispose();
    }
  }
```

> **Note**: Overusing `late` turns compile-time errors into runtime errors. Ensure `late` variables are always assigned before use.

#### (4) Avoid storing values that can be computed

Not recommended:

```dart
  class Circle {
    double radius;
    double area;
    double circumference;
  
    Circle(double radius)
        : radius = radius,
          area = pi * radius * radius,
          circumference = pi * 2.0 * radius;
  }
```

Issues with the above code:
- Wastes memory
- Caching problem — how do you know when the cache is stale and needs recalculation?

Recommended:

```dart
  class Circle {
    final double radius;
  
    const Circle(this.radius);
  
    double get area => pi * radius * radius;
    double get circumference => pi * 2.0 * radius;
  }
```

### 5.5 Constructors

#### (1) Use initializing formals whenever possible

Not recommended:

```dart
  class Point {
    double x, y;
    Point(double x, double y) {
      this.x = x;
      this.y = y;
    }
  }
```

Recommended:

```dart
class Point {
  final double x, y;
  const Point(this.x, this.y);
}
```

#### (2) Use super parameters to simplify parent constructor calls (Dart 2.17+)

Recommended:

```dart
  class MyButton extends StatelessWidget {
    final String label;

    const MyButton({super.key, required this.label});

    @override
    Widget build(BuildContext context) => Text(label);
  }
```

Not recommended:

```dart
  class MyButton extends StatelessWidget {
    final String label;

    const MyButton({Key? key, required this.label}) : super(key: key);

    @override
    Widget build(BuildContext context) => Text(label);
  }
```

#### (3) Do not use `new`; use `const` whenever possible

Recommended:

```dart
  Widget build(BuildContext context) {
    return const Row(
      children: [
        ElevatedButton(
          child: Text('Increment'),
        ),
        Text('Click!'),
      ],
    );
  }
```

Not recommended:

```dart
  Widget build(BuildContext context) {
    return new Row(
      children: [
        new RaisedButton(  // RaisedButton is deprecated; use ElevatedButton instead
          child: new Text('Increment'),
        ),
        new Text('Click!'),
      ],
    );
  }
```

> **Tip**: `const` constructors prevent unnecessary Widget rebuilds, improving performance. Consider enabling the `prefer_const_constructors` lint rule in `analysis_options.yaml`.

### 5.6 Async

#### (1) Prefer async/await over raw futures

The async/await syntax improves readability and allows you to use all Dart control flow structures in asynchronous code:

```dart
  Future<int> countActivePlayers(String teamName) async {
    try {
      final team = await downloadTeam(teamName);
      if (team == null) return 0;
      final players = await team.roster;
      return players.where((player) => player.isActive).length;
    } catch (e) {
      log.error(e);
      return 0;
    }
  }
```

#### (2) Avoid unnecessary async

If the method body simply `return await`s a Future, return the Future directly (unless try-catch is needed):

```dart
  // Recommended
  Future<String> fetchData() => httpClient.get('/data');

  // Not recommended (unnecessary async)
  Future<String> fetchData() async {
    return await httpClient.get('/data');
  }

  // Exception: keep async when try-catch is needed
  Future<String> fetchData() async {
    try {
      return await httpClient.get('/data');
    } catch (e) {
      return 'fallback';
    }
  }
```

### 5.7 UIKit Usage (color, font, etc.)

#### Define in mb_color_set.dart first, then use

Recommended:

Colors defined in mb_color_set.dart:

```dart
  Container(color: MBColorSet.textStatusSuccessType.value())
```

Not recommended:

```dart
  Container(color: Color(0xCCFFFFFF))
```

### 5.8 Image Assets

#### Define in images.dart first, then use

Recommended:

Define in images.dart:

```dart
  static const String settingIcon = 'assets/images/setting_icon.webp';
  DecorationImage(
    image: AssetImage(Images.settingIcon),
    fit: BoxFit.fill,
  )
```

Not recommended:

```dart
  DecorationImage(
    image: AssetImage('assets/images/setting_icon.webp'),
    fit: BoxFit.fill,
  )
```

### 5.9 Types

#### (1) Prefer type inference; avoid redundant type annotations

```dart
  // Recommended: type can be inferred from the right-hand side
  final name = 'Forlan';
  final users = <User>[];
  final result = await fetchData();

  // Not recommended: redundant type annotation
  final String name = 'Forlan';
  final List<User> users = <User>[];
```

#### (2) Declare types for function return values and parameters

```dart
  // Recommended: explicitly declare return type and parameter types
  Future<User> getUser(int id) async { ... }

  // Not recommended: omitting the return type
  getUser(id) async { ... }
```

### 5.10 Records (Dart 3.0+)

When you need to return multiple values from a function, use record types instead of custom classes or lists:

```dart
  // Recommended: use record types
  (String, int) getUserInfo() {
    return ('Forlan', 25);
  }

  // Named field records
  ({String name, int age}) getUserInfo() {
    return (name: 'Forlan', age: 25);
  }

  // Usage
  final (name, age) = getUserInfo();
```


## 6. Null Safety Best Practices

Dart 3.x enforces Sound Null Safety. Here are the key principles:

### 6.1 Default to non-nullable types; only use `?` when the value can genuinely be `null`

```dart
  // Recommended
  String name = 'default';
  int count = 0;

  // Only use nullable types when the value can genuinely be null
  String? middleName; // The user may not have a middle name
```

### 6.2 Avoid using the `!` operator (bang operator) on non-null values

The `!` operator bypasses null safety checks and may cause runtime exceptions. Prefer null-safe approaches:

```dart
  // Recommended: use if + type promotion
  void greet(String? name) {
    if (name != null) {
      print(name.length); // name has been promoted to String
    }
  }

  // Recommended: use ?? to provide a default value
  final displayName = user.name ?? 'Anonymous';

  // Not recommended: force unwrapping
  print(user.name!.length); // May throw an exception
```

### 6.3 Leverage type promotion

Dart's flow analysis can automatically promote nullable types to non-nullable after a null check:

```dart
  void process(String? input) {
    if (input == null) return;
    // Here input has been automatically promoted to String (non-nullable); no need for !
    print(input.length);
  }
```


## 7. Static Analysis and Code Quality

### 7.1 Configure `analysis_options.yaml`

Use the officially recommended lint rule set:

```yaml
  include: package:flutter_lints/flutter.yaml
  # Or stricter:
  # include: package:very_good_analysis/analysis_options.yaml

  linter:
    rules:
      - prefer_const_constructors
      - prefer_const_declarations
      - prefer_final_locals
      - avoid_print
      - require_trailing_commas
```

### 7.2 Use trailing commas

Adding trailing commas at the end of multi-argument function calls and collection literals allows `dart format` to automatically format them into multiple lines, improving readability and diff-friendliness:

```dart
  // Recommended: trailing commas produce cleaner formatting
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: const Text(
        'Hello',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
```
