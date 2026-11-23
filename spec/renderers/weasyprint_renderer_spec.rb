
require 'spec_helper'

describe Pixelpress::WeasyPrintRenderer do
  let(:renderer) { Pixelpress::WeasyPrintRenderer.new }
  let (:input) do
    file = Tempfile.new
    file.write <<~HTML
      <html lang="de">
        <head>
          <meta name=author content="Bärbel Garçon">
        </head>
        <body>
          <h1>Hêllo Wörld</h1>
        </body>
      </html>
    HTML
    file.rewind
    file
  end

  it "renders html to pdf" do
    reader = PDF::Reader.new(renderer.render(input))

    expect(reader.info[:Author]).to eq("Bärbel Garçon")
    expect(reader.page_count).to eq(1)
    page = reader.pages.sole
    expect(page.text).to eq("Hêllo Wörld")
  end

  it "can attach ZUGFeRD data" do
    renderer.attach_zugferd_data(
      data: File.read(File.join(spec_root, "fixtures/zugferd_example.xml"))
    )

    rendered = renderer.render(input)
    reader = PDF::Reader.new(rendered)

    FileUtils.cp(rendered, "/Users/daniel/dev/nerdgeschoss/example.pdf")

    expect(reader.metadata).to include("<rdf:RDF")
  end

  it "accepts any WeasyPrint flags" do
    renderer.set_flags(
      attachment: File.join(spec_root, "fixtures/factur-x.xml"),
      attachment_relationship: "Data",
      xmp_metadata: File.join(spec_root, "fixtures/rdf.xml"),
      pdf_variant: "pdf/a-3a"
    )

    rendered = renderer.render(input)
    reader = PDF::Reader.new(rendered)

    expect(reader.metadata).to include("<rdf:RDF")
  end

  context "when the weasyprint binary can't be found" do
    it "raises an error" do
      expect(renderer).to receive(:`).with('which weasyprint').and_return("")

      expect {
        PDF::Reader.new(renderer.render(input))
      }.to raise_error(/Unable to locate weasyprint/)
    end
  end

  context "when weasyprint exits with non-zero exit code" do
    it "reraises a reasonable error" do
      expect(renderer).to receive(:system) do
        Kernel.system("exit 1")
      end

      expect {
        renderer.render(input)
      }.to raise_error(Pixelpress::WeasyPrintRenderer::WeasyPrintExecutionError, "WeasyPrint execution failed with exit code 1")
    end
  end
end
