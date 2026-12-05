---
name: flutter-mbdialogue
description: Implements the MBDialogue widget for displaying various types of dialogs (alert, input, error, custom) with configurable buttons and styling. Use when presenting important information, collecting user input, or showing error messages.
metadata:
model: models/gemini-3.1-pro-preview
last_modified: Thu, 12 Mar 2026 22:30:17 GMT

---
# MBDialogue Widget Implementation in Flutter

## Contents
- [Core Concepts](#core-concepts)
- [Architecture Overview](#architecture-overview)
- [Workflow: Using MBDialogue](#workflow-using-mbdialogue)
- [Examples](#examples)

## Core Concepts

The `MBDialogue` widget is a versatile dialog component designed to display various types of modal dialogs with consistent styling. It supports four primary dialogue types:

- **Alert Dialog:** Displays a message with optional icon and buttons
- **Input Dialog:** Collects user input via a text field
- **Error Dialog:** Shows error messages with a standardized error icon
- **Custom Dialog:** Displays custom content with full flexibility

### Key Design Principles

1. **Type-Safe Configuration:** Uses typed configuration classes (`MBDialogueAlertConfig`, `MBDialogueInputConfig`, etc.) to ensure correct data is provided for each dialogue type.

2. **Consistent Theming:** Integrates with `MBColorSet` for consistent color management across dialog components.

3. **Flexible Button Layout:** Automatically arranges buttons horizontally (up to 2 buttons) or vertically (3+ buttons), with an option to force vertical layout.

4. **Dismiss Control:** Configurable dismiss behavior for button actions and close button.

5. **Close Button Options:** Supports positioning the close button on the left, right, or hiding it entirely.

## Architecture Overview

### Component Structure

```
MBDialogue.show()
├── showDialog()
│   ├── barrierColor: dialogOverlayColor
│   ├── barrierDismissible: false
│   └── builder: _MBDialogueWidget
│       ├── Center
│       │   └── Material (transparency)
│       │       └── ConstrainedBox (maxWidth: 400)
│       │           └── _MBDialogueWidget
│       │               ├── _baseWidgetWithCloseButton
│       │               │   └── _baseCardWidget
│       │               │       ├── Container
│       │               │       │   ├── decoration: BoxDecoration
│       │               │       │   │   ├── color: dialogBackgroundColor
│       │               │       │   │   └── borderRadius: 16
│       │               │       │   └── Column
│       │               │       │       ├── Title (optional)
│       │               │       │       ├── Content (based on type)
│       │               │       │       ├── Divider
│       │               │       │       └── Buttons (optional)
│       │               └── Close Button (optional)
```

### Dialogue Types

| Type | Description | Configuration Class | Data Class |
|------|-------------|---------------------|------------|
| `alert` | Standard informational dialog | `MBDialogueAlertConfig` | `MBDialogueAlertData` |
| `input` | Dialog with text input field | `MBDialogueInputConfig` | `MBDialogueInputData` |
| `error` | Error message dialog | `MBDialogueErrorConfig` | `MBDialogueErrorData` |
| `custom` | Fully customizable dialog | `MBDialogueCustomConfig` | `MBDialogueCustomData` |

### Button Types

| Type | Style | Use Case |
|------|-------|----------|
| `defaultType` | Primary text color | Primary action buttons |
| `cancel` | Secondary text color | Cancel/dismiss actions |
| `warning` | Critical text color | Destructive actions |

### Close Button Options

| Option | Position |
|--------|----------|
| `left` | Top-left corner |
| `right` | Top-right corner |
| `none` | No close button |

## Workflow: Using MBDialogue

Follow this sequential workflow to implement `MBDialogue` in your application:

**Task Progress:**
- [ ] 1. Import the MBDialogue package
- [ ] 2. Choose the dialogue type
- [ ] 3. Create the appropriate configuration object
- [ ] 4. Add button configurations (optional)
- [ ] 5. Configure close button behavior (optional)
- [ ] 6. Show the dialogue using `MBDialogue.show()`
- [ ] 7. Handle button actions

### 1. Import the MBDialogue Package

```dart
import 'package:mystar_flutter/uikit/widgets/dialogue/mb_dialogue.dart';
import 'package:mystar_flutter/uikit/widgets/dialogue/configuration/mb_dialogue_config.dart';
import 'package:mystar_flutter/uikit/widgets/dialogue/configuration/mb_dialogue_button_config.dart';
```

### 2. Choose the Dialogue Type

Select the appropriate dialogue type based on your use case:
- **Alert:** For general information or confirmation
- **Input:** When you need user input
- **Error:** For error messages
- **Custom:** For complex or custom content

### 3. Create the Configuration Object

```dart
// Alert dialog
final config = MBDialogueAlertConfig(
title: 'Title',
message: 'This is an alert message',
);

// Input dialog
final config = MBDialogueInputConfig(
title: 'Enter Input',
message: 'Please enter your information',
placeholder: 'Type here...',
);

// Error dialog
final config = MBDialogueErrorConfig(
title: 'Error',
errorMessage: 'Something went wrong',
);

// Custom dialog
final config = MBDialogueCustomConfig(
title: 'Custom Content',
message: 'Additional info',
customWidget: MyCustomWidget(),
);
```

### 4. Add Button Configurations

```dart
final config = MBDialogueAlertConfig(
title: 'Confirm Action',
message: 'Are you sure you want to proceed?',
buttonConfigs: [
MBDialogueButtonConfig(
title: 'Cancel',
buttonType: MBDialogueButtonType.cancel,
action: (value) => print('Cancelled'),
),
MBDialogueButtonConfig(
title: 'Confirm',
buttonType: MBDialogueButtonType.defaultType,
action: (value) => print('Confirmed'),
),
],
);
```

### 5. Configure Close Button Behavior

```dart
final config = MBDialogueAlertConfig(
title: 'Dialog with Close',
message: 'Click X to close',
titleCloseButtonOption: MBDialogueCloseButtonOption.right,
titleCloseButtonAction: () => print('Close button clicked'),
);
```

### 6. Show the Dialogue

```dart
MBDialogue.show(
context: context,
config: config,
);
```

### 7. Handle Button Actions

Button actions receive an optional string value (from input dialogs):

```dart
MBDialogueButtonConfig(
title: 'Submit',
action: (inputValue) {
if (inputValue != null) {
print('User entered: $inputValue');
}
},
);
```

## Examples

### Example 1: Basic Alert Dialog

```dart
class AlertDialogExample extends StatelessWidget {
const AlertDialogExample({super.key});

@override
Widget build(BuildContext context) {
return ElevatedButton(
onPressed: () {
MBDialogue.show(
context: context,
config: MBDialogueAlertConfig(
title: 'Important Notice',
message: 'This is a critical alert message that requires your attention.',
icon: Icons.info_outline,
buttonConfigs: [
MBDialogueButtonConfig(
title: 'OK',
action: (_) => print('OK pressed'),
),
],
),
);
},
child: const Text('Show Alert'),
);
}
}
```

### Example 2: Input Dialog with Validation

```dart
class InputDialogExample extends StatelessWidget {
const InputDialogExample({super.key});

@override
Widget build(BuildContext context) {
return ElevatedButton(
onPressed: () {
MBDialogue.show(
context: context,
config: MBDialogueInputConfig(
title: 'Enter Email',
message: 'Please enter your email address',
placeholder: 'email@example.com',
buttonConfigs: [
MBDialogueButtonConfig(
title: 'Cancel',
buttonType: MBDialogueButtonType.cancel,
),
MBDialogueButtonConfig(
title: 'Submit',
action: (value) {
if (value != null && value.isNotEmpty) {
print('Email submitted: $value');
}
},
),
],
),
);
},
child: const Text('Show Input Dialog'),
);
}
}
```

### Example 3: Error Dialog

```dart
class ErrorDialogExample extends StatelessWidget {
const ErrorDialogExample({super.key});

@override
Widget build(BuildContext context) {
return ElevatedButton(
onPressed: () {
MBDialogue.show(
context: context,
config: MBDialogueErrorConfig(
title: 'Connection Error',
errorMessage: 'Failed to connect to the server. Please check your internet connection and try again.',
buttonConfigs: [
MBDialogueButtonConfig(
title: 'Retry',
action: (_) => print('Retry connection'),
),
],
),
);
},
child: const Text('Show Error'),
);
}
}
```

### Example 4: Custom Dialog with Complex Content

```dart
class CustomDialogExample extends StatelessWidget {
const CustomDialogExample({super.key});

@override
Widget build(BuildContext context) {
return ElevatedButton(
onPressed: () {
MBDialogue.show(
context: context,
config: MBDialogueCustomConfig(
title: 'Custom Content',
message: 'This dialog contains custom widgets',
customWidget: Column(
children: [
Image.network(
'https://example.com/image.jpg',
height: 100,
width: double.infinity,
fit: BoxFit.cover,
),
const SizedBox(height: 16),
const Text('Additional custom content here'),
],
),
buttonConfigs: [
MBDialogueButtonConfig(
title: 'Close',
),
],
),
);
},
child: const Text('Show Custom Dialog'),
);
}
}
```

### Example 5: Dialog with Warning Button

```dart
class WarningDialogExample extends StatelessWidget {
const WarningDialogExample({super.key});

@override
Widget build(BuildContext context) {
return ElevatedButton(
onPressed: () {
MBDialogue.show(
context: context,
config: MBDialogueAlertConfig(
title: 'Delete Confirmation',
message: 'This action cannot be undone. Are you sure you want to delete?',
buttonConfigs: [
MBDialogueButtonConfig(
title: 'Cancel',
buttonType: MBDialogueButtonType.cancel,
),
MBDialogueButtonConfig(
title: 'Delete',
buttonType: MBDialogueButtonType.warning,
action: (_) => print('Item deleted'),
),
],
),
);
},
child: const Text('Show Warning Dialog'),
);
}
}
```

### Example 6: Dialog with Close Button

```dart
class CloseButtonDialogExample extends StatelessWidget {
const CloseButtonDialogExample({super.key});

@override
Widget build(BuildContext context) {
return ElevatedButton(
onPressed: () {
MBDialogue.show(
context: context,
config: MBDialogueAlertConfig(
title: 'Settings',
message: 'Configure your preferences',
titleCloseButtonOption: MBDialogueCloseButtonOption.right,
titleCloseButtonAction: () => print('Dialog closed via X button'),
buttonConfigs: [
MBDialogueButtonConfig(
title: 'Save',
action: (_) => print('Settings saved'),
),
],
),
);
},
child: const Text('Show Dialog with Close'),
);
}
}
```

## Best Practices

1. **Choose the Right Type:** Use the appropriate dialogue type for your use case (alert for info, input for text input, error for errors, custom for complex content).

2. **Limit Buttons:** Keep dialog buttons to 2 or fewer when possible. Use vertical layout for 3+ buttons.

3. **Handle Edge Cases:** Always handle null values in button actions, especially for input dialogs.

4. **Consistent Styling:** Use the `MBDialogueButtonType` enum for consistent button styling.

5. **Accessibility:** Ensure dialog content is accessible by maintaining proper contrast and focus management.

6. **Avoid Overuse:** Don't overuse dialogs; consider other patterns like snackbars for non-critical messages.
## Related Components
- **MBCard:** Use for displaying content in card format
- **MBButton:** Use within custom dialogs for additional interactions
- **MBText:** Use for consistent text styling within dialogs
- **MBColorSet:** Required for theme-aware color management