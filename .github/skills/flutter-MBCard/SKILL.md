---
name: flutter-mbcard
description: Implements the MBCard widget for displaying content in a styled container with configurable padding, margin, border, and built-in shadow. Use when presenting information in a card-like format with consistent styling.
metadata:
model: models/gemini-3.1-pro-preview
last_modified: Thu, 12 Mar 2026 22:30:17 GMT

---
# MBCard Widget Implementation in Flutter

## Contents
- [Core Concepts](#core-concepts)
- [Architecture Overview](#architecture-overview)
- [Workflow: Using MBCard](#workflow-using-mbcard)
- [Examples](#examples)

## Core Concepts

The `MBCard` widget is a reusable container component designed to display content in a consistent, styled card format. It provides configurable properties for:

- **Padding:** Internal spacing around the child content
- **Margin:** External spacing around the card
- **Border Radius:** Rounded corners for the card
- **Background Color:** Fill color of the card
- **Border:** Optional border style and color

### Key Design Principles

1. **Theme Integration:** `MBCard` integrates with the MBUIKit theming system, using `MBColorSet` for consistent color management across the application.

2. **Default Values:** The widget provides sensible defaults for all properties, allowing for quick implementation while maintaining flexibility for customization.

3. **Configurable Shadow:** The card renders a subtle shadow effect using `MBShadowConfig`. A default shadow is provided, but callers can optionally pass a custom `MBShadowConfig` to override it.

## Architecture Overview
### Component Structure
```
MBCard
├── Container (main container)
│   ├── decoration: BoxDecoration
│   │   ├── color: backgroundColor (or theme default)
│   │   ├── borderRadius: circular(borderRadius)
│   │   ├── border: border (optional, null by default)
│   │   └── boxShadow: configurable shadow (MBShadowConfig)
│   ├── margin: margin
│   ├── padding: padding
│   └── child: child (user-provided content)
```
### Dependencies
- **MBUIKit:** Provides theme access via `MBUIKit.of(context)`
- **MBColorSet:** Defines color constants for theming
### Property Details
| Property | Type | Default | Description |
|----------|------|---------|-------------|
| `child` | Widget | Required | The content to display inside the card |
| `padding` | EdgeInsets | EdgeInsets.all(16.0) | Internal spacing around the child |
| `margin` | EdgeInsets | EdgeInsets.symmetric(horizontal: 16.0) | External spacing around the card |
| `borderRadius` | double | 16.0 | Corner radius in pixels |
| `backgroundColor` | Color | MBColorSet.bgSurface (via theme) | Background fill color |
| `border` | BoxBorder | null (no border) | Optional border style |
| `shadow` | MBShadowConfig | MBShadowConfig() | Optional shadow configuration |
## Workflow: Using MBCard
Follow this sequential workflow to implement `MBCard` in your application:
**Task Progress:**
- [ ] 1. Import the MBCard widget
- [ ] 2. Wrap content with MBCard
- [ ] 3. Configure optional properties (padding, margin, borderRadius)
- [ ] 4. Customize visual styling (backgroundColor, border)
- [ ] 5. Configure shadow (optional)
- [ ] 6. Validate the implementation
### 1. Import the MBCard Widget
Import the card widget from the UI kit:
```dart
import 'package:mystar_flutter/uikit/widgets/card/mb_card.dart';
```
### 2. Wrap Content with MBCard
The simplest usage requires only a `child` widget:
```dart
MBCard(
child: Text('Card Content'),
)
```
### 3. Configure Layout Properties
Customize padding, margin, and border radius as needed:
```dart
MBCard(
padding: EdgeInsets.all(20.0),
margin: EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
borderRadius: 16.0,
child: Text('Custom Layout Card'),
)
```
### 4. Customize Visual Styling
Override default colors and add a border:
```dart
MBCard(
backgroundColor: Colors.blue[50],
border: Border.all(color: Colors.blue, width: 1.0),
child: Text('Custom Styled Card'),
)
```

### 5. Configure Shadow (Optional)
Customize the card's shadow using `MBShadowConfig`:
```dart
MBCard(
  shadow: MBShadowConfig(
    radius: 12.0,
    xOffset: 2.0,
    yOffset: 4.0,
    colorSet: MBColorSet.shadow,
  ),
  child: Text('Card with custom shadow'),
)
```
### 6. Validate the Implementation

Run the following checks to ensure correct implementation:
1. Verify card appears with correct spacing and rounded corners
2. Confirm theme colors are applied correctly
3. Verify the subtle shadow is visible
4. Ensure child content is properly visible

## Examples

### Example 1: Basic Card Usage

```dart
class BasicCardExample extends StatelessWidget {
const BasicCardExample({super.key});

@override
Widget build(BuildContext context) {
return MBCard(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: const [
Text(
'Card Title',
style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
),
SizedBox(height: 8),
Text('This is the card content. It can contain any widget.'),
],
),
);
}
}
```

### Example 2: Card with Custom Styling

```dart
class StyledCardExample extends StatelessWidget {
const StyledCardExample({super.key});

@override
Widget build(BuildContext context) {
return MBCard(
padding: const EdgeInsets.all(20.0),
margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
borderRadius: 16.0,
backgroundColor: Colors.grey[100],
border: Border.all(
color: Colors.grey[300]!,
width: 1.0,
),
child: const Text('Custom styled card with larger radius and custom border'),
);
}
}
```

### Example 3: Card with Custom Shadow

```dart
class ShadowCardExample extends StatelessWidget {
  const ShadowCardExample({super.key});

  @override
  Widget build(BuildContext context) {
    return MBCard(
      shadow: MBShadowConfig(
        radius: 12.0,
        xOffset: 2.0,
        yOffset: 4.0,
        colorSet: MBColorSet.shadow,
      ),
      child: const Text('Card with custom shadow configuration'),
    );
  }
}
```

### Example 4: Card with Complex Content

```dart
class ComplexCardExample extends StatelessWidget {
const ComplexCardExample({super.key});

@override
Widget build(BuildContext context) {
return MBCard(
child: Column(
children: [
Image.network(
'https://example.com/image.jpg',
height: 150,
width: double.infinity,
fit: BoxFit.cover,
),
const SizedBox(height: 16),
const Text(
'Card with Image',
style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
),
const SizedBox(height: 8),
const Text('This card contains an image, title, and description.'),
const SizedBox(height: 12),
ElevatedButton(
onPressed: () {},
child: const Text('Learn More'),
),
],
),
);
}
}
```

## Best Practices

1. **Consistent Theming:** Use `MBColorSet` values for colors instead of hardcoded values to maintain consistency across the application.

2. **Sensible Defaults:** Start with default values and only customize properties when necessary. This reduces code complexity and ensures consistency.

3. **Responsive Design:** Consider using `MediaQuery` to adjust card dimensions based on screen size when needed.

4. **Accessibility:** Ensure card content is accessible by maintaining proper contrast ratios and semantic structure.

## Related Components

- **MBButton:** Use within cards for interactive actions
- **MBText:** Use for consistent text styling within cards
- **MBThemeScope:** Required parent widget for theme access