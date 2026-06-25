# TP Save Version

A SketchUp extension that lets you export your model as a versioned copy in any older or current SketchUp file format — without overwriting your working file.

---

## Features

- Save a copy of the active model in any SketchUp format from version 3 through the latest supported release
- Auto-detects the running SketchUp version and pre-selects it as the default format
- Protects your working file — uses `save_copy` so the original is never modified
- Validates the destination directory and file permissions before writing
- Clean, modern dialog with inline error feedback and a loading state
- Available from both the **Extensions** menu and the **right-click context menu**

## Requirements

| Requirement | Minimum |
|---|---|
| SketchUp | 2017 (HtmlDialog API) |
| Operating system | Windows, macOS |
| Ruby | Bundled with SketchUp |

## Installation

1. Download or clone this repository.
2. Copy `tp_save_version.rb` and the `tp_save_version/` folder into your SketchUp **Plugins** directory.

   | Platform | Plugins directory |
   |---|---|
   | Windows | `%APPDATA%\SketchUp\SketchUp <year>\SketchUp\Plugins` |
   | macOS | `~/Library/Application Support/SketchUp <year>/SketchUp/Plugins` |

3. Restart SketchUp (or run `Sketchup.require 'tp_save_version'` from the Ruby console).
4. The extension will appear under **Extensions > Save Version**.

## Usage

1. Open a model in SketchUp.
2. Click **Extensions > Save Version** (or right-click anywhere in the viewport and choose **Save Version**).
3. Select the target SketchUp format from the dropdown.
4. Click **Browse…** to choose a destination, or type a path directly.
5. Click **Save**.

A confirmation dialog will appear once the file has been written successfully.

## Project Structure

```
tp_save_version.rb          Entry point — registers the SketchupExtension
tp_save_version/
  loader.rb                 Loads all modules and registers menu items
  constants.rb              VERSION_MAP (built dynamically), plugin metadata
  file_utils.rb             Stateless file-path utilities
  commands.rb               Business logic (validate, save, error handling)
  ui/
    save_dialog.rb          HtmlDialog — UI layout, callbacks, JS bridge
```

## Supported SketchUp Formats

The version list is built dynamically at load time by checking which `Sketchup::Model::VERSION_*` constants exist in the running build, so newly released formats are picked up automatically.

Formats explicitly targeted:

`3` `4` `5` `6` `7` `8` `2013` `2014` `2015` `2016` `2017` `2018` `2019` `2020` `2021` `2022` `2023` `2024` `2025` `2026`

## Contributing

1. Fork the repository and create a feature branch.
2. Follow the existing module structure — file-path logic in `file_utils.rb`, business logic in `commands.rb`, UI changes in `ui/save_dialog.rb`.
3. Open a pull request with a clear description of the change.

## License

Copyright 2026 Thanaphoom Aunchit. All Rights Reserved.
