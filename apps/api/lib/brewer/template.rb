# frozen_string_literal: true

require "json"

# Parse the supported Brewfile declarations as data. Never evaluate Ruby.
module Template
  TOKEN = /[a-zA-Z0-9][a-zA-Z0-9@+._-]*/
  PACKAGE = %r{(?:#{TOKEN}/#{TOKEN}/)?#{TOKEN}}
  BREW = /\Abrew +"(#{PACKAGE})"(?:, *(?:args: *(\[.*\])|restart_service: *:changed))?\z/
  CASK = /\Acask +"(#{PACKAGE})"\z/
  TAP = %r{\Atap +"(#{TOKEN}/#{TOKEN})"\z}
  MAS = /\Amas +"[^"]+", *id: *([1-9][0-9]*)\z/

  def self.read(path)
    raise ArgumentError, "Invalid template name" unless /\A#{TOKEN}\.brewfile\z/.match?(path.basename.to_s)

    path.each_line.with_index(1).filter_map do |line, number|
      line = line.strip
      next if line.empty? || line.start_with?("#")

      command(line)
    rescue ArgumentError, JSON::ParserError => e
      raise ArgumentError, "#{path}:#{number} #{e.message}"
    end
  end

  def self.command(line)
    case line
    when BREW then brew(Regexp.last_match(1), Regexp.last_match(2))
    when CASK then "brew install --cask #{Regexp.last_match(1)}"
    when TAP then "brew tap #{Regexp.last_match(1)}"
    when MAS then "mas install #{Regexp.last_match(1)}"
    else raise ArgumentError, "Unsupported declaration"
    end
  end

  def self.brew(name, options)
    args = options ? JSON.parse(options) : []
    unless args.all? { |arg| arg.is_a?(String) && /\A#{TOKEN}\z/.match?(arg) }
      raise ArgumentError, "Invalid brew arguments"
    end

    ["brew install", name, *args.map { |arg| "--#{arg}" }].join(" ")
  end
end
