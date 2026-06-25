# frozen_string_literal: true

# constants.rb
#
# Defines shared constants for the extension:
#   - PLUGIN_ID      — unique identifier used for preferences and namespacing.
#   - VERSION_KEYS   — ordered list of every SketchUp version string we target.
#   - VERSION_MAP    — maps each version string to its Sketchup::Model::VERSION_*
#                      constant. Built dynamically so the map stays accurate
#                      regardless of which SketchUp build is running.
#   - DEFAULT_SKP_VERSION — pre-selects the format that matches the running build.

module THANAPHOOM
  module SaveVersion

    PLUGIN_ID = 'tp_save_version'.freeze

    # Every SketchUp file-format version this extension supports.
    # Versions are checked against the running build at load time; any version
    # whose constant does not exist is silently omitted from VERSION_MAP.
    VERSION_KEYS = %w[
      3 4 5 6 7 8
       2013 2014 2015 2016 2017 2018 2019 2020 2021 2022 2023 2024 2025 2026
    ].freeze

    # Maps each version string (e.g. "2021") to the corresponding
    # Sketchup::Model::VERSION_* integer constant.
    VERSION_MAP = VERSION_KEYS.each_with_object({}) do |ver, map|
      const_name = "VERSION_#{ver}"
      map[ver] = Sketchup::Model.const_get(const_name) if Sketchup::Model.const_defined?(const_name)
    end.freeze

    # The format version that matches the current SketchUp build.
    # SketchUp 2013 and later report their major version as a 2-digit year offset
    # from 2000 (e.g. SketchUp 2021 → Sketchup.version returns "21.x.x").
    # Falls back to the newest available entry if detection fails.
    DEFAULT_SKP_VERSION = begin
      major = Sketchup.version.to_s.split('.').first.to_i
      year  = major >= 13 ? (2000 + major).to_s : major.to_s
      VERSION_MAP.key?(year) ? year : (VERSION_MAP.keys.last || '2021')
    rescue StandardError
      '2021'
    end.freeze

  end
end
