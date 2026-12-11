# frozen_string_literal: true

describe Fulfillment::UnavailableComponent, type: :components do
  subject(:rendered) { render_inline(described_class.new(options_set: options_set)) }

  let(:options_set) { Fulfillment::OptionsSet.new(item: item, user: user) }
  let(:user) { build(:user) }
  let(:item) { build(:item, :not_in_place) }

  before { allow(user).to receive(:ill_blocked?).and_return false }

  context 'with a courtesy borrower' do
    let(:user) { build(:user, :courtesy_borrower) }

    it 'renders the account type message' do
      expect(rendered).to have_text 'for your account type'
    end

    it 'links to Ask us and WorldCat' do
      expect(rendered).to have_link 'Ask us', href: I18n.t('urls.help.ask')
      expect(rendered).to have_link 'WorldCat', href: I18n.t('urls.external_services.worldcat')
    end
  end

  context 'with a user with an ILL block' do
    before { allow(user).to receive(:ill_blocked?).and_return true }

    it 'renders the block message' do
      expect(rendered).to have_text "There's a block on your account"
      expect(rendered).to have_link 'Ask us', href: I18n.t('urls.help.ask')
    end
  end

  context 'with a material type excluded from ILL' do
    let(:item) { build(:item, :laptop_material_type_not_in_place) }

    it 'renders the material type message' do
      expect(rendered).to have_text "We can't request this kind of item"
      expect(rendered).to have_link 'Ask us', href: I18n.t('urls.help.ask')
    end
  end

  context 'with no known reason' do
    before { allow(options_set).to receive(:empty_reason).and_return nil }

    it 'renders the default message' do
      expect(rendered).to have_text I18n.t('requests.form.options.none.info')
    end
  end
end
