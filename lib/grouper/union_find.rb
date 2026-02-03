# lib/grouper/union_find.rb
module Grouper
  class UnionFind
    def initialize(size)
      @parent = (0...size).to_a
      @rank = Array.new(size, 0)
    end

    def find(element)
      @parent[element] = find(@parent[element]) if @parent[element] != element
      @parent[element]
    end

    def union(element_a, element_b)
      root_a = find(element_a)
      root_b = find(element_b)
      return if root_a == root_b

      if @rank[root_a] < @rank[root_b]
        @parent[root_a] = root_b
      elsif @rank[root_a] > @rank[root_b]
        @parent[root_b] = root_a
      else
        @parent[root_b] = root_a
        @rank[root_a] += 1
      end
    end
  end
end
