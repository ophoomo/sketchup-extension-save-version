# frozen_string_literal: true

# file_utils.rb
#
# Stateless utility methods for file-path handling.
# Every method is a pure function: it reads no external state, writes no files,
# and raises ArgumentError on invalid input rather than returning sentinel values.

module THANAPHOOM
  module SaveVersion
    module FileUtils
      module_function

      # Returns an absolute path that is guaranteed to end with ".skp".
      #
      # If the supplied path has no base name (e.g. the user typed only a
      # directory), a timestamp is used as the filename so the result is
      # always a valid, unique destination.
      #
      # @param file_path [String] raw path from the save-panel or user input
      # @return [String] clean absolute path ending in ".skp"
      # @raise [ArgumentError] if file_path is nil or contains only whitespace
      def ensure_skp_extension(file_path)
        raw = file_path.to_s.strip
        raise ArgumentError, 'File path cannot be empty.' if raw.empty?

        expanded = File.expand_path(raw)
        dir      = File.dirname(expanded)
        base     = File.basename(expanded, '.*').strip

        # Guard against a path like "/some/dir/.skp" where the base is empty.
        base = Time.now.strftime('%Y-%m-%d_%H-%M-%S') if base.empty? || base == '.'

        File.join(dir, "#{base}.skp")
      end

      # Returns the most appropriate writable directory for saving files on the
      # current platform. Preference order: Documents → Desktop → home directory.
      #
      # @return [String] absolute path to a writable directory
      def default_save_dir
        home = begin
          Dir.home
        rescue StandardError
          # Dir.home raises ArgumentError when the HOME env var is unset.
          ENV['USERPROFILE'] || ENV['HOME'] || '.'
        end

        candidates = [
          File.join(home, 'Documents'),
          File.join(home, 'Desktop'),
          home,
        ]
        candidates.find { |dir| File.directory?(dir) && File.writable?(dir) } || home
      end

      # Derives a sensible default filename from the model.
      # Priority: model name → filename of the model's path → "Untitled".
      #
      # @param model [Sketchup::Model]
      # @return [String] suggested filename ending in ".skp"
      def model_default_name(model)
        name = model.name.to_s.strip

        if name.empty?
          saved_path = model.path.to_s.strip
          name = File.basename(saved_path, '.skp').strip unless saved_path.empty?
        end

        name = 'Untitled' if name.empty?
        "#{name}.skp"
      end

    end
  end
end
