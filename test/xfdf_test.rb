# coding: UTF-8

require 'test_helper'

class XfdfTest < Minitest::Test
  def test_fdf_generation
    fdf = PdfForms::XFdf.new :field1 => 'fieldvalue1', :other_field => 'some other value'
    assert fdf_text = fdf.to_fdf
    assert_match %r{<field name=\"field1\"><value>fieldvalue1</value></field>}, fdf_text
    assert_match %r{<field name=\"other_field\"><value>some other value</value></field>}, fdf_text
  end

  def test_quoting
    fdf = PdfForms::XFdf.new :field1 => 'some<1>'
    assert fdf_text = fdf.to_fdf
    assert_match %r{<field name=\"field1\"><value>some&lt;1&gt;</value></field>}, fdf_text
  end

  def test_double_quotes_in_field_name
    fdf = PdfForms::XFdf.new "field \"one\"" => 'some<1>'
    assert fdf_text = fdf.to_fdf
    assert_match %r{<field name=\"field &quot;one&quot;\"><value>some&lt;1&gt;</value></field>}, fdf_text
  end

  def test_preserves_whitespace_in_field_names_and_values
    name = 'Field  A'
    value = "First    line\n\n    Second line"
    xfdf = PdfForms::XFdf.new(name => value).to_fdf
    field = REXML::Document.new(xfdf).root.elements['fields/field']

    assert_equal name, field.attributes['name']
    assert_equal value, field.elements['value'].text
  end

  def test_multival
    fdf = PdfForms::XFdf.new :field1 => %w(one two)
    assert fdf_text = fdf.to_fdf
    assert_match %r{<field name=\"field1\"><value>one two</value></field>}, fdf_text
  end
end
