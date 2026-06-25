
module THANAPHOOM
  module SaveVersion
    class << self

      VERSION_MAP = {
        '3'    => Sketchup::Model::VERSION_3,
        '4'    => Sketchup::Model::VERSION_4,
        '5'    => Sketchup::Model::VERSION_5,
        '6'    => Sketchup::Model::VERSION_6,
        '7'    => Sketchup::Model::VERSION_7,
        '8'    => Sketchup::Model::VERSION_8,
        '2013' => Sketchup::Model::VERSION_2013,
        '2014' => Sketchup::Model::VERSION_2014,
        '2015' => Sketchup::Model::VERSION_2015,
        '2016' => Sketchup::Model::VERSION_2016,
        '2017' => Sketchup::Model::VERSION_2017,
        '2018' => Sketchup::Model::VERSION_2018,
        '2019' => Sketchup::Model::VERSION_2019,
        '2020' => Sketchup::Model::VERSION_2020,
        '2021' => Sketchup::Model::VERSION_2021,
        '2022' => Sketchup::Model::VERSION_2022,
        '2023' => Sketchup::Model::VERSION_2023,
        '2024' => Sketchup::Model::VERSION_2024,
        '2025' => Sketchup::Model::VERSION_2025,
        '2026' => Sketchup::Model::VERSION_2026,
      }.freeze

      def ensure_skp_extension(file_path)
        if file_path.nil? || file_path.empty?
          raise "File path cannot be nil or empty"
        end

        if File.basename(file_path) == ".skp"
          current_time = Time.now
          formatted_time1 = current_time.strftime("%Y-%m-%d-%H-%M-%S")
          return File.join(File.dirname(file_path), formatted_time1 + ".skp")
        end

        if File.extname(file_path) == ".skp"
          file_path
        else
          new_file_path = "#{File.basename(file_path, '.*')}.skp"
          File.join(File.dirname(file_path), new_file_path)
        end
      end

      def check_version(version)
        VERSION_MAP.fetch(version, Sketchup::Model::VERSION_2026)
      end

      def save(path, version)
        mod = Sketchup.active_model
        if mod.nil?
          UI.messagebox('No active SketchUp model')
          return false
        end

        begin
          if mod.path.empty?
            mod.save(path, version)
          else
            mod.save_copy(path, version)
          end
          UI.messagebox("Saved: #{path}")
          true
        rescue => e
          UI.messagebox("Save failed: #{e.message}")
          false
        end
      end

      def desktop_path
        case RbConfig::CONFIG['host_os']
        when /darwin|mac os/
          File.expand_path("~/Desktop")
        when /mswin|mingw|cygwin/
          File.join(ENV['USERPROFILE'] || ENV['HOMEDRIVE'] + ENV['HOMEPATH'] || '', 'Desktop')
        else
          File.join(ENV['HOME'] || '', 'Desktop')
        end
      end

      def main
        prompts = ["Version"]
        defaults = ["2026"]
        list = ["3|4|5|6|7|8|2013|2014|2015|2016|2017|2018|2019|2020|2021|2022|2023|2024|2025|2026"]
        input = UI.inputbox(prompts, defaults, list, "Option")

        if input.nil? || input.empty?
          UI.messagebox('Please select version')
          return
        end

        default_name = "project1.skp"
        mod = Sketchup.active_model
        if mod && mod.name && !mod.name.empty?
          default_name = mod.name + ".skp"
        end

        default_path = desktop_path

        file_path = UI.savepanel("Save Skp File", default_path, default_name)

        if file_path.nil? || file_path.empty?
          UI.messagebox('Please select a file storage location')
          return
        end

        save(ensure_skp_extension(file_path), check_version(input[0]))
      end

    end
  end
end
