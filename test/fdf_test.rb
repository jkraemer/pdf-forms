# coding: UTF-8

require 'test_helper'

class FdfTest < Minitest::Test
  def test_fdf_generation
    fdf = PdfForms::Fdf.new :field1 => 'fieldvalue1', :other_field => 'some other value'
    assert fdf_text = fdf.to_fdf
    assert_match %r{<</T\(field1\)/V\(fieldvalue1\)>>}, fdf_text
    assert_match %r{<</T\(other_field\)/V\(some other value\)>>}, fdf_text
  end

  def test_quoting
    fdf = PdfForms::Fdf.new :field1 => ' field(va)lue1'
    assert fdf_text = fdf.to_fdf
    assert_match '<</T(field1)/V( field\(va\)lue1)>>', fdf_text
  end

  def test_quoting_line_breaks
    ["a\nb", "a\rb", "a\r\nb"].each do |value|
      fdf_text = PdfForms::Fdf.new(:field1 => value).to_fdf
      assert_includes fdf_text, '<</T(field1)/V(a\rb)>>'
    end
  end

  def test_quoting_line_breaks_in_multival
    fdf_text = PdfForms::Fdf.new(:field1 => ["a\rb", 'c']).to_fdf
    assert_includes fdf_text, '<</T(field1)/V[(a\rb)(c)]>>'
  end

  def test_quoting_field_names
    fdf_text = PdfForms::Fdf.new("a(b)\\\r" => 'c', 'd' => { "e)\r" => 'f' }).to_fdf
    assert_includes fdf_text, '<</T(a\(b\)\\\\\r)/V(c)>>'
    assert_includes fdf_text, '<</T(d_e\)\r)/V(f)>>'
  end

  def test_multival
    fdf = PdfForms::Fdf.new :field1 => %w(one two)
    assert fdf_text = fdf.to_fdf
    assert_match '<</T(field1)/V[(one)(two)]>>', fdf_text
  end
end
