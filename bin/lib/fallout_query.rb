#!/usr/bin/env ruby
# frozen_string_literal: true

# Shared weekday query pass for bin/fallout (stdlib only).
# Usage: fallout_query.rb <repo_path> <snapshot_path>
#
# repo_path is the first eligible checkout (tests snapshot progress_pid there).
# The snapshot is org-wide, not filtered to that repo.

require "date"
require "json"
require "open3"
require "yaml"
require "fileutils"

Encoding.default_external = Encoding::UTF_8
Encoding.default_internal = Encoding::UTF_8

def die(message)
  warn "fallout_query: #{message}"
  exit 1
end

def run!(*args)
  stdout, stderr, status = Open3.capture3(*args)
  die "#{args.join(" ")} failed: #{stderr.empty? ? stdout : stderr}" unless status.success?

  stdout
end

def parse_json(text, label)
  JSON.parse(text)
rescue JSON::ParserError => e
  die "could not parse #{label}: #{e.message}"
end

def extract_buckets(payload)
  return [] if payload.nil?

  case payload
  when Array
    payload
  when Hash
    if payload.key?("data")
      extract_buckets(payload["data"])
    elsif payload.key?("buckets")
      Array(payload["buckets"])
    elsif payload.key?("groups")
      Array(payload["groups"])
    elsif payload.key?("attributes")
      extract_buckets(payload["attributes"])
    else
      []
    end
  else
    []
  end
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

def facet_name(bucket)
  return "" unless bucket.is_a?(Hash)

  by = bucket["by"] || bucket["keys"] || bucket["group"]
  if by.is_a?(Hash)
    value = by.values.find { |item| item.is_a?(String) || item.is_a?(Numeric) }
    return value.to_s unless value.nil?
  elsif by.is_a?(Array)
    return by.first.to_s unless by.empty?
  end

  (bucket["service"] || bucket["name"] || bucket["key"] || bucket["application"]).to_s
end

def facet_count(bucket)
  return 0 unless bucket.is_a?(Hash)

  computes = bucket["computes"] || bucket["compute"]
  if computes.is_a?(Hash)
    value = computes["c0"] || computes["count"] || computes.values.first
    return integer_count(value)
  end

  integer_count(bucket["count"] || bucket["value"])
end

def facet_counts(payload)
  counts = {}
  extract_buckets(payload).each do |bucket|
    name = facet_name(bucket)
    next if name.empty?

    counts[name] = facet_count(bucket)
  end
  counts
end

def pup_aggregate(pup, group, query, group_by)
  stdout = run!(
    pup, "--no-agent", group, "aggregate",
    "--read-only", "--output=json",
    "--query=#{query}",
    "--from=14d",
    "--compute=count",
    "--group-by=#{group_by}",
    "--limit=50"
  )
  facet_counts(parse_json(stdout, "#{group} aggregate"))
end

def optional_rum_counts(pup)
  stdout, _stderr, status = Open3.capture3(
    pup, "--no-agent", "rum", "aggregate",
    "--read-only", "--output=json",
    "--query=@type:error env:production",
    "--from=14d",
    "--compute=count",
    "--group-by=@application.name",
    "--limit=50"
  )
  return {} unless status.success?

  facet_counts(JSON.parse(stdout))
rescue JSON::ParserError
  {}
end

def project_ids(payload)
  ids = []
  case payload
  when Array
    payload.each { |item| ids.concat(project_ids(item)) }
  when Hash
    id = payload["id"] || payload[:id]
    ids << id.to_s if id.is_a?(Integer) || (id.is_a?(String) && !id.empty?)
    payload.each_value { |value| ids.concat(project_ids(value)) }
  end
  ids.uniq
end

def fault_count(payload)
  case payload
  when Array
    payload.length
  when Hash
    results = payload["results"] || payload["faults"] || payload["data"]
    return results.length if results.is_a?(Array)

    integer_count(payload["count"] || payload["total"])
  else
    0
  end
end

def honeybadger_faults(hb)
  env_id = ENV["HONEYBADGER_PROJECT_ID"].to_s
  ids =
    if env_id.empty?
      project_ids(parse_json(run!(hb, "projects", "list", "-o", "json"), "hb projects list"))
    else
      [env_id]
    end
  return 0 if ids.empty?

  ids.sum do |id|
    payload = parse_json(
      run!(hb, "faults", "list", "--project-id", id, "--limit", "5", "-o", "json"),
      "hb faults list"
    )
    fault_count(payload)
  end
end

def issues_from(payload)
  case payload
  when Array
    payload
  when Hash
    list = payload["issues"] || payload["nodes"] || payload["data"]
    list.is_a?(Array) ? list : []
  else
    []
  end
end

def team_key(issue)
  return "" unless issue.is_a?(Hash)

  team = issue["team"]
  case team
  when String
    team
  when Hash
    (team["key"] || team["name"]).to_s
  else
    ""
  end
end

def linear_team_counts(linear)
  created_after = (Date.today - 14).strftime("%Y-%m-%d")
  payload = parse_json(
    run!(
      linear, "issue", "query",
      "--all-teams",
      "--state", "triage",
      "--state", "backlog",
      "--state", "unstarted",
      "--state", "started",
      "--created-after", created_after,
      "--limit", "all",
      "--json",
      "--no-input"
    ),
    "linear issue query"
  )
  counts = {}
  issues_from(payload).each do |issue|
    key = team_key(issue)
    next if key.empty?

    counts[key] = integer_count(counts[key]) + 1
  end
  counts
end

repo_path = ARGV.fetch(0)
snapshot_path = ARGV.fetch(1)
die "repo path is required" if repo_path.to_s.empty?
die "snapshot path is required" if snapshot_path.to_s.empty?

pup = ENV.fetch("FALLOUT_PUP", "pup")
hb = ENV.fetch("FALLOUT_HB", "hb")
linear = ENV.fetch("FALLOUT_LINEAR", "linear")

snapshot = {
  "version" => 1,
  "datadog_services" => pup_aggregate(pup, "logs", "env:production status:error", "service"),
  "datadog_rum" => optional_rum_counts(pup),
  "honeybadger_faults" => honeybadger_faults(hb),
  "linear_teams" => linear_team_counts(linear)
}

FileUtils.mkdir_p(File.dirname(snapshot_path))
File.write(snapshot_path, YAML.dump(snapshot))
