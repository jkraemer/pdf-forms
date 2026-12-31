# coding: UTF-8

require 'test_helper'
require 'tmpdir'

class PdfTest < Minitest::Test

  def setup
    @pdftk = PdfForms::PdftkWrapper.new 'pdftk'
  end

  def test_fields
    pdf = PdfForms::Pdf.new 'test/fixtures/form.pdf', @pdftk
    assert fields = pdf.fields
    assert fields.any?
    assert fields.detect{|f|f.name == 'program_name'}
  end

  def test_fields_utf8
    pdf = PdfForms::Pdf.new 'test/fixtures/utf8.pdf', @pdftk, utf8_fields: true
    assert fields = pdf.fields
    assert fields.any?
    assert fields.detect{|f|f.name == '•?((¯°·._.• µţƒ-8 ƒɨ€ℓď •._.·°¯))؟•'}
  end

  def test_should_have_field_metadata
    pdf = PdfForms::Pdf.new 'test/fixtures/form.pdf', @pdftk
    assert f = pdf.field('area5_answer4')
    assert_equal 'Button', f.type
    assert_equal ['NOT YET', 'Off', 'SOMETIMES', 'YES'], f.options.sort
  end

  def test_field_values_should_not_break_reading_other_pdfs
    pdftk = PdfForms::PdftkWrapper.new 'pdftk', data_format: 'XFdf'
    Dir.mktmpdir do |dir|
      filled = File.join dir, 'filled.pdf'
      value = "a\nFieldInitialize: marker"
      pdftk.fill_form 'test/fixtures/form.pdf', filled, 'program_name' => value
      assert_equal 'a', PdfForms::Pdf.new(filled, pdftk).field('program_name').value
    end
    assert PdfForms::Pdf.new('test/fixtures/form.pdf', pdftk).field('program_name')
  end

  def test_should_error_when_file_not_readable
    assert_raises(IOError){
      PdfForms::Pdf.new 'foo/bar.pdf', @pdftk
    }
  end
end
