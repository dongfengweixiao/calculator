<p align="center">
  <img src="assets/logo.png" alt="Calculator Logo" width="200" height="200">
</p>

# Calculator

A desktop-first calculator application built with Flutter, powered by Microsoft's Calculator calculation core ([wincalc_engine](https://pub.dev/packages/wincalc_engine)).

## Features

### Calculator Modes
- **Standard Calculator**: Basic arithmetic operations, percentage, unary ops (`1/x`, `x²`, `√x`), Keep on Top (compact overlay) mode, memory, and history
- **Scientific Calculator**: 32-digit precision with operator precedence, parentheses counter, `DEG`/`RAD`/`GRAD`, `F-E` notation, `2nd` function toggle, Trigonometry flyout (24 trig/inverse/hyperbolic functions), and Function flyout (`|x|`, `floor`, `ceil`, `rand`, `→dms`, `→deg`)
- **Programmer Calculator**: 64-bit integer arithmetic with simultaneous `HEX`/`DEC`/`OCT`/`BIN` display, `QWORD`/`DWORD`/`WORD`/`BYTE` word sizes, Full Keypad & 64-bit Bit Toggling Keypad, Bitwise flyout (`AND`/`OR`/`NOT`/`NAND`/`NOR`/`XOR`), and Bit Shift flyout (Arithmetic, Logical, Rotate Circular, Rotate Through Carry)
- **Date Calculation**: Difference between dates (years/months/weeks/days + total days) and Add/Subtract years/months/days (1601–2550, aligned with Windows Calculator)

### Unit Converters
12 built-in unit conversion categories (excluding currency):
- Volume, Length, Weight and mass, Temperature, Energy, Area, Speed, Time, Power, Data, Pressure, Angle
- Bidirectional input switching, persisted per-category unit selections, and "About equal to" supplementary/whimsical unit suggestions

### Additional Capabilities
- **History & Memory**: Per-mode history (Standard/Scientific), multi-slot memory (`MC`, `MR`, `M+`, `M-`, `MS`, `M▾`), responsive docked panel (`>= 560px`) or bottom overlay sheet
- **Keyboard & Clipboard**: Layout-independent Flutter `HardwareKeyboard` shortcuts with modal/drawer/text-field focus guards, and strict clipboard paste parsing (scientific notation, programmer radix prefixes)
- **Windowing & Theming**: Custom 32px desktop title bar, Keep on Top compact overlay with remembered window geometry, light/dark/system themes, custom accent color, and English/Chinese (`en`/`zh`) localization

## Tech Stack

- **Framework**: Flutter (Dart `^3.10.1`)
- **Dependency Injection & Reactivity**: `flutter_it` + `safe_change_notifier`
- **Calculation Engine**: `wincalc_engine` (`^0.0.13`, native FFI wrapper of Microsoft CalcManager)
- **UI**: `material_ui`, `cupertino_ui`, `flutter_layout_grid`, `flex_color_picker`, `chinese_font_library`
- **Desktop Integration**: `window_manager`, `system_theme`, `shared_preferences`, `package_info_plus`

## Supported Platforms

- Windows
- Linux

## Getting Started

```bash
flutter pub get
flutter gen-l10n
flutter run -d windows # or -d linux
```

### Verification Commands

```bash
flutter analyze
flutter test
```

## Project Structure

```text
lib/
├── main.dart
├── register.dart                       # DI registration & window startup sequencing
├── app_config.dart
├── app/                                # App shell, window lifecycle, routing, Always-on-Top
│   ├── always_on_top_controller.dart
│   ├── app_model.dart
│   ├── window_size_to_settings_listener.dart
│   └── view/
├── common/                             # Shared page IDs, header bar, theme, icons
├── core/
│   ├── config/converter_configs.dart
│   ├── services/
│   │   ├── calculator_service.dart     # FFI wrapper for CalcManager
│   │   ├── unit_converter_service.dart # FFI wrapper for UnitConverter
│   │   └── input/
│   │       ├── keyboard_handler.dart   # Pure-Flutter HardwareKeyboard handler
│   │       └── paste_parser.dart       # Strict clipboard paste parser
│   ├── theme/app_icons.dart
│   └── utils/unit_icons.dart
├── features/
│   ├── calculators/                    # Standard, Scientific, Programmer pages, model & widgets
│   ├── date_calculation/               # DateCalculationEngine & DateCalculationPage
│   └── unit_converter/                 # UnitConverterModel, UnitConverterPage & widgets
├── l10n/                               # ARB localization files (en, zh)
└── settings/                           # SettingsService, SettingsModel & views
```

## License

See [LICENSE](LICENSE).
