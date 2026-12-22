
    # converter-frameworks-unlinked
    installer.aggregate_targets.each do |ffkit_target|
      next unless ffkit_target.pod_targets.any? { |t| t.pod_name == 'NotestreamConverter' }
      ffkit_target.xcconfigs.each do |ffkit_config_name, ffkit_xcconfig|
        ffkit_removed = []
        [:frameworks, :weak_frameworks].each do |ffkit_kind|
          ffkit_flags = ffkit_xcconfig.other_linker_flags[ffkit_kind]
          next if ffkit_flags.nil?
          ffkit_found = ffkit_flags.select { |name| name.to_s.delete('"').end_with?('_ffkit') }
          ffkit_found.each { |name| ffkit_flags.delete(name) }
          ffkit_removed.concat(ffkit_found)
        end
        # Fail the build rather than ship an app whose songs don't play.
        raise '[converter] no _ffkit link flags found to remove' if ffkit_removed.empty?
        ffkit_xcconfig.save_as(ffkit_target.xcconfig_path(ffkit_config_name))
        Pod::UI.puts "[converter] not linking #{ffkit_removed.size} _ffkit frameworks into #{ffkit_target.name} (#{ffkit_config_name})"
      end
    end
