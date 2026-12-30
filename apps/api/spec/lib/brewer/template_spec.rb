# frozen_string_literal: true

require "minitest/autorun"
require "tmpdir"
require "pathname"
require "./lib/brewer/template"

describe Template do
  it "renders supported declarations" do
    _(Template.command('brew "vim", args: ["with-lua","with-gettext"]')).must_equal "brew install vim --with-lua --with-gettext"
    _(Template.command('cask "mitmproxy"')).must_equal "brew install --cask mitmproxy"
    _(Template.command('tap "homebrew/core"')).must_equal "brew tap homebrew/core"
    _(Template.command('mas "Example", id: 123')).must_equal "mas install 123"
  end

  it "rejects Ruby expressions, invalid names and unexpected options" do
    ['brew "vim".upcase', 'brew "--help"', 'brew "two words"', 'brew "vim", args: [1]',
     'brew "vim", args: ["two words"]', 'brew "vim", unknown: true'].each do |line|
      _ { Template.command(line) }.must_raise ArgumentError
    end
  end

  it "validates template names before including them in the byline" do
    _ { Template.read(Pathname.new("two words.brewfile")) }.must_raise ArgumentError
  end

  it "reports the file and line of unsupported declarations" do
    Dir.mktmpdir do |dir|
      path = Pathname.new(dir).join("Sample.brewfile")
      path.write("# Example\n\ninvalid\n")
      error = _ { Template.read(path) }.must_raise ArgumentError
      _(error.message).must_include "Sample.brewfile:3"
    end
  end
end
