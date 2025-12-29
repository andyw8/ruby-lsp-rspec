# typed: false
# frozen_string_literal: true

require_relative "spec_helper"

RSpec.describe RubyLsp::RSpec do
  include RubyLsp::TestHelper

  describe "hover" do
    it "shows the let declaration content" do
      source = <<~RUBY
        RSpec.describe Foo do
          let(:variable) { User.create(name: "John") }

          it "does something" do
            variable
          end
        end
      RUBY

      tempfile = Tempfile.new(["", "_fake_spec.rb"])
      tempfile.write(source)
      tempfile.close
      uri = URI(tempfile.path)

      with_server(source, uri) do |server, uri|
        server.process_message(
          {
            id: 1,
            method: "textDocument/hover",
            params: {
              textDocument: { uri: uri },
              position: { line: 4, character: 4 },
            },
          },
        )

        response = pop_result(server).response

        expect(response).not_to be_nil
        expect(response.contents.value).to include("User.create")
        expect(response.contents.value).to include("Go to definition")
      end
    ensure
      tempfile&.unlink
    end

    it "shows the subject declaration content" do
      source = <<~RUBY
        RSpec.describe Foo do
          subject { described_class.new }

          it "does something" do
            subject
          end
        end
      RUBY

      tempfile = Tempfile.new(["", "_fake_spec.rb"])
      tempfile.write(source)
      tempfile.close
      uri = URI(tempfile.path)

      with_server(source, uri) do |server, uri|
        server.process_message(
          {
            id: 1,
            method: "textDocument/hover",
            params: {
              textDocument: { uri: uri },
              position: { line: 4, character: 4 },
            },
          },
        )

        response = pop_result(server).response

        expect(response).not_to be_nil
        expect(response.contents.value).to include("described_class.new")
        expect(response.contents.value).to include("Go to definition")
      end
    ensure
      tempfile&.unlink
    end

    it "shows named subject declaration content" do
      source = <<~RUBY
        RSpec.describe Foo do
          subject(:user) { User.new }

          it "does something" do
            user
          end
        end
      RUBY

      tempfile = Tempfile.new(["", "_fake_spec.rb"])
      tempfile.write(source)
      tempfile.close
      uri = URI(tempfile.path)

      with_server(source, uri) do |server, uri|
        server.process_message(
          {
            id: 1,
            method: "textDocument/hover",
            params: {
              textDocument: { uri: uri },
              position: { line: 4, character: 4 },
            },
          },
        )

        response = pop_result(server).response

        expect(response).not_to be_nil
        expect(response.contents.value).to include("User.new")
        expect(response.contents.value).to include("Go to definition")
      end
    ensure
      tempfile&.unlink
    end

    it "shows multi-line let declaration" do
      source = <<~RUBY
        RSpec.describe Foo do
          let(:complex_object) do
            result = process_data
            result.transform
          end

          it "does something" do
            complex_object
          end
        end
      RUBY

      tempfile = Tempfile.new(["", "_fake_spec.rb"])
      tempfile.write(source)
      tempfile.close
      uri = URI(tempfile.path)

      with_server(source, uri) do |server, uri|
        server.process_message(
          {
            id: 1,
            method: "textDocument/hover",
            params: {
              textDocument: { uri: uri },
              position: { line: 7, character: 4 },
            },
          },
        )

        response = pop_result(server).response

        expect(response).not_to be_nil
        expect(response.contents.value).to include("process_data")
        expect(response.contents.value).to include("transform")
        expect(response.contents.value).to include("Go to definition")
      end
    ensure
      tempfile&.unlink
    end

    it "shows let! declaration content" do
      source = <<~RUBY
        RSpec.describe Foo do
          let!(:eager_variable) { create_resource }

          it "does something" do
            eager_variable
          end
        end
      RUBY

      tempfile = Tempfile.new(["", "_fake_spec.rb"])
      tempfile.write(source)
      tempfile.close
      uri = URI(tempfile.path)

      with_server(source, uri) do |server, uri|
        server.process_message(
          {
            id: 1,
            method: "textDocument/hover",
            params: {
              textDocument: { uri: uri },
              position: { line: 4, character: 4 },
            },
          },
        )

        response = pop_result(server).response

        expect(response).not_to be_nil
        expect(response.contents.value).to include("create_resource")
        expect(response.contents.value).to include("Go to definition")
      end
    ensure
      tempfile&.unlink
    end

    it "returns nil when hovering over non-existent method" do
      source = <<~RUBY
        RSpec.describe Foo do
          it "does something" do
            unknown_method
          end
        end
      RUBY

      tempfile = Tempfile.new(["", "_fake_spec.rb"])
      tempfile.write(source)
      tempfile.close
      uri = URI(tempfile.path)

      with_server(source, uri) do |server, uri|
        server.process_message(
          {
            id: 1,
            method: "textDocument/hover",
            params: {
              textDocument: { uri: uri },
              position: { line: 2, character: 4 },
            },
          },
        )

        response = pop_result(server).response

        expect(response).to be_nil
      end
    ensure
      tempfile&.unlink
    end
  end
end
