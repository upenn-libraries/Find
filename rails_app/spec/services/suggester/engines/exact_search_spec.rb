# frozen_string_literal: true

describe Suggester::Engines::ExactSearch do
  include_context 'with cleared engine registry'

  let(:engine) { described_class.new(query: query, context: {}) }

  describe '.suggest?' do
    context 'with a plain query' do
      let(:query) { 'query' }

      it 'returns false' do
        expect(described_class.suggest?(query)).to be false
      end
    end

    context 'with a quoted phrase' do
      let(:query) { '"exact phrase"' }

      it 'returns true' do
        expect(described_class.suggest?(query)).to be true
      end
    end

    context 'with a partially typed advanced query' do
      let(:query) { '"john sm' }

      it 'returns true' do
        expect(described_class.suggest?(query)).to be true
      end
    end

    context 'with a wildcard' do
      let(:query) { 'data*' }

      it 'returns true' do
        expect(described_class.suggest?(query)).to be true
      end
    end

    context 'with the AND operator' do
      let(:query) { 'fish AND chips' }

      it 'returns true' do
        expect(described_class.suggest?(query)).to be true
      end
    end

    context 'with a lowercase and' do
      let(:query) { 'pain and suffering' }

      it 'returns false' do
        expect(described_class.suggest?(query)).to be false
      end
    end

    context 'with AND inside a larger word' do
      let(:query) { 'ANDROID' }

      it 'returns false' do
        expect(described_class.suggest?(query)).to be false
      end
    end

    context 'with only quote characters' do
      let(:query) { '""' }

      it 'returns false' do
        expect(described_class.suggest?(query)).to be false
      end
    end

    context 'with only the NOT operator' do
      let(:query) { 'NOT' }

      it 'returns false' do
        expect(described_class.suggest?(query)).to be false
      end
    end
  end

  describe '#actions' do
    let(:actions) { engine.actions }
    let(:query) { 'bacon AND eggs' }

    it 'contains expected entries' do
      expect(actions.entries).to contain_exactly(
        an_object_having_attributes(
          label: I18n.t('suggestions.engines.exact_search.label', query: query),
          url: "https://find.library.upenn.edu?#{URI.encode_www_form(q: query,
                                                                     search_field: 'all_fields_exact')}"
        )
      )
    end
  end
end
