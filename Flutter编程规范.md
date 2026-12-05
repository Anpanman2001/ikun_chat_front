# Flutter编程规范

## 一、命名


### 1、类、枚举、typedef、扩展（extension）、密封类（sealed class）使用大驼峰风格

```dart
  class RobertMainPage { ... }
  
  // Dart 2.17+ 支持增强枚举，可以拥有成员、方法和构造函数
  enum AiuiPlayerState {
    buffering('缓冲中'),
    play('播放中'),
    stop('已停止');

    final String label;
    const AiuiPlayerState(this.label);
  }
  
  typedef AudioSliderProgressCallBack = Function(int index, double progress);
  
  // Dart 3.0+ 密封类
  sealed class NetworkResult {}
  class Success extends NetworkResult { final String data; Success(this.data); }
  class Failure extends NetworkResult { final String error; Failure(this.error); }

  // 扩展
  extension StringExtension on String { ... }
```

### 2、方法名、参数名、成员变量、局部变量都统一使用小驼峰风格

```dart
  final UserBean userBean;
  
  late HttpRequest httpRequest;
  
  void audioPlay(String audioPath) {
    // ...
  }
```

### 3、优先使用小驼峰法作为常量命名

```dart
  const pi = 3.14;
  const defaultTimeout = 1000;
  
  class Dice {
    static final numberGenerator = Random();
  }
```

不推荐如下写法：

```dart
  const PI = 3.14;
  const DefaultTimeout = 1000;
  
  class Dice {
    static final NUMBER_GENERATOR = Random();
  }
```

### 4、使用小写加下划线来命名源文件

```dart
  import 'aiui_util.dart';
  import 'login_page.dart';
```

不推荐如下写法：

```dart
  import 'aiui-util.dart';
  import 'LoginPage.dart';
```


#### 5、不使用前缀字母命名变量

```
  audioWidget
```

不推荐如下写法：

```
  mAudioWidget
```

#### 6. 代码中的命名严禁使用拼音、中文

代码中的命名严禁使用拼音与英文混合的方式，更不允许直接使用中文的方式。


#### 7. 杜绝不规范的缩写，避免望文不知义

为了达到代码自解释的目标，任何自定义编程元素在命名时，使用尽量完整的单词组合来表达其意。


## 二、导入排序

引用顺序：dart sdk内的库、flutter内的库、第三方库、自己的库、相对路径引用

### 1、在其他引入之前引入所需的dart库

```dart
  import 'dart:async';
  import 'dart:convert';
  
  import 'package:login/login.dart';
  import 'package:robert/app.dart';
```

### 2、在相对引入之前先引入在包中的库

```dart
  import 'package:login/login.dart';
  import 'package:robert/app.dart';
  
  import 'util.dart';
```

### 3、合理使用 `show` 和 `hide` 控制导入范围

当只需要库中的少量内容时，使用 `show` 减少命名空间污染：

```dart
  import 'package:flutter/material.dart' show Widget, BuildContext;
```


## 三、控制语句

### 1、在 `if/else` 语句中必须使用大括号

```dart
  if (isPlaying) {
    print('pause');
  } else {
    print('play');
  }
```

### 例外
一个if语句没有else子句，其中整个if语句和then主体都适合一行。在这种情况下，如果你喜欢的话，你可以去掉大括号

```dart
  if (arg == null) return defaultValue;
```

### 2、优先使用 switch 表达式和模式匹配（Dart 3.0+）

Dart 3.0 引入了模式匹配和 switch 表达式，代码更简洁安全。

#### switch 表达式（替代冗长的 switch-case 语句）

```dart
  // 推荐：switch 表达式
  String getLabel(AiuiPlayerState state) => switch (state) {
    AiuiPlayerState.buffering => '缓冲中',
    AiuiPlayerState.play => '播放中',
    AiuiPlayerState.stop => '已停止',
  };
```

#### if-case 模式匹配

```dart
  // 推荐：if-case 语法
  if (json case {'name': String name, 'age': int age}) {
    print('$name is $age years old');
  }
```

#### 密封类（sealed class）配合穷举检查

```dart
  sealed class NetworkResult {}
  class Success extends NetworkResult { final String data; Success(this.data); }
  class Failure extends NetworkResult { final String error; Failure(this.error); }

  // 编译器会确保所有子类都被处理
  String handleResult(NetworkResult result) => switch (result) {
    Success(data: final d) => '成功: $d',
    Failure(error: final e) => '失败: $e',
  };
```


## 四、注释

### 1. 所有的枚举类型字段必须要有注释，说明每个数据项的用途

### 2. 代码修改的同时，注释也要进行相应的修改，尤其是参数、返回值、异常、核心逻辑等的修改

### 3. 谨慎注释掉代码。在上方详细说明，而不是简单地注释掉。如果无用，则删除。

### 4. 好的命名、代码结构是自解释的，注释力求精简准确、表达到位。

### 5. 使用 `///` 文档注释而非 `//` 为公共 API 添加说明

```dart
  /// 用户登录
  ///
  /// [username] 用户名
  /// [password] 密码
  /// 返回登录结果，失败时抛出 [AuthException]
  Future<User> login(String username, String password) async { ... }
```


## 五、常规用法

### 1、字符串的使用

#### 优先使用模板字符串

```dart
'Hello, $name! You are ${year - birth} years old.';
```

#### 在不需要的时候，避免使用花括号

```dart
  'Hi, $name!'
  "Wear your wildest $decade's outfit."
```

不推荐如下写法：

```dart
  'Hello, ' + name + '! You are ' + (year - birth).toString() + ' y...';
```

不推荐如下写法：

```dart
  'Hi, ${name}!'
  "Wear your wildest ${decade}'s outfit."
```

### 2、集合使用

####  （1）尽可能使用集合字面量

```dart
  final users = <User>[];
  final params = <String, dynamic>{};
  final tags = <String>{}; // Set 字面量
```

不推荐如下写法：

```dart
  // Dart 3.0+ 中无参构造函数已被移除，以下写法将编译报错
  var users = List();
  var params = Map();
```

#### （2）不要使用.length查看集合是否为空

```dart
if (users.isEmpty) return 'users is empty';
if (users.isNotEmpty) return 'users is not empty';
```

不推荐如下写法：

```dart
  if (users.length == 0) return 'users is empty';
  if (!users.isEmpty) return 'users is not empty';
```

#### （3）考虑使用高阶方法转换序列

如果有一个集合，并且希望从中生成一个新的修改后的集合，那么使用.map()、.where()方便的方法通常更短，也更具有声明性

```dart
  final chosenNames = users
      .where((user) => user.isChoose)
      .map((user) => user.name)
      .toList();
```

#### （4）善用集合操作符（Dart 2.3+）

```dart
  // 使用展开操作符和 if/for 构建集合
  final widgets = [
    const Header(),
    ...items.map((item) => ItemWidget(item: item)),
    if (showFooter) const Footer(),
    for (final tag in tags) TagWidget(tag: tag),
  ];
```

#### （5）避免使用带有函数字面量的Iterable.forEach()

在Dart中，如果你想遍历一个序列，惯用的方法是使用循环。

```dart
for (final person in people) {
  ...
}
```

不推荐如下写法：

```dart
  people.forEach((person) {
    ...
  });
```

###  3、参数的使用

#### （1）使用 `required` 关键字标记必需的命名参数

Dart 2.12+ 的空安全要求非空命名参数必须有默认值或标记为 `required`。

```dart
  // 推荐：使用 required 关键字（非注解）
  void insert(Object item, {required int at}) { ... }
  
  Widget buildCard({required String title, String? subtitle}) { ... }
```

不推荐如下写法：

```dart
  // @required 注解已废弃，请改用 required 关键字
  void insert(Object item, {@required int at}) { ... }
```

#### （2）使用 `=` 将命名参数与其默认值分割开

```dart
  void insert(Object item, {int at = 0}) { ... }
```

不推荐如下写法：

```dart
  // Dart 3.0 已移除 ":" 作为默认值分隔符，以下写法将编译报错
  void insert(Object item, {int at: 0}) { ... }
```

#### （3）可空参数不要使用显式默认值 `null`

可空参数在不提供默认值时，隐式默认值就是 `null`。

```dart
void error([String? message]) {
  stderr.write(message ?? '\n');
}
```

不推荐如下写法:

```dart
void error([String? message = null]) {
  stderr.write(message ?? '\n');
}
```

###  4、变量

#### （1）正确区分可空与非空类型

Dart 3.x 强制启用空安全。非空类型的变量必须在使用前初始化，不能赋值为 `null`。

```dart
  // 非空局部变量，必须初始化
  int count = 0;

  // 可空类型使用 ? 标记
  int? _nextId;

  // 延迟初始化使用 late（确保在使用前赋值）
  late final String name;
```

不推荐如下写法：

```dart
  int? _nextId = null;  // 不需要显式赋 null，可空类型默认就是 null
```

#### （2）优先使用 `final` 声明不会被重新赋值的局部变量

```dart
  // 推荐
  final name = user.name;
  final users = <User>[];

  // 不推荐
  var name = user.name; // 如果后续不会重新赋值，应该用 final
  String name = user.name; // 同上
```

#### （3）合理使用 `late` 关键字

`late` 适用于无法在声明时初始化、但确保在使用前会被赋值的非空变量：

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

> **注意**：滥用 `late` 会将编译期错误变为运行时错误，请确保 `late` 变量在使用前一定会被赋值。

#### （4）避免储存你能计算的东西

应该避免的写法：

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

如上代码问题：
- 浪费内存
- 缓存的问题是无效——如何知道何时缓存过期需要重新计算？

推荐的写法如下：

```dart
  class Circle {
    final double radius;
  
    const Circle(this.radius);
  
    double get area => pi * radius * radius;
    double get circumference => pi * 2.0 * radius;
  }
```

### 5、构造函数

#### （1）尽可能使用初始化的形式

不推荐如下写法：

```dart
  class Point {
    double x, y;
    Point(double x, double y) {
      this.x = x;
      this.y = y;
    }
  }
```

推荐如下写法：

```dart
class Point {
  final double x, y;
  const Point(this.x, this.y);
}
```

#### （2）使用 super 参数简化父类构造函数调用（Dart 2.17+）

推荐写法：

```dart
  class MyButton extends StatelessWidget {
    final String label;

    const MyButton({super.key, required this.label});

    @override
    Widget build(BuildContext context) => Text(label);
  }
```

不推荐如下写法：

```dart
  class MyButton extends StatelessWidget {
    final String label;

    const MyButton({Key? key, required this.label}) : super(key: key);

    @override
    Widget build(BuildContext context) => Text(label);
  }
```

#### （3）不要使用 `new`，尽可能使用 `const`

推荐写法：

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

不推荐如下写法：

```dart
  Widget build(BuildContext context) {
    return new Row(
      children: [
        new RaisedButton(  // RaisedButton 已废弃，请改用 ElevatedButton
          child: new Text('Increment'),
        ),
        new Text('Click!'),
      ],
    );
  }
```

> **提示**：`const` 构造函数可以避免不必要的 Widget 重建，提升性能。建议在 `analysis_options.yaml` 中启用 `prefer_const_constructors` lint 规则。

### 6、异步

#### （1）优先使用 async/await 代替原始的 futures

async/await语法提高了可读性，允许你在异步代码中使用所有Dart控制流结构。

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

#### （2）避免不必要的 async

如果方法体仅仅是 `return await` 一个 Future，可以直接返回该 Future（除非需要 try-catch）：

```dart
  // 推荐
  Future<String> fetchData() => httpClient.get('/data');

  // 不推荐（无必要的 async）
  Future<String> fetchData() async {
    return await httpClient.get('/data');
  }

  // 例外：需要 try-catch 时保留 async
  Future<String> fetchData() async {
    try {
      return await httpClient.get('/data');
    } catch (e) {
      return 'fallback';
    }
  }
```

### 7、UIKit 的使用（color, font等）

#### 在mb_color_set.dart文件中先定义，再使用

推荐写法：

mb_color_set.dart 中定义的 color

```dart
  Container(color: MBColorSet.textStatusSuccessType.value())
```

不推荐如下写法：

```dart
  Container(color: Color(0xCCFFFFFF))
```

### 8、资源图片使用

#### 在images.dart文件中先定义，再使用

推荐写法：

images.dart中定义 

```dart
  static const String settingIcon = 'assets/images/setting_icon.webp';
  DecorationImage(
    image: AssetImage(Images.settingIcon),
    fit: BoxFit.fill,
  )
```

不推荐如下写法：

```dart
  DecorationImage(
    image: AssetImage('assets/images/setting_icon.webp'),
    fit: BoxFit.fill,
  )
```

### 9、类型使用

#### （1）优先使用类型推断，避免多余的类型标注

```dart
  // 推荐：类型可从右侧推断
  final name = 'Forlan';
  final users = <User>[];
  final result = await fetchData();

  // 不推荐：冗余的类型标注
  final String name = 'Forlan';
  final List<User> users = <User>[];
```

#### （2）函数返回类型和参数应声明类型

```dart
  // 推荐：显式声明返回类型和参数类型
  Future<User> getUser(int id) async { ... }

  // 不推荐：省略返回类型
  getUser(id) async { ... }
```

### 10、记录类型（Records）的使用（Dart 3.0+）

当需要从函数返回多个值时，使用记录类型代替自定义类或列表：

```dart
  // 推荐：使用记录类型
  (String, int) getUserInfo() {
    return ('Forlan', 25);
  }

  // 命名字段记录
  ({String name, int age}) getUserInfo() {
    return (name: 'Forlan', age: 25);
  }

  // 使用
  final (name, age) = getUserInfo();
```


## 六、空安全最佳实践

Dart 3.x 强制启用空安全（Sound Null Safety），以下是关键原则：

### 1、默认使用非空类型，仅在值确实可能为 `null` 时使用 `?`

```dart
  // 推荐
  String name = 'default';
  int count = 0;

  // 仅在确实可能为 null 时使用可空类型
  String? middleName; // 用户可能没有中间名
```

### 2、避免对非空值使用 `!` 操作符（bang operator）

`!` 操作符会绕过空安全检查，可能导致运行时异常。优先使用空安全的方式处理：

```dart
  // 推荐：使用 if + 类型提升
  void greet(String? name) {
    if (name != null) {
      print(name.length); // name 已被提升为 String
    }
  }

  // 推荐：使用 ?? 提供默认值
  final displayName = user.name ?? 'Anonymous';

  // 不推荐：强制解包
  print(user.name!.length); // 可能抛出异常
```

### 3、利用类型提升（Type Promotion）

Dart 的流分析可以在空检查后自动将可空类型提升为非空类型：

```dart
  void process(String? input) {
    if (input == null) return;
    // 这里 input 已自动提升为 String（非空），无需使用 !
    print(input.length);
  }
```


## 七、静态分析与代码质量

### 1、配置 `analysis_options.yaml`

推荐使用官方推荐的 lint 规则集：

```yaml
  include: package:flutter_lints/flutter.yaml
  # 或更严格的
  # include: package:very_good_analysis/analysis_options.yaml

  linter:
    rules:
      - prefer_const_constructors
      - prefer_const_declarations
      - prefer_final_locals
      - avoid_print
      - require_trailing_commas
```

### 2、使用尾随逗号（trailing comma）

在多参数的函数调用和集合字面量末尾加上逗号，可以让 `dart format` 自动格式化为多行，提升可读性和 diff 友好性：

```dart
  // 推荐：有尾随逗号，格式化后更清晰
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
