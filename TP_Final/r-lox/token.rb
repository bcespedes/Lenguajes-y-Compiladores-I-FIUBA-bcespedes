# frozen_string_literal: true

require_relative 'token_type'

# Represents a single lexical token produced by the Scanner.
class Token
  attr_reader :type, :lexeme, :literal, :line

  def initialize(type, lexeme = nil, literal = nil, line = nil)
    @type = type
    @lexeme = lexeme
    @literal = literal
    @line = line
  end

  def to_s
    return "#{@type}<#{@lexeme}>" if @type == TokenType::IDENTIFIER

    @literal.nil? ? @type.to_s : "#{@type}<#{@literal}>"
  end
end
