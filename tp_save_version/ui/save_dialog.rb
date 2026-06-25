# frozen_string_literal: true

# ui/save_dialog.rb
#
# Renders a lightweight HtmlDialog that collects two inputs from the user:
#   1. The target SketchUp file-format version.
#   2. The destination file path.
#
# The Ruby↔JavaScript bridge uses SketchUp's built-in `sketchup.*` callbacks.
# All values passed from JavaScript into Ruby are treated as untrusted and
# validated before any file I/O is performed.
#
# Requires SketchUp 2017+ (UI::HtmlDialog API).

module THANAPHOOM
  module SaveVersion
    class SaveDialog

      DIALOG_WIDTH  = 420
      DIALOG_HEIGHT = 230

      # Creates and immediately shows the dialog for the given model.
      #
      # @param model [Sketchup::Model]
      def self.show(model)
        new(model).show
      end

      def initialize(model)
        @model  = model
        @dialog = create_dialog
      end

      def show
        register_callbacks
        @dialog.set_html(build_html)
        @dialog.show
      end

      # ── Private ─────────────────────────────────────────────────────────────

      private

      def create_dialog
        UI::HtmlDialog.new(
          dialog_title: 'Save Version',
          scrollable:   false,
          resizable:    false,
          width:        DIALOG_WIDTH,
          height:       DIALOG_HEIGHT,
          style:        UI::HtmlDialog::STYLE_DIALOG,
        )
      end

      # Registers the three JavaScript→Ruby callbacks:
      #   browse — opens the OS save-panel to pick a destination path
      #   save   — validates inputs and performs the file write
      #   cancel — closes the dialog without saving
      def register_callbacks
        @dialog.add_action_callback('browse') { |_ctx, _p|     on_browse        }
        @dialog.add_action_callback('save')   { |_ctx, params| on_save(params)  }
        @dialog.add_action_callback('cancel') { |_ctx, _p|     @dialog.close    }
      end

      # ── Callback handlers ───────────────────────────────────────────────────

      # Opens the native OS save-panel and pushes the chosen path back to the
      # dialog's path input field via JavaScript.
      def on_browse
        path = UI.savepanel(
          'Select Save Location',
          FileUtils.default_save_dir,
          FileUtils.model_default_name(@model)
        )
        return unless path && !path.strip.empty?

        exec_js("setPath(#{FileUtils.ensure_skp_extension(path).to_json})")
      rescue StandardError => e
        exec_js("showError(#{e.message.to_json})")
      end

      # Validates the parameters received from JavaScript, then delegates to
      # Commands.perform_save. All user-supplied strings are validated in Ruby
      # before reaching the file system.
      #
      # @param params [Hash] { 'version' => String, 'path' => String }
      def on_save(params)
        version_key = params['version'].to_s
        file_path   = params['path'].to_s.strip

        if file_path.empty?
          exec_js("showError('Please select a save location.')")
          return
        end

        skp_version = VERSION_MAP[version_key]
        unless skp_version
          # version_key is serialised through .to_json to avoid JS injection.
          exec_js("showError('Unknown SketchUp version: ' + #{version_key.to_json})")
          return
        end

        saved_path = Commands.perform_save(file_path, skp_version)
        @dialog.close
        UI.messagebox("File saved successfully!\n\n#{saved_path}", MB_OK)
      rescue StandardError => e
        exec_js("showError(#{e.message.to_json})")
      end

      # ── HTML helpers ────────────────────────────────────────────────────────

      # Evaluates a JavaScript snippet inside the dialog.
      # Silently ignores errors that occur when the dialog has already been
      # closed (e.g. if a slow save callback fires after the user dismissed it).
      def exec_js(script)
        @dialog.execute_script(script)
      rescue StandardError
        nil
      end

      # Builds the <option> tags for the version <select>.
      # Newest versions appear first so the most common choice is at the top.
      # Values come from VERSION_KEYS (our own controlled constant), so there
      # is no risk of injecting arbitrary content into the HTML.
      def version_option_tags
        VERSION_MAP.keys.reverse.map do |v|
          selected = v == DEFAULT_SKP_VERSION ? ' selected' : ''
          "<option value=\"#{v}\"#{selected}>SketchUp #{v}</option>"
        end.join("\n              ")
      end

      # Returns the full HTML document injected into the HtmlDialog.
      # The default file path is inserted via JSON serialisation to handle
      # any platform-specific characters (backslashes, quotes, etc.) safely.
      def build_html
        default_path = File.join(FileUtils.default_save_dir, FileUtils.model_default_name(@model))

        <<~HTML
          <!DOCTYPE html>
          <html lang="en">
          <head>
            <meta charset="UTF-8">
            <style>
              *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

              body {
                font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
                font-size: 13px;
                background: #fff;
                color: #222;
                padding: 16px;
                display: flex;
                flex-direction: column;
                gap: 10px;
                height: 100vh;
              }

              label {
                display: block;
                font-size: 12px;
                color: #555;
                margin-bottom: 4px;
              }

              select, input[type="text"] {
                width: 100%;
                padding: 6px 8px;
                border: 1px solid #bbb;
                border-radius: 3px;
                font-size: 13px;
                background: #fff;
                color: #222;
                outline: none;
              }

              select:focus, input[type="text"]:focus { border-color: #0072c3; }

              .path-row { display: flex; gap: 6px; }
              .path-row input { flex: 1; min-width: 0; }

              button {
                padding: 6px 14px;
                font-size: 13px;
                border: 1px solid #bbb;
                border-radius: 3px;
                background: #f0f0f0;
                cursor: pointer;
                white-space: nowrap;
              }

              button:hover { background: #e0e0e0; }

              .btn-save {
                background: #0072c3;
                color: #fff;
                border-color: #0062a8;
              }

              .btn-save:hover    { background: #005fa0; }
              .btn-save:disabled { background: #80b8e1; border-color: #80b8e1; cursor: not-allowed; }

              .actions {
                display: flex;
                justify-content: flex-end;
                gap: 6px;
                margin-top: auto;
                padding-top: 4px;
              }

              .error {
                display: none;
                font-size: 12px;
                color: #c0001a;
              }
            </style>
          </head>
          <body>

            <div>
              <label for="version">SketchUp Version</label>
              <select id="version">
                #{version_option_tags}
              </select>
            </div>

            <div>
              <label>Save Location</label>
              <div class="path-row">
                <input type="text" id="path" placeholder="Select a location...">
                <button onclick="browse()">Browse...</button>
              </div>
            </div>

            <div class="error" id="error"></div>

            <div class="actions">
              <button onclick="cancel()">Cancel</button>
              <button class="btn-save" id="btn-save" onclick="save()">Save</button>
            </div>

            <script>
              // Populate the path field via JS to avoid HTML-encoding issues with
              // platform paths that may contain backslashes or special characters.
              document.getElementById('path').value = #{default_path.to_json};

              function browse() {
                hideError();
                sketchup.browse();
              }

              function save() {
                hideError();
                var path = document.getElementById('path').value.trim();
                if (!path) { showError('Please select a save location.'); return; }
                var btn = document.getElementById('btn-save');
                btn.disabled = true;
                btn.textContent = 'Saving...';
                sketchup.save({
                  version: document.getElementById('version').value,
                  path:    path,
                });
              }

              function cancel() { sketchup.cancel(); }

              // Called by Ruby (on_browse) after the user picks a path.
              function setPath(path) {
                document.getElementById('path').value = path;
                hideError();
              }

              // Called by Ruby when validation or I/O fails.
              function showError(msg) {
                var el = document.getElementById('error');
                el.textContent = msg;
                el.style.display = 'block';
                var btn = document.getElementById('btn-save');
                btn.disabled = false;
                btn.textContent = 'Save';
              }

              function hideError() {
                document.getElementById('error').style.display = 'none';
              }
            </script>

          </body>
          </html>
        HTML
      end

    end
  end
end
