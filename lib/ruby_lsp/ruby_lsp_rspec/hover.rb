# typed: strict
# frozen_string_literal: true

module RubyLsp
  module RSpec
    class Hover
      include ::RubyLsp::Requests::Support::Common

      #: (ResponseBuilders::Hover, NodeContext, RubyIndexer::Index, Prism::Dispatcher) -> void
      def initialize(response_builder, node_context, index, dispatcher)
        @response_builder = response_builder
        @node_context = node_context
        @index = index
        dispatcher.register(self, :on_call_node_enter)
      end

      #: (Prism::CallNode) -> void
      def on_call_node_enter(node)
        message = node.message
        return unless message

        return if @node_context.locals_for_scope.include?(message)

        entries = @index[message]
        return unless entries
        return if entries.empty?

        # Show the first matching entry (typically from the same file)
        entry = entries.first
        block_content = extract_block_content(entry)
        return unless block_content

        format_hover_content(message, block_content, entry)
      end

      private

      #: (RubyIndexer::Entry) -> String?
      def extract_block_content(entry)
        source = File.read(entry.file_path)
        lines = source.lines

        loc = entry.location
        start_line = loc.start_line
        end_line = loc.end_line
        start_column = loc.start_column
        end_column = loc.end_column

        # Handle single-line blocks
        if start_line == end_line
          line = lines[start_line - 1]
          return unless line

          return line[start_column...end_column]
        end

        # Handle multi-line blocks
        result = []

        # First line: from start_column to end
        first_line = lines[start_line - 1]
        return unless first_line

        result << first_line[start_column..-1]

        # Middle lines: full lines
        ((start_line + 1)...(end_line)).each do |line_num|
          line = lines[line_num - 1]
          result << line if line
        end

        # Last line: from start to end_column
        last_line = lines[end_line - 1]
        result << last_line[0...end_column] if last_line

        result.join
      rescue StandardError
        # Return nil if file read fails
        nil
      end

      #: (String, String, RubyIndexer::Entry) -> void
      def format_hover_content(method_name, block_content, entry)
        # Format block content in Ruby code fence
        markdown_content = "```ruby\n#{block_content.strip}\n```"
        @response_builder.push(markdown_content, category: :documentation)

        # Create clickable link to definition location
        loc = entry.location
        definition_link = "[Go to definition](#{entry.file_path}##{loc.start_line})"
        @response_builder.push(definition_link, category: :links)
      end
    end
  end
end
