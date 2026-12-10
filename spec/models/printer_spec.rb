require 'spec_helper'

describe Pixelpress::Base do
  let(:document) { InvoicePrinter.invoice }

  before do
    allow_any_instance_of(InvoicePrinter).to receive(:renderer) { Pixelpress::TestRenderer.new}
    ActionController::Base.append_view_path File.join(spec_root)
  end

  class InvoicePrinter < Pixelpress::Base
    def invoice
    end

    def filename
      'sasha'
    end
  end

  it 'selects the right template' do
    expect(document.html).to include 'Invoice'
  end

  it 'checks if the file name of pdf is correct' do
    expect(document.filename).to eq 'sasha'
  end
end
