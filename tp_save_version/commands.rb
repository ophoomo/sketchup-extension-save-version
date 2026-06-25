# frozen_string_literal: true

# commands.rb
#
# High-level commands wired to menu items and context menu entries.
# Each method fetches the active model fresh to avoid stale references that
# would occur if the model were captured at load time.

module THANAPHOOM
  module SaveVersion
    module Commands
      module_function

      # Entry point for the "Save Version" action.
      # Validates that a model is open, then delegates to the save dialog.
      def run_save_version
        model = Sketchup.active_model

        unless model
          UI.messagebox('No active SketchUp model found.', MB_OK)
          return
        end

        SaveDialog.show(model)
      end

      # Writes the model to disk as a versioned copy.
      #
      # Behaviour differs based on the model's current state:
      #   - Unsaved model (empty path): calls Model#save, which sets the model's
      #     path for the first time.
      #   - Already saved model: calls Model#save_copy so the original working
      #     file is never overwritten.
      #
      # @param file_path   [String]  destination path; ".skp" is appended if absent
      # @param skp_version [Integer] a Sketchup::Model::VERSION_* constant
      # @return [String] the resolved path the file was written to
      # @raise [RuntimeError] on validation failure or any I/O error
      def perform_save(file_path, skp_version)
        model = Sketchup.active_model
        raise 'No active SketchUp model.' unless model

        safe_path = FileUtils.ensure_skp_extension(file_path)
        dir       = File.dirname(safe_path)

        raise "Directory does not exist: #{dir}"  unless File.directory?(dir)
        raise "Directory is not writable: #{dir}" unless File.writable?(dir)
        raise "File is read-only: #{safe_path}"   if File.exist?(safe_path) && !File.writable?(safe_path)

        if model.path.to_s.strip.empty?
          model.save(safe_path, skp_version)
        else
          model.save_copy(safe_path, skp_version)
        end

        safe_path
      rescue StandardError => e
        raise "Save failed: #{e.message}"
      end

    end
  end
end
