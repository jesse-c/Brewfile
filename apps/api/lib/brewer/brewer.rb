# frozen_string_literal: true

require "pathname"
require_relative "template"

# Brewer operates on a collection of Brewfiles, allowing you to list, search,
# and generate new ones.
class Brewer
  EXTENSION = ".brewfile"
  DEFAULT_PATH = Pathname.new("./lib/brewfiles/")

  def initialize
    @brewfiles = load_brewfiles(DEFAULT_PATH)
  end

  def present(brewfiles, format = "text")
    case format
    when "json"
      require "json"
      brewfiles.to_json
    else
      brewfiles.join("\n")
    end
  end

  def list
    @brewfiles.keys
              .map { |path| strip_ext path.basename }
              .sort
  end

  def search(queries)
    filter(queries)
      .keys
      .map { |path| strip_ext path }
      .sort
  end

  def generate(queries)
    sources = match(queries)

    names = sources.keys
                   .map { |path| strip_ext path.basename }
                   .sort
                   .join(", ")
                   .strip

    byline = ["# brewfile.io", "# Generated from #{names}", ""]

    byline + sources.values.flatten.sort
  end

  def load_brewfiles(root_path)
    root_path.children.select { |path| path.extname == EXTENSION }.to_h do |path|
      [path.basename, Template.read(path)]
    end
  end

  def strip_ext(file)
    File.basename(file, File.extname(file))
  end

  def filter(queries)
    @brewfiles.select do |path, _|
      path = strip_ext path.basename.to_s.downcase

      queries.any? { |query| path.include?(query.downcase) }
    end
  end

  def match(queries)
    @brewfiles.select do |path, _|
      path = strip_ext path.basename.to_s.downcase

      queries.any? { |query| path == query.downcase }
    end
  end
end
