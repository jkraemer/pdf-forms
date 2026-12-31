# coding: UTF-8

module PdfForms
  class Field
    # FieldType: Button
    # FieldName: Sprachoptionen_Inverssuche_Widerspruch
    # FieldFlags: 0
    # FieldJustification: Left
    # FieldStateOption: Ja
    # FieldStateOption: Off
    #
    # Representation of a PDF Form Field
    def initialize(field_description)
      last_value = nil
      field_description.each_line do |line|
        line.chomp!

        if line =~ /^Field([A-Za-z]+):\s+(.*)/
          _, key, value = *$~

          if key == 'StateOption'
            (@options ||= []) << value

          else
            value.chomp!
            last_value = value
            key = key.split(/(?=[A-Z])/).map(&:downcase).join('_')
            if ATTRS.include?(key.to_sym) || ATTRS_NOT_IN_HASH.include?(key.to_sym)
              instance_variable_set("@#{key}", value)
            else
              # Fields that we didn't anticipate. They are kept on this
              # instance: the lines can come from a multiline value, so they
              # must not define methods on the class.
              (@extra_attributes ||= {})[key.to_sym] = value
            end
          end

        else
          # pdftk returns a line that doesn't start with "Field"
          # It happens when a text field has multiple lines
          last_value << "\n" << line
        end
      end
    end

    def to_hash
      hash = {}
      ATTRS.each do |attribute|
        hash[attribute] = self.send(attribute)
      end

      hash
    end

    def method_missing(name, *args, &block)
      return super unless args.empty? && extra_attribute?(name)
      @extra_attributes[name]
    end

    def respond_to_missing?(name, include_private = false)
      extra_attribute?(name) || super
    end

    # Common Fields
    ATTRS = [:name, :type, :options, :flags, :justification, :value, :value_default, :name_alt, :max_length]
    ATTRS.each {|attribute| attr_reader attribute}

    # Fields that pdftk reports for some fields only, not included in to_hash
    ATTRS_NOT_IN_HASH = [:state_option_display, :style_default, :value_rich_text]
    ATTRS_NOT_IN_HASH.each {|attribute| attr_reader attribute}

    private

    def extra_attribute?(name)
      !@extra_attributes.nil? && @extra_attributes.key?(name)
    end
  end
end
