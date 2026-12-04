#!/usr/bin/env ruby
# frozen_string_literal: true

# Small YAML helpers for bin/fallout (stdlib only).
# Usage: fallout_yaml.rb <command> [args...]

require "yaml"
require "fileutils"
require "json"
require "time"

Encoding.default_external = Encoding::UTF_8
Encoding.default_internal = Encoding::UTF_8

def default_global
  {
    "version" => 1,
    "defaults" => {
      "runtime" => "cursor-cli",
      "schedule" => {
        "days" => %w[mon tue wed thu fri],
        "window_local" => "08:00-16:00",
        "catch_up_missed_days" => false
      }
    },
    "repos" => []
  }
end

def initial_repo_config
  {
    "version" => 1,
    # Blank means main. Git is not consulted here.
    "trunk" => ""
  }
end

def load_yaml(path)
  return {} unless File.file?(path)

  data = YAML.load_file(path)
  data.is_a?(Hash) ? data : {}
end

def dump_yaml(path, data)
  FileUtils.mkdir_p(File.dirname(path))
  File.write(path, YAML.dump(data))
end

def repo_paths(data)
  repos = data["repos"] || data[:repos] || []
  Array(repos).map do |entry|
    entry.is_a?(Hash) ? (entry["path"] || entry[:path]).to_s : entry.to_s
  end
end

# Blank or missing trunk means main. The file itself is left unchanged.
def trunk_name(data)
  return "main" unless data.is_a?(Hash)

  key =
    if data.key?("trunk")
      "trunk"
    elsif data.key?(:trunk)
      :trunk
    end
  return "main" if key.nil?

  text = data[key].nil? ? "" : data[key].to_s
  text.empty? ? "main" : text
end

def json_load(path)
  JSON.parse(File.read(path))
rescue JSON::ParserError, Errno::ENOENT
  nil
end

def herdr_create_path(data)
  return "" unless data.is_a?(Hash)

  result = data["result"]
  return "" unless result.is_a?(Hash)

  worktree = result["worktree"]
  return "" unless worktree.is_a?(Hash)

  worktree["path"].to_s
end

def herdr_list_path(data, branch)
  return "" unless data.is_a?(Hash)

  result = data["result"]
  return "" unless result.is_a?(Hash)

  worktrees = result["worktrees"]
  return "" unless worktrees.is_a?(Array)

  worktrees.each do |entry|
    next unless entry.is_a?(Hash)
    next unless entry["branch"].to_s == branch

    return entry["path"].to_s
  end
  ""
end

def herdr_create_workspace(data)
  return "" unless data.is_a?(Hash)

  result = data["result"]
  return "" unless result.is_a?(Hash)

  workspace = result["workspace"]
  return "" unless workspace.is_a?(Hash)

  workspace["workspace_id"].to_s
end

def herdr_list_workspace(data, branch)
  return "" unless data.is_a?(Hash)

  result = data["result"]
  return "" unless result.is_a?(Hash)

  worktrees = result["worktrees"]
  return "" unless worktrees.is_a?(Array)

  worktrees.each do |entry|
    next unless entry.is_a?(Hash)
    next unless entry["branch"].to_s == branch

    return entry["open_workspace_id"].to_s
  end
  ""
end

# Prefer the pane whose cwd is the delivered checkout. A one-pane workspace
# still counts when cwd is blank.
def herdr_pane_id(data, checkout)
  return "" unless data.is_a?(Hash)

  result = data["result"]
  return "" unless result.is_a?(Hash)

  panes = result["panes"]
  return "" unless panes.is_a?(Array)

  ids = []
  panes.each do |pane|
    next unless pane.is_a?(Hash)

    id = pane["pane_id"].to_s
    next if id.empty?

    cwd = pane["cwd"].to_s
    foreground = pane["foreground_cwd"].to_s
    if !checkout.empty? && (cwd == checkout || foreground == checkout)
      return id
    end

    ids << id
  end
  return ids.first.to_s if ids.length == 1

  ""
end

def protected_identities(path)
  idents = []
  listed = File.lstat(path)
  idents << [listed.dev, listed.ino]
  followed = File.stat(path)
  idents << [followed.dev, followed.ino]
  idents.uniq
end

def protected_stat?(stat, idents)
  idents.any? { |dev, ino| stat.dev == dev && stat.ino == ino }
end

# Delete a copied directory without walking a symlink into the registered tree.
# A trailing slash is never added: on macOS, rm follows that into the target.
def remove_copied_dir(dest, protected)
  dest_real = File.realpath(dest)
  protected_real = File.realpath(protected)
  same = dest_real == protected_real
  inside = dest_real.start_with?(protected_real + File::SEPARATOR)
  if same || inside
    abort "refusing to remove registered fallout tree: #{dest}"
  end

  idents = protected_identities(protected)
  remove_nofollow(dest, idents)
end

def remove_nofollow(path, idents)
  listed = File.lstat(path)
  if protected_stat?(listed, idents)
    abort "refusing to remove registered fallout tree: #{path}"
  end

  if listed.symlink?
    File.unlink(path)
    return
  end

  if listed.directory?
    followed = File.stat(path)
    if protected_stat?(followed, idents)
      abort "refusing to remove registered fallout tree: #{path}"
    end

    children = []
    Dir.foreach(path) do |name|
      next if name == "." || name == ".."

      children << name
    end
    children.each do |name|
      remove_nofollow(File.join(path, name), idents)
    end
    Dir.rmdir(path)
    return
  end

  File.unlink(path)
end

# absent | pid:<positive integer> | stale
def progress_pid_state(data)
  return "absent" unless data.is_a?(Hash)

  key =
    if data.key?("progress_pid")
      "progress_pid"
    elsif data.key?(:progress_pid)
      :progress_pid
    end
  return "absent" if key.nil?

  value = data[key]
  if value.is_a?(Integer) && value.positive?
    "pid:#{value}"
  else
    "stale"
  end
end

def note_word(path)
  return "" unless File.file?(path)

  text = File.read(path)
  stripped = text.sub(/\A[[:space:]]+/, "")
  word = stripped[/\A\S+/]
  return word if word == "quiet" || word == "suspicious"

  ""
end

def string_field(data, key)
  return "" unless data.is_a?(Hash)

  string_key = key.to_s
  symbol_key = string_key.to_sym
  found =
    if data.key?(string_key)
      string_key
    elsif data.key?(symbol_key)
      symbol_key
    end
  return "" if found.nil?

  value = data[found]
  value.is_a?(String) ? value : ""
end

def store_string_field(data, key, value)
  data = {} unless data.is_a?(Hash)
  data.delete(key.to_sym)
  data[key.to_s] = value
  data
end

def clear_string_field(data, key)
  data = {} unless data.is_a?(Hash)
  data.delete(key.to_s)
  data.delete(key.to_sym)
  data
end

def workspace_slug(path)
  path.to_s.sub(%r{\A/}, "").tr("/.", "-")
end

def signals_value(data)
  return nil unless data.is_a?(Hash)

  key =
    if data.key?("signals")
      "signals"
    elsif data.key?(:signals)
      :signals
    end
  return nil if key.nil?

  data[key]
end

def signals_present?(data)
  signals = signals_value(data)
  return false if signals.nil?
  return false if signals.is_a?(Hash) && signals.empty?
  return false if signals.is_a?(Array) && signals.empty?
  return false if signals.is_a?(String) && signals.empty?

  true
end

def integer_count(value)
  case value
  when Integer
    value
  when Float
    value.to_i
  when String
    value.match?(/\A-?\d+\z/) ? value.to_i : 0
  else
    0
  end
end

def listed_names(signals, key)
  return [] unless signals.is_a?(Hash)

  list =
    if signals.key?(key)
      signals[key]
    elsif signals.key?(key.to_sym)
      signals[key.to_sym]
    end
  Array(list).map(&:to_s).reject(&:empty?)
end

def grouped_count(snapshot, group_key, name)
  return 0 unless snapshot.is_a?(Hash)

  group =
    if snapshot.key?(group_key)
      snapshot[group_key]
    elsif snapshot.key?(group_key.to_sym)
      snapshot[group_key.to_sym]
    end
  return 0 unless group.is_a?(Hash)

  value =
    if group.key?(name)
      group[name]
    elsif group.key?(name.to_s)
      group[name.to_s]
    elsif group.key?(name.to_sym)
      group[name.to_sym]
    end
  integer_count(value)
end

def honeybadger_enabled?(signals)
  return false unless signals.is_a?(Hash)

  value =
    if signals.key?("honeybadger")
      signals["honeybadger"]
    elsif signals.key?(:honeybadger)
      signals[:honeybadger]
    end
  value.equal?(true) || value == "true"
end

def snapshot_is_candidate?(repo_data, snapshot)
  return false unless snapshot.is_a?(Hash)
  return true if string_field(snapshot, "candidates") == "all"
  return true unless signals_present?(repo_data)

  signals = signals_value(repo_data)
  listed_names(signals, "datadog_services").each do |name|
    return true if grouped_count(snapshot, "datadog_services", name).positive?
  end
  listed_names(signals, "datadog_rum").each do |name|
    return true if grouped_count(snapshot, "datadog_rum", name).positive?
  end
  listed_names(signals, "linear_teams").each do |name|
    return true if grouped_count(snapshot, "linear_teams", name).positive?
  end
  if honeybadger_enabled?(signals)
    return true if integer_count(
      snapshot.is_a?(Hash) ? (snapshot["honeybadger_faults"] || snapshot[:honeybadger_faults]) : 0
    ).positive?
  end

  false
end

command = ARGV.fetch(0)

case command
when "ensure_global"
  config_path = ARGV.fetch(1)
  data = load_yaml(config_path)
  if data.empty?
    dump_yaml(config_path, default_global)
  end

when "register_repo"
  config_path = ARGV.fetch(1)
  repo_path = File.expand_path(ARGV.fetch(2))
  data = load_yaml(config_path)
  data["version"] ||= 1
  data["defaults"] ||= default_global["defaults"]
  repos = data["repos"]
  repos = [] unless repos.is_a?(Array)
  paths = repos.map do |entry|
    entry.is_a?(Hash) ? (entry["path"] || entry[:path]).to_s : entry.to_s
  end
  unless paths.include?(repo_path)
    repos << { "path" => repo_path }
    data["repos"] = repos
    dump_yaml(config_path, data)
  end

when "ensure_repo_config"
  repo_yml = ARGV.fetch(1)
  unless File.file?(repo_yml)
    dump_yaml(repo_yml, initial_repo_config)
  end

when "list_repos"
  config_path = ARGV.fetch(1)
  data = load_yaml(config_path)
  repo_paths(data).each { |path| puts path }

when "progress_pid_state"
  repo_yml = ARGV.fetch(1)
  puts progress_pid_state(load_yaml(repo_yml))

when "set_progress_pid"
  repo_yml = ARGV.fetch(1)
  pid = Integer(ARGV.fetch(2))
  raise ArgumentError, "pid must be positive" unless pid.positive?

  data = load_yaml(repo_yml)
  data["progress_pid"] = pid
  dump_yaml(repo_yml, data)

when "clear_progress_pid"
  repo_yml = ARGV.fetch(1)
  data = load_yaml(repo_yml)
  data.delete("progress_pid")
  data.delete(:progress_pid)
  dump_yaml(repo_yml, data)

when "trunk_name"
  repo_yml = ARGV.fetch(1)
  puts trunk_name(load_yaml(repo_yml))

when "herdr_create_path"
  puts herdr_create_path(json_load(ARGV.fetch(1)))

when "herdr_list_path"
  json_path = ARGV.fetch(1)
  branch = ARGV.fetch(2)
  puts herdr_list_path(json_load(json_path), branch)

when "herdr_create_workspace"
  puts herdr_create_workspace(json_load(ARGV.fetch(1)))

when "herdr_list_workspace"
  json_path = ARGV.fetch(1)
  branch = ARGV.fetch(2)
  puts herdr_list_workspace(json_load(json_path), branch)

when "herdr_pane_id"
  json_path = ARGV.fetch(1)
  checkout = ARGV.fetch(2)
  puts herdr_pane_id(json_load(json_path), checkout)

when "remove_copied_dir"
  remove_copied_dir(ARGV.fetch(1), ARGV.fetch(2))

when "note_word"
  puts note_word(ARGV.fetch(1))

when "open_diagnosis_value"
  puts string_field(load_yaml(ARGV.fetch(1)), "open_diagnosis")

when "set_open_diagnosis"
  repo_yml = ARGV.fetch(1)
  data = store_string_field(load_yaml(repo_yml), "open_diagnosis", ARGV.fetch(2))
  dump_yaml(repo_yml, data)

when "clear_open_diagnosis"
  repo_yml = ARGV.fetch(1)
  data = clear_string_field(load_yaml(repo_yml), "open_diagnosis")
  dump_yaml(repo_yml, data)

when "workspace_slug"
  puts workspace_slug(ARGV.fetch(1))

when "parse_now"
  # Print: date weekday hour minute  (weekday: 1=Mon .. 7=Sun)
  now = ARGV.fetch(1)
  time = Time.strptime(now, "%Y-%m-%dT%H:%M:%S")
  # Ruby wday: 0=Sun..6=Sat → ISO 1=Mon..7=Sun
  iso_weekday = time.wday == 0 ? 7 : time.wday
  printf "%s %d %02d %02d\n", time.strftime("%Y-%m-%d"), iso_weekday, time.hour, time.min

when "signals_present"
  puts signals_present?(load_yaml(ARGV.fetch(1))) ? "yes" : "no"

when "snapshot_is_candidate"
  repo_yml = ARGV.fetch(1)
  snapshot_path = ARGV.fetch(2)
  puts snapshot_is_candidate?(load_yaml(repo_yml), load_yaml(snapshot_path)) ? "yes" : "no"

else
  warn "unknown command: #{command}"
  exit 1
end
