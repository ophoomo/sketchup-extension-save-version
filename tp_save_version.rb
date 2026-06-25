# frozen_string_literal: true

# tp_save_version.rb
#
# SketchUp extension entry point. Registers the extension with SketchUp so it
# appears in the Extension Manager and can be enabled or disabled by the user.
#
# Author:  Thanaphoom Aunchit
# Version: 1.1.0
# License: Copyright 2026 Thanaphoom Aunchit. All Rights Reserved.

require 'sketchup.rb'
require 'extensions.rb'

module THANAPHOOM
  module SaveVersion
    PLUGIN_NAME    = 'TP Save Version'.freeze
    PLUGIN_VERSION = '1.1.0'.freeze

    unless file_loaded?(__FILE__)
      ext             = SketchupExtension.new(PLUGIN_NAME, 'tp_save_version/loader')
      ext.version     = PLUGIN_VERSION
      ext.copyright   = 'Copyright 2026 Thanaphoom Aunchit. All Rights Reserved.'
      ext.creator     = 'Thanaphoom Aunchit'
      ext.description = 'Save your SketchUp model as a versioned copy in any supported file format.'
      Sketchup.register_extension(ext, true)
      file_loaded(__FILE__)
    end

  end
end
