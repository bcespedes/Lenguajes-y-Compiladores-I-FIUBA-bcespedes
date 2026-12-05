# frozen_string_literal: true

require_relative 'token'
require_relative 'token_type'
require_relative 'characters'
require_relative 'errors'

# Lexical scanner for the Lox language. Converts source text into a flat list of tokens.
class Scanner
  def initialize(source)
    @start = 0
    @current = 0
    @source = source
    @line = 1
  end

  def scan
    tokens = []
    until at_end?
      @start = @current
      token = scan_token
      tokens << token unless token.nil?
    end

    tokens << Token.new(TokenType::EOF, nil, nil, @line)
  end

  def number
    scanned_dots = 0

    while peek.match?(Characters::NUMBER) || peek == '.'
      scanned_dots += 1 if peek == '.'
      advance
    end

    raise LoxLexicalError.new('Invalid number.', line: @line) if scanned_dots > 1
    raise LoxLexicalError.new('Number terminated with dot.', line: @line) if @source[@current - 1] == '.'

    value = @source[@start...@current].to_f

    Token.new(TokenType::NUMBER, lexeme, value, @line)
  end

  def scan_token
    char = advance
    case char
    when Characters::NEWLINE
      @line += 1
      nil
    when Characters::SPACE, Characters::CARRIAGE_RETURN, Characters::TAB
      nil
    when Characters::LEFT_PAREN
      Token.new(TokenType::LEFT_PAREN, nil, nil, @line)
    when Characters::RIGHT_PAREN
      Token.new(TokenType::RIGHT_PAREN, nil, nil, @line)
    when Characters::LEFT_BRACE
      Token.new(TokenType::LEFT_BRACE, nil, nil, @line)
    when Characters::RIGHT_BRACE
      Token.new(TokenType::RIGHT_BRACE, nil, nil, @line)
    when Characters::COMMA
      Token.new(TokenType::COMMA, nil, nil, @line)
    when Characters::MINUS
      Token.new(TokenType::MINUS, nil, nil, @line)
    when Characters::SEMICOLON
      Token.new(TokenType::SEMICOLON, nil, nil, @line)
    when Characters::QUESTION
      Token.new(TokenType::QUESTION, nil, nil, @line)
    when Characters::COLON
      Token.new(TokenType::COLON, nil, nil, @line)
    when Characters::PERCENT
      Token.new(TokenType::PERCENT, nil, nil, @line)
    when Characters::STAR
      Token.new(TokenType::STAR, nil, nil, @line)
    when Characters::SLASH
      handle_slash
    when Characters::NUMBER
      number
    when Characters::PLUS
      one_or_two_char_token(Characters::PLUS, TokenType::PLUS, TokenType::PLUS_PLUS)
    when Characters::EQUAL
      one_or_two_char_token(Characters::EQUAL, TokenType::EQUAL, TokenType::EQUAL_EQUAL)
    when Characters::BANG
      one_or_two_char_token(Characters::EQUAL, TokenType::BANG, TokenType::BANG_EQUAL)
    when Characters::GREATER
      one_or_two_char_token(Characters::EQUAL, TokenType::GREATER, TokenType::GREATER_EQUAL)
    when Characters::LESS
      one_or_two_char_token(Characters::EQUAL, TokenType::LESS, TokenType::LESS_EQUAL)
    when Characters::SINGLE_QUOTE
      handle_string(Characters::SINGLE_QUOTE)
    when Characters::DOUBLE_QUOTE
      handle_string(Characters::DOUBLE_QUOTE)
    when /[a-zA-Z_]/
      handle_identifier
    else
      raise LoxLexicalError.new("Unexpected character: #{char}", line: @line)
    end
  end

  def handle_slash
    if match?(Characters::SLASH)
      advance while peek != Characters::NEWLINE && !at_end?
      nil
    elsif match?(Characters::STAR)
      level = 1
      until level.zero? || at_end?
        if peek == Characters::NEWLINE
          @line += 1
          advance
          next
        elsif peek == Characters::STAR && peek_next == Characters::SLASH
          advance
          advance
          level -= 1
          next
        elsif peek == Characters::SLASH && peek_next == Characters::STAR
          advance
          advance
          level += 1
          next
        end
        advance
      end
      raise LoxLexicalError.new('Unterminated block comment.', line: @line) if level.positive?

      nil
    else
      Token.new(TokenType::SLASH, nil, nil, @line)
    end
  end

  def one_or_two_char_token(expected_second_char, single_type, double_type)
    if match?(expected_second_char)
      Token.new(double_type, nil, nil, @line)
    else
      Token.new(single_type, nil, nil, @line)
    end
  end

  def match?(expected)
    return false if at_end?
    return false if @source[@current] != expected

    @current += 1
    true
  end

  def handle_string(character)
    advance while peek != character && !at_end? && peek != Characters::NEWLINE

    raise LoxLexicalError.new('Unterminated string.', line: @line) if at_end? || peek == Characters::NEWLINE

    advance

    new_string = @source[(@start + 1)...(@current - 1)]
    Token.new(TokenType::STRING, lexeme, new_string, @line)
  end

  def lexeme
    @source[@start...@current]
  end

  def handle_identifier
    advance while !at_end? && alpha?(peek)
    cur_lexeme = lexeme
    if TokenType::TOKEN_KEYWORDS.key?(cur_lexeme)
      return Token.new(TokenType::TOKEN_KEYWORDS[cur_lexeme], cur_lexeme, nil, @line)
    end

    Token.new(TokenType::IDENTIFIER, cur_lexeme, nil, @line)
  end

  def alpha?(char)
    char.match?(/[a-zA-Z0-9_]/)
  end

  def advance
    char = @source[@current]
    @current += 1
    char
  end

  def peek
    return "\0" if at_end?

    @source[@current]
  end

  def peek_next
    return "\0" if @current + 1 >= @source.length

    @source[@current + 1]
  end

  def at_end?
    @current >= @source.length
  end
end
