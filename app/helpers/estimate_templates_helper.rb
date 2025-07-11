module EstimateTemplatesHelper
  def get_category_icon(category)
    icons = {
      'web_app' => '🌐',
      'mobile_app' => '📱', 
      'enterprise' => '🏢',
      'ecommerce' => '🛒',
      'social' => '👥',
      'utility' => '🔧'
    }
    
    content_tag :span, icons[category] || '📋', class: 'text-2xl'
  end
  
  def render_template_field(field, form)
    case field['type']
    when 'select'
      render_select_field(field, form)
    when 'checkbox'
      render_checkbox_field(field, form)
    when 'text'
      render_text_field(field, form)
    when 'textarea'
      render_textarea_field(field, form)
    when 'number'
      render_number_field(field, form)
    else
      render_text_field(field, form)
    end
  end
  
  private
  
  def render_select_field(field, form)
    content_tag :div, class: 'mb-4' do
      label = content_tag :label, field['label'], class: 'block text-sm font-medium text-gray-700 mb-2'
      select = form.select "template_inputs[#{field['name']}]", 
                          options_for_select([['선택해주세요', '']] + field['options'].map { |opt| [opt, opt] }),
                          {},
                          { class: 'mt-1 block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-blue-500 focus:border-blue-500', required: field['required'] }
      label + select
    end
  end
  
  def render_checkbox_field(field, form)
    content_tag :div, class: 'mb-4' do
      label = content_tag :label, field['label'], class: 'block text-sm font-medium text-gray-700 mb-3'
      checkboxes = content_tag :div, class: 'space-y-2' do
        field['options'].map do |option|
          content_tag :label, class: 'inline-flex items-center' do
            checkbox = form.check_box "template_inputs[#{field['name']}][]", 
                                     { class: 'rounded border-gray-300 text-blue-600 shadow-sm focus:border-blue-300 focus:ring focus:ring-blue-200 focus:ring-opacity-50' },
                                     option, ''
            text = content_tag :span, option, class: 'ml-2 text-sm text-gray-700'
            checkbox + text
          end
        end.join.html_safe
      end
      label + checkboxes
    end
  end
  
  def render_text_field(field, form)
    content_tag :div, class: 'mb-4' do
      label = content_tag :label, field['label'], class: 'block text-sm font-medium text-gray-700 mb-2'
      input = form.text_field "template_inputs[#{field['name']}]", 
                             class: 'mt-1 block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-blue-500 focus:border-blue-500',
                             placeholder: field['placeholder'],
                             required: field['required']
      label + input
    end
  end
  
  def render_textarea_field(field, form)
    content_tag :div, class: 'mb-4' do
      label = content_tag :label, field['label'], class: 'block text-sm font-medium text-gray-700 mb-2'
      textarea = form.text_area "template_inputs[#{field['name']}]", 
                               class: 'mt-1 block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-blue-500 focus:border-blue-500',
                               placeholder: field['placeholder'],
                               rows: 3,
                               required: field['required']
      label + textarea
    end
  end
  
  def render_number_field(field, form)
    content_tag :div, class: 'mb-4' do
      label = content_tag :label, field['label'], class: 'block text-sm font-medium text-gray-700 mb-2'
      input = form.number_field "template_inputs[#{field['name']}]", 
                               class: 'mt-1 block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-blue-500 focus:border-blue-500',
                               placeholder: field['placeholder'],
                               required: field['required']
      label + input
    end
  end
end
