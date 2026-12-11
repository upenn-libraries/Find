# frozen_string_literal: true

describe Catalog::SearchBarComponent, type: :components do
  let(:rendered) do
    render_inline(described_class.new(url: '/catalog', params: ActionController::Parameters.new))
  end
  let(:label) { I18n.t('blacklight.search.form.search.label') }

  it 'can be found by its label, and does not hide one behind an aria-label' do
    expect(rendered).to have_field(label)
    expect(rendered.css('input[type="search"]').first['aria-label']).to be_nil
  end

  it 'offers a submit button a person can name' do
    expect(rendered).to have_button(I18n.t('search.button.label'))
  end
end
