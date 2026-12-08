#!/usr/bin/env ruby
# Adds the two iOS extension targets (DomownikWidgets, ShareExtension) to Runner.xcodeproj. Run once from the repo
# root: `ruby scripts/add_ios_extensions.rb` (needs the `xcodeproj` gem). Safe to re-run: it stops when the targets
# exist. Sources, Info.plists, entitlements and asset catalogues live in domownik_flutter/ios/<Target>/.
# See docs/native-setup.md.
require "xcodeproj"

IOS = File.expand_path("../domownik_flutter/ios", __dir__)
project = Xcodeproj::Project.open(File.join(IOS, "Runner.xcodeproj"))
runner = project.targets.find { |t| t.name == "Runner" }
if project.targets.any? { |t| %w[DomownikWidgets ShareExtension].include?(t.name) }
  puts "Extension targets already exist, nothing to do."
  exit
end

base = runner.build_configurations.to_h { |c| [c.name, c] }
team = base["Debug"].build_settings["DEVELOPMENT_TEAM"]
app_id = base["Debug"].build_settings["PRODUCT_BUNDLE_IDENTIFIER"]
deployment = project.build_configurations.first.build_settings["IPHONEOS_DEPLOYMENT_TARGET"] || "15.0"

def add_extension(project, runner, name:, bundle_id:, team:, deployment:, base:, sources:, resources: [], extra: {})
  target = project.new_target(:app_extension, name, :ios, deployment, nil, :swift)
  # Swift imports Foundation itself; drop the SDK-versioned Foundation.framework reference new_target adds.
  target.frameworks_build_phase.files.dup.each do |f|
    next unless f.file_ref&.path&.end_with?("Foundation.framework")
    ref = f.file_ref
    target.frameworks_build_phase.remove_build_file(f)
    ref.remove_from_project if ref.build_files.empty?
  end
  group = project.main_group.find_subpath(name, true)
  group.set_source_tree("<group>")
  group.set_path(name)
  sources.each { |f| target.add_file_references([group.new_reference(f)]) }
  resources.each { |f| target.add_resources([group.new_reference(f)]) }
  %w[Info.plist].push("#{name}.entitlements").each { |f| group.new_reference(f) }
  target.build_configurations.each do |config|
    # Same Flutter xcconfig as Runner, so FLUTTER_BUILD_NAME / NUMBER give the extension the app's version.
    config.base_configuration_reference = base[config.name].base_configuration_reference ||
                                          base["Release"].base_configuration_reference
    s = config.build_settings
    s["PRODUCT_BUNDLE_IDENTIFIER"] = bundle_id
    s["PRODUCT_NAME"] = "$(TARGET_NAME)"
    s["INFOPLIST_FILE"] = "#{name}/Info.plist"
    s["CODE_SIGN_ENTITLEMENTS"] = "#{name}/#{name}.entitlements"
    s["CODE_SIGN_STYLE"] = "Automatic"
    s["DEVELOPMENT_TEAM"] = team if team
    s["SWIFT_VERSION"] = "5.0"
    s["TARGETED_DEVICE_FAMILY"] = "1,2"
    s["IPHONEOS_DEPLOYMENT_TARGET"] = deployment
    s["LD_RUNPATH_SEARCH_PATHS"] = ["$(inherited)", "@executable_path/Frameworks", "@executable_path/../../Frameworks"]
    s["SKIP_INSTALL"] = "YES"
    s["APPLICATION_EXTENSION_API_ONLY"] = "YES"
    extra.each { |k, v| s[k] = v }
  end
  runner.add_dependency(target)
  target
end

widgets = add_extension(project, runner, name: "DomownikWidgets", bundle_id: "#{app_id}.DomownikWidgets", team: team,
                        deployment: deployment, base: base, sources: ["DomownikWidgets.swift"],
                        resources: ["Assets.xcassets"],
                        extra: { "ASSETCATALOG_COMPILER_WIDGET_BACKGROUND_COLOR_NAME" => "Surface" })
share = add_extension(project, runner, name: "ShareExtension", bundle_id: "#{app_id}.ShareExtension", team: team,
                      deployment: deployment, base: base, sources: ["ShareViewController.swift"])

# receive_sharing_intent comes in through Flutter's generated Swift package; link its product into the extension.
dep = project.new(Xcodeproj::Project::Object::XCSwiftPackageProductDependency)
dep.product_name = "receive-sharing-intent"
share.package_product_dependencies << dep
build_file = project.new(Xcodeproj::Project::Object::PBXBuildFile)
build_file.product_ref = dep
share.frameworks_build_phase.files << build_file

# Embed both extensions into the app, before "Thin Binary" (otherwise Xcode reports a dependency cycle).
embed = runner.new_copy_files_build_phase("Embed Foundation Extensions")
embed.dst_subfolder_spec = Xcodeproj::Constants::COPY_FILES_BUILD_PHASE_DESTINATIONS[:plug_ins]
[widgets, share].each do |t|
  bf = embed.add_file_reference(t.product_reference, true)
  bf.settings = { "ATTRIBUTES" => ["RemoveHeadersOnCopy"] }
end
runner.build_phases.delete(embed)
thin = runner.build_phases.index { |p| p.respond_to?(:name) && p.name == "Thin Binary" }
runner.build_phases.insert(thin || runner.build_phases.length, embed)

frameworks = project.main_group["Frameworks"]
frameworks.remove_from_project if frameworks && frameworks.recursive_children.none? { |c| c.isa == "PBXFileReference" }

project.save
puts "Added DomownikWidgets and ShareExtension to Runner.xcodeproj."
