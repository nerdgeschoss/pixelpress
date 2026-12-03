class Pixelpress::WeasyPrintRenderer
  class WeasyPrintInstallationError < StandardError; end
  class WeasyPrintExecutionError < StandardError; end

  def initialize
    @flags = {}
  end

  def render(input)
    output = Tempfile.new
    success = with_cli_flags do |cli_flags|
      system(executable_path, *cli_flags, input.path, output.path)
    end

    unless success
      raise WeasyPrintExecutionError.new("WeasyPrint execution failed with exit code #{$?.exitstatus}")
    end

    output
  end

  def version
    `#{executable_path} --version`.chomp.scan(/(\d+\.\d+)/).flatten.first
  end

  def attach_zugferd_data(...)
    @zugferd = Zugferd.new(...)
  end

  def set_flags(**flags)
    @flags = flags.stringify_keys
  end

  private

  def with_cli_flags(&block)
    if @zugferd
      @zugferd.with_files do |more_cli_flags|
        block.call([*more_cli_flags, *cli_flags])
      end
    else
      block.call(cli_flags)
    end
  end

  def cli_flags
    cli_flags = []

    # Default to utf-8 encoding, unless another one is specified
    unless @flags.key?("encoding")
      cli_flags += ["--encoding", "utf-8"]
    end

    @flags.each do |key, value|
      Array(value).each do
        cli_flags += ["--#{key.dasherize}", value]
      end
    end

    cli_flags
  end

  def executable_path
    path = `which weasyprint`.chomp

    if path.blank?
      raise WeasyPrintInstallationError.new("Unable to locate weasyprint binary. Please make sure it's in your PATH.")
    end

    path
  end
end
