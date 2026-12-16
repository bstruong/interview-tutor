# frozen_string_literal: true

module Typing
  # Formats the live CodeMirror buffer for coach prompts with real 1-based lines.
  class EditorContext
    def self.numbered_buffer(buffer)
      buffer.to_s.each_line.map.with_index(1) { |line, n| "#{n}|#{line.chomp}" }.join("\n")
    end

    def self.cursor_line(buffer, cursor)
      return if cursor.nil? || cursor.to_s.empty?

      pos = cursor.to_i.clamp(0, buffer.to_s.length)
      buffer.to_s[0, pos].count("\n") + 1
    end

    def self.block(buffer:, selection: nil, cursor: nil)
      out = +"<<live_editor_buffer lines=1-based>>\n#{numbered_buffer(buffer)}\n<</live_editor_buffer>>"
      out << "\n<<selection>>\n#{selection}\n<</selection>>" if selection.present?
      return out if cursor.nil? || cursor.to_s.empty?

      out << "\n<<cursor>>#{cursor}<</cursor>>"
      line = cursor_line(buffer, cursor)
      out << "\n<<cursor_line>>#{line}<</cursor_line>>" if line
      out
    end
  end
end
