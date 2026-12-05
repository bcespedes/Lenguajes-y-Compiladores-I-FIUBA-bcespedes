# frozen_string_literal: true

require 'minitest/autorun'
require_relative '../r-lox/scanner'
require_relative '../r-lox/errors'

class ScannerTest < Minitest::Test
  def types(source)
    Scanner.new(source).scan.map(&:type)
  end

  # ── Single-character tokens ────────────────────────────────────────────────

  def test_left_paren
    assert_equal %i[LEFT_PAREN EOF], types('(')
  end

  def test_right_paren
    assert_equal %i[RIGHT_PAREN EOF], types(')')
  end

  def test_left_brace
    assert_equal %i[LEFT_BRACE EOF], types('{')
  end

  def test_right_brace
    assert_equal %i[RIGHT_BRACE EOF], types('}')
  end

  def test_comma
    assert_equal %i[COMMA EOF], types(',')
  end

  def test_minus
    assert_equal %i[MINUS EOF], types('-')
  end

  def test_semicolon
    assert_equal %i[SEMICOLON EOF], types(';')
  end

  def test_question
    assert_equal %i[QUESTION EOF], types('?')
  end

  def test_colon
    assert_equal %i[COLON EOF], types(':')
  end

  def test_percent
    assert_equal %i[PERCENT EOF], types('%')
  end

  def test_star
    assert_equal %i[STAR EOF], types('*')
  end

  def test_slash
    assert_equal %i[SLASH EOF], types('/')
  end

  # ── Two-character tokens ───────────────────────────────────────────────────

  def test_plus
    assert_equal %i[PLUS EOF], types('+')
  end

  def test_plus_plus
    assert_equal %i[PLUS_PLUS EOF], types('++')
  end

  def test_equal
    assert_equal %i[EQUAL EOF], types('=')
  end

  def test_equal_equal
    assert_equal %i[EQUAL_EQUAL EOF], types('==')
  end

  def test_bang
    assert_equal %i[BANG EOF], types('!')
  end

  def test_bang_equal
    assert_equal %i[BANG_EQUAL EOF], types('!=')
  end

  def test_greater
    assert_equal %i[GREATER EOF], types('>')
  end

  def test_greater_equal
    assert_equal %i[GREATER_EQUAL EOF], types('>=')
  end

  def test_less
    assert_equal %i[LESS EOF], types('<')
  end

  def test_less_equal
    assert_equal %i[LESS_EQUAL EOF], types('<=')
  end

  # ── Numbers ───────────────────────────────────────────────────────────────

  def test_integer
    assert_equal %i[NUMBER EOF], types('42')
  end

  def test_decimal
    assert_equal %i[NUMBER EOF], types('3.14')
  end

  def test_single_digit
    assert_equal %i[NUMBER EOF], types('0')
  end

  def test_number_followed_by_operator
    assert_equal %i[NUMBER PLUS EOF], types('1+')
  end

  def test_multiple_numbers
    assert_equal %i[NUMBER NUMBER EOF], types('1 2')
  end

  def test_number_trailing_dot_raises
    assert_raises(LoxLexicalError) { types('1.') }
  end

  def test_number_multiple_dots_raises
    assert_raises(LoxLexicalError) { types('1.2.3') }
  end

  # ── Whitespace & newlines ─────────────────────────────────────────────────

  def test_spaces_are_ignored
    assert_equal [:EOF], types('   ')
  end

  def test_tab_is_ignored
    assert_equal [:EOF], types("\t")
  end

  def test_carriage_return_is_ignored
    assert_equal [:EOF], types("\r")
  end

  def test_newline_is_ignored
    assert_equal [:EOF], types("\n")
  end

  # ── Comments ───────────────────────────────────────────────────────────────

  def test_line_comment_is_ignored
    assert_equal [:EOF], types('// this is a comment')
  end

  def test_line_comment_followed_by_code
    assert_equal %i[NUMBER EOF], types("// comment\n1")
  end

  def test_block_comment_is_ignored
    assert_equal %i[NUMBER NUMBER EOF], types('1/* comment */2')
  end

  def test_nested_block_comments_are_ignored
    assert_equal %i[NUMBER EOF], types('/* outer /* inner */ outer */1')
  end

  def test_unterminated_block_comment_raises
    assert_raises(LoxLexicalError) { types('/* never closes') }
  end

  def test_strings
    assert_equal %i[STRING EOF], types('"hello world"')
  end

  # ── EOF ───────────────────────────────────────────────────────────────────

  def test_empty_source_produces_only_eof
    tokens = Scanner.new('').scan

    assert_equal 1, tokens.length
    assert_equal TokenType::EOF, tokens.last.type
  end

  # ── Functions ────────────────────────────────────────────────────────────

  def test_fun_keyword
    assert_equal %i[FUN EOF], types('fun')
  end

  def test_return_keyword
    assert_equal %i[RETURN EOF], types('return')
  end

  # ── Combinations ─────────────────────────────────────────────────────────

  def test_expression_with_mixed_tokens
    assert_equal %i[LEFT_PAREN NUMBER PLUS NUMBER RIGHT_PAREN EOF],
                 types('(1 + 2)')
  end

  def test_multiline_source
    assert_equal %i[NUMBER PLUS NUMBER EOF],
                 types("1\n+\n2")
  end

  def test_comparison_expression
    assert_equal %i[NUMBER LESS_EQUAL NUMBER EOF],
                 types('10 <= 20')
  end

  def test_function_declaration_tokens
    assert_equal %i[
      FUN IDENTIFIER LEFT_PAREN IDENTIFIER COMMA IDENTIFIER
      RIGHT_PAREN LEFT_BRACE RETURN IDENTIFIER PLUS IDENTIFIER
      SEMICOLON RIGHT_BRACE EOF
    ], types('fun f(a, b) { return a + b; }')
  end

  def test_function_call_tokens
    assert_equal %i[IDENTIFIER LEFT_PAREN NUMBER COMMA NUMBER RIGHT_PAREN SEMICOLON EOF],
                 types('f(1, 2);')
  end

  # ── Errors ────────────────────────────────────────────────────────────────

  def test_unexpected_character_raises
    assert_raises(LoxLexicalError) { types('@') }
  end
end
