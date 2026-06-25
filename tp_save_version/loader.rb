# frozen_string_literal: true

# loader.rb
#
# Loads all extension modules in dependency order, then registers the
# Extensions menu item and the right-click context menu entry.
# This file is executed once when SketchUp enables the extension.

require 'sketchup.rb'

Sketchup.require File.join(File.dirname(__FILE__), 'constants')
Sketchup.require File.join(File.dirname(__FILE__), 'file_utils')
Sketchup.require File.join(File.dirname(__FILE__), 'commands')
Sketchup.require File.join(File.dirname(__FILE__), 'ui', 'save_dialog')

module THANAPHOOM
  module SaveVersion

    unless file_loaded?(__FILE__)

      # Register the command under Extensions > Save Version.
      UI.menu('Extensions').add_item('Save Version') { Commands.run_save_version }

      # Also expose the command in the viewport right-click context menu.
      UI.add_context_menu_handler do |context_menu|
        context_menu.add_item('Save Version') { Commands.run_save_version }
      end

      file_loaded(__FILE__)
    end

  end
end
