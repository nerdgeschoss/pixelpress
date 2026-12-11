module Pixelpress
  module Rendering
    extend ActiveSupport::Concern

    included do
      attr_reader :renderer

      def initialize(renderer: nil)
        super()
        @renderer = renderer || WeasyPrintRenderer.new
      end

      def document
        @document ||= begin
          file = Tempfile.new
          file.write render_to_string(template)
          file.rewind
          Document.new file, renderer, filename: (try(:filename) || try(:file_name))
        end
      end

      protected

      def template
        ['printers', controller_path.sub('_printer', ''), @template_name].join('/')
      end
    end
  end
end
