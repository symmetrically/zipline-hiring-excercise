# spec/grouper/union_find_spec.rb
require_relative '../../lib/grouper/union_find'

RSpec.describe Grouper::UnionFind do
  describe '#initialize' do
    it 'creates disjoint sets where each element is its own parent' do
      uf = described_class.new(5)
      (0..4).each { expect(uf.find(it)).to eq(it) }
    end
  end

  describe '#union' do
    it 'connects two elements so they share the same root' do
      uf = described_class.new(5)
      uf.union(0, 1)
      expect(uf.find(0)).to eq(uf.find(1))
    end

    it 'connects elements transitively' do
      uf = described_class.new(5)
      uf.union(0, 1)
      uf.union(1, 2)
      expect(uf.find(0)).to eq(uf.find(2))
    end

    it 'handles union of already connected elements' do
      uf = described_class.new(5)
      uf.union(0, 1)
      uf.union(0, 1)
      expect(uf.find(0)).to eq(uf.find(1))
    end
  end
end
