# frozen_string_literal: true

describe Account::ShowComponent, type: :components do
  let(:user) { create(:user) }
  let(:rendered) { render_inline(described_class.new(user: user)) }

  it 'renders a link to shelf' do
    expect(rendered).to have_link(href: shelf_path)
  end

  it 'renders a link to bookmarks' do
    expect(rendered).to have_link(href: bookmarks_path)
  end

  it 'renders a link to fines and fees' do
    expect(rendered).to have_link(href: fines_and_fees_path)
  end

  it 'renders a link to settings' do
    expect(rendered).to have_link(href: settings_path)
  end

  it 'renders a link to the ILL form' do
    expect(rendered).to have_link(href: ill_new_request_path)
  end

  it 'renders the log out card' do
    expect(rendered).to have_button(I18n.t('header.sign_out')).and have_text(I18n.t('menu.log_out_description'))
  end

  context 'when the name is known' do
    let(:rendered) { render_inline(described_class.new(user: user, name: 'First Last')) }

    it 'says who is logged in' do
      expect(rendered).to have_text I18n.t('menu.log_out_description_named', name: 'First Last')
    end
  end

  context 'when user is a courtesy borrower' do
    let(:user) { create(:user, :courtesy_borrower) }

    it 'does not render a link to the ILL form' do
      expect(rendered).not_to have_link(href: ill_new_request_path)
    end
  end
end
