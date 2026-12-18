#!/usr/bin/env ruby
# Exercise failures that could make a hardware record misleading.
require 'tmpdir'
require 'fileutils'
require_relative 'validate'
root = File.expand_path('..', __dir__)
cases = {
  'SBC as module' => ['carriers/cm5-nano-b/carrier.json', ->(x) { x['module_ids'] = ['bcm2712-rpi5'] }],
  'missing boot document' => ['boards/bcm2712-cm5/board.json', ->(x) { x['documents'].delete('boot') }],
  'missing profile index' => ['catalog.json', ->(x) { x['boards'].pop }],
  'wrong evidence target' => ['boards/bcm2712-cm5/evidence/usb-recovery.json', ->(x) { x['target_id'] = 'a733-zero3w' }],
  'malformed connector' => ['carriers/cm5-nano-b/carrier.json', ->(x) { x['connectors'] = 'not-a-list' }],
  'missing source' => ['boards/bcm2712-cm5/board.json', ->(x) { x['source_refs'] = ['unknown-source'] }],
  'escaping path' => ['catalog.json', ->(x) { x['boards'][0]['profile'] = '../outside.json' }],
  'duplicate alias' => ['catalog.json', ->(x) { x['boards'][1]['aliases'] << 'cm5' }],
  'duplicate pin' => ['carriers/cm5-nano-b/carrier.json', ->(x) { x['connectors'][0]['pins'][1]['contact'] = 6 }],
  'false status' => ['boards/bcm2712-cm5/board.json', ->(x) { x['capabilities'][0]['emberbsd'] = 'fully-supported' }],
  'unknown carrier' => ['boards/bcm2712-cm5/evidence/usb-recovery.json', ->(x) { x['hardware']['carrier_id'] = 'missing' }],
  'invalid date' => ['boards/bcm2712-cm5/evidence/usb-recovery.json', ->(x) { x['recorded_at'] = '2026-02-30' }]
}
abort 'Baseline does not validate' unless CatalogValidator.new(root).run.empty?
cases.each do |name, (path, mutation)|
  Dir.mktmpdir('devboards-check-') do |copy|
    %w[boards carriers socs bootloaders interfaces docs schemas templates tools README.md CONTRIBUTING.md LICENSE catalog.json sources.json].each do |entry|
      FileUtils.cp_r(File.join(root, entry), copy)
    end
    abort "Invalid baseline copy for #{name}" unless CatalogValidator.new(copy).run.empty?
    file = File.join(copy, path)
    object = JSON.parse(File.read(file))
    mutation.call(object)
    File.write(file, JSON.generate(object))
    abort "Missed invalid case: #{name}" if CatalogValidator.new(copy).run.empty?
  end
end
# A removed Markdown target must fail through the page that links it.
removed = {'missing linked document' => 'boards/a733-zero3w/update.md'}
removed.each do |name, path|
  Dir.mktmpdir('devboards-check-') do |copy|
    %w[boards carriers socs bootloaders interfaces docs schemas templates tools README.md CONTRIBUTING.md LICENSE catalog.json sources.json].each do |entry|
      FileUtils.cp_r(File.join(root, entry), copy)
    end
    abort "Invalid baseline copy for #{name}" unless CatalogValidator.new(copy).run.empty?
    FileUtils.rm(File.join(copy, path))
    abort "Missed invalid case: #{name}" if CatalogValidator.new(copy).run.empty?
  end
end
# A command's display output is not a file payload. Reject truncated output
# even when all the profile and evidence files remain valid.
malformed = {
  'tool output header' => ->(text) { "Warning: truncated output\nTotal output lines: 1349\n\n" + text },
  'truncated source registry' => ->(text) { text[0, text.length / 2] + "\n... tokens truncated ...\n" }
}
malformed.each do |name, mutation|
  Dir.mktmpdir('devboards-check-') do |copy|
    %w[boards carriers socs bootloaders interfaces docs schemas templates tools README.md CONTRIBUTING.md LICENSE catalog.json sources.json].each do |entry|
      FileUtils.cp_r(File.join(root, entry), copy)
    end
    file = File.join(copy, 'sources.json')
    File.write(file, mutation.call(File.read(file)))
    errors = CatalogValidator.new(copy).run
    abort "Missed invalid case: #{name}" unless errors.any? { |error| error.start_with?('sources.json: invalid JSON:') }
  end
end
puts "PASS: baseline and #{cases.size + removed.size + malformed.size} invalid-record regressions"
