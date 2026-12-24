#!/usr/bin/env ruby
# Adds the DomownikWidgets target (desktop widgets) to macos/Runner.xcodeproj. Run once from the repo root:
# `ruby scripts/add_macos_widgets.rb` (needs the `xcodeproj` gem). Safe to re-run: it stops when the target exists.
# The code, colours and Info.plist are the ones of the iOS widgets (ios/DomownikWidgets/); only the entitlements are
# separate. See docs/native-setup.md.
require "xcodeproj"

NAME = "DomownikWidgets"
SHARED = "../ios/DomownikWidgets"
# Widgets with buttons, on the desktop, came with macOS 14. The app itself still runs on older ones.
DEPLOYMENT = "14.0"

project = Xcodeproj::Project.open(File.expand_path("../domownik_flutter/macos/Runner.xcodeproj", __dir__))
if project.targets.any? { |t| t.name == NAME }
  puts "#{NAME} already exists, nothing to do."
  exit
end
runner = project.targets.find { |t| t.name == "Runner" }
flutter = project.main_group["Flutter"]

target = project.new_target(:app_extension, NAME, :osx, DEPLOYMENT, nil, :swift)
# Swift imports what it needs itself; drop the SDK-versioned Cocoa.framework reference new_target adds.
target.frameworks_build_phase.files.dup.each do |file|
  reference = file.file_ref
  target.frameworks_build_phase.remove_build_file(file)
  reference.remove_from_project if reference.build_files.empty?
end

group = project.main_group.new_group(NAME)
shared = ->(file) { group.new_reference("#{SHARED}/#{file}") }
target.add_file_references([shared.call("DomownikWidgets.swift")])
target.add_resources([shared.call("Assets.xcassets")])
shared.call("Info.plist")
group.new_reference("#{NAME}/#{NAME}.entitlements")

target.build_configurations.each do |config|
  # Flutter's xcconfig, so FLUTTER_BUILD_NAME / NUMBER give the extension the app's version.
  file = config.name == "Debug" ? "Flutter-Debug.xcconfig" : "Flutter-Release.xcconfig"
  config.base_configuration_reference = flutter.files.find { |f| f.path == file }
  config.build_settings = {
    "APPLICATION_EXTENSION_API_ONLY" => "YES",
    "ASSETCATALOG_COMPILER_WIDGET_BACKGROUND_COLOR_NAME" => "Surface",
    "CODE_SIGN_ENTITLEMENTS" => "#{NAME}/#{NAME}.entitlements",
    "CODE_SIGN_STYLE" => "Automatic",
    "INFOPLIST_FILE" => "#{SHARED}/Info.plist",
    "LD_RUNPATH_SEARCH_PATHS" => ["$(inherited)", "@executable_path/../Frameworks",
                                  "@executable_path/../../../../Frameworks"],
    "MACOSX_DEPLOYMENT_TARGET" => DEPLOYMENT,
    "PRODUCT_BUNDLE_IDENTIFIER" => "dev.kowalinski.domownik.#{NAME}",
    "PRODUCT_NAME" => "$(TARGET_NAME)",
    "PROVISIONING_PROFILE_SPECIFIER" => "",
    "SKIP_INSTALL" => "YES",
    "SWIFT_VERSION" => "5.0"
  }
end
runner.add_dependency(target)

# Before Flutter's own script phase, otherwise Xcode reports a dependency cycle.
embed = runner.new_copy_files_build_phase("Embed Foundation Extensions")
embed.dst_subfolder_spec = Xcodeproj::Constants::COPY_FILES_BUILD_PHASE_DESTINATIONS[:plug_ins]
embed.add_file_reference(target.product_reference, true).settings = { "ATTRIBUTES" => ["RemoveHeadersOnCopy"] }
runner.build_phases.delete(embed)
script = runner.build_phases.index { |p| p.isa == "PBXShellScriptBuildPhase" }
runner.build_phases.insert(script || runner.build_phases.length, embed)

bridge = project.main_group["Runner"].new_reference("WidgetBridge.swift")
runner.add_file_references([bridge])

project.save
puts "Added #{NAME} to macos/Runner.xcodeproj."
