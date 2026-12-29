# coding: UTF-8

require 'test_helper'

# utf16 hex representation:
# foo: 0066006F006F
# bar: 006200610072
# qux: 007100750078

class FdfHexTest < Minitest::Test
  def test_fdf_generation
    fdf = PdfForms::FdfHex.new :field1 => 'foo', :other_field => 'bar qux'
    assert fdf_text = fdf.to_fdf
    assert_match %r{<</T\(field1\)/V<FEFF0066006F006F>>>}, fdf_text
    assert_match %r{<</T\(other_field\)/V<FEFF0062006100720020007100750078>>>}, fdf_text
  end

  def test_quoting_field_names
    fdf_text = PdfForms::FdfHex.new("a(b)\\\r" => 'foo').to_fdf
    assert_includes fdf_text, '<</T(a\(b\)\\\\\r)/V<FEFF0066006F006F>>>'
  end

  # the second byte of this character is a backslash in Shift_JIS
  def test_quoting_field_names_in_multibyte_encodings
    fdf_text = PdfForms::FdfHex.new("ソ)".encode('Shift_JIS') => 'foo').to_fdf
    assert_includes fdf_text.b, "<</T(\x83\\\\\\))/V<FEFF0066006F006F>>>".b
  end

  def test_multival
    fdf = PdfForms::FdfHex.new :field1 => %w(foo bar)
    assert fdf_text = fdf.to_fdf
    assert_match '<</T(field1)/V[<FEFF0066006F006F><FEFF006200610072>]>>', fdf_text
  end

  def test_nil
    fdf = PdfForms::FdfHex.new :field1 => nil
    assert fdf_text = fdf.to_fdf
    assert_match '<</T(field1)/V<FEFF>>>', fdf_text
  end
end
