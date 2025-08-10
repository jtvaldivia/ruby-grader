# frozen_string_literal: true

module RubyTestStudentGrader
  module Similarity
    module_function

    # Calcula similitud de Jaccard sobre shingles de tokens simples.
    # text_a, text_b: String
    # k: tamaño de shingle (por defecto 5 tokens)
    def jaccard(text_a, text_b, k: 5)
      a = shingles(tokenize(text_a.to_s), k)
      b = shingles(tokenize(text_b.to_s), k)
      return 1.0 if a.empty? && b.empty?
      inter = (a & b).size.to_f
      union = (a | b).size.to_f
      return 0.0 if union.zero?
      (inter / union).round(4)
    end

    def tokenize(text)
      text.downcase.gsub(/[^a-z0-9_]+/, " ").split
    end

    def shingles(tokens, k)
      return [] if tokens.size < k
      (0..tokens.size - k).map { |i| tokens[i, k].join(" ") }.uniq
    end
  end
end
