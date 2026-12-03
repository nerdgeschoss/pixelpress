class Pixelpress::WeasyPrintRenderer::Zugferd
  def initialize(
    data:,
    document_file_name: "factur-x.xml",
    document_type: "INVOICE",
    conformance_level: "EN 16931",
    version: "1.0"
  )
    @attachment_data = data

    @document_file_name = document_file_name
    @document_type = document_type
    @conformance_level = conformance_level
    @version = version
  end

  def with_files(&block)
    Dir.mktmpdir do |dir|
      xml_file_path = File.join(dir, @document_file_name)
      File.write(xml_file_path, @attachment_data)

      xmp_file_path = File.join(dir, "xmp_rdf.xml")
      File.write(xmp_file_path, xmp_metadata)

      block.call(cli_flags(xml_file_path, xmp_file_path))
    end
  end

  private

  def cli_flags(xml_file_path, xmp_file_path)
    [
      "--attachment", xml_file_path,
      "--attachment-relationship", "Alternative",
      "--xmp-metadata", xmp_file_path,
      "--pdf-variant", "pdf/a-3a"
    ]
  end

  def xmp_metadata
    <<~XML
      <rdf:RDF xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#">
        <rdf:Description rdf:about="" xmlns:fx="urn:factur-x:pdfa:CrossIndustryDocument:invoice:1p0#">
          <fx:DocumentType>#{@document_type}</fx:DocumentType>
          <fx:DocumentFileName>#{@document_file_name}</fx:DocumentFileName>
          <fx:Version>#{@version}</fx:Version>
          <fx:ConformanceLevel>#{@conformance_level}</fx:ConformanceLevel>
        </rdf:Description>
        <rdf:Description rdf:about="" xmlns:pdfaExtension="http://www.aiim.org/pdfa/ns/extension/" xmlns:pdfaSchema="http://www.aiim.org/pdfa/ns/schema#" xmlns:pdfaProperty="http://www.aiim.org/pdfa/ns/property#">
          <pdfaExtension:schemas>
            <rdf:Bag>
              <rdf:li rdf:parseType="Resource">
                <pdfaSchema:schema>Factur-X PDFA Extension Schema</pdfaSchema:schema>
                <pdfaSchema:namespaceURI>urn:factur-x:pdfa:CrossIndustryDocument:invoice:1p0#</pdfaSchema:namespaceURI>
                <pdfaSchema:prefix>fx</pdfaSchema:prefix>
                <pdfaSchema:property>
                  <rdf:Seq>
                    <rdf:li rdf:parseType="Resource"><pdfaProperty:name>DocumentFileName</pdfaProperty:name><pdfaProperty:valueType>Text</pdfaProperty:valueType><pdfaProperty:category>external</pdfaProperty:category><pdfaProperty:description>The name of the embedded XML document</pdfaProperty:description></rdf:li>
                    <rdf:li rdf:parseType="Resource"><pdfaProperty:name>DocumentType</pdfaProperty:name><pdfaProperty:valueType>Text</pdfaProperty:valueType><pdfaProperty:category>external</pdfaProperty:category><pdfaProperty:description>The type of the hybrid document</pdfaProperty:description></rdf:li>
                    <rdf:li rdf:parseType="Resource"><pdfaProperty:name>Version</pdfaProperty:name><pdfaProperty:valueType>Text</pdfaProperty:valueType><pdfaProperty:category>external</pdfaProperty:category><pdfaProperty:description>The version of the XML schema</pdfaProperty:description></rdf:li>
                    <rdf:li rdf:parseType="Resource"><pdfaProperty:name>ConformanceLevel</pdfaProperty:name><pdfaProperty:valueType>Text</pdfaProperty:valueType><pdfaProperty:category>external</pdfaProperty:category><pdfaProperty:description>The conformance level of the XML document</pdfaProperty:description></rdf:li>
                  </rdf:Seq>
                </pdfaSchema:property>
              </rdf:li>
            </rdf:Bag>
          </pdfaExtension:schemas>
        </rdf:Description>
      </rdf:RDF>
    XML
  end
end
